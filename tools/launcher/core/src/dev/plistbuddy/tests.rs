//! PlistBuddy against Apple's: golden/golden.json is what /usr/libexec/PlistBuddy (macOS 27) did with each case of
//! golden/cases.json (tests/plistbuddy/ref-mac.sh records it; record.py there says how a case runs). Exact: exit
//! status, stderr, the file after the run; stdout too, but for Print's text of a dictionary, which Apple lists in
//! CFDictionary's hash order: there the lines are compared as a multiset
use super::*;
use serde_json::Value as J;
use std::path::Path;

fn golden() -> &'static Path {
    Path::new(concat!(env!("CARGO_MANIFEST_DIR"), "/src/dev/plistbuddy/golden"))
}

/// A case's dir, removed after it
struct Dir(std::path::PathBuf);
impl Dir {
    fn path(&self) -> &Path {
        &self.0
    }
}
impl Drop for Dir {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}

fn run_case(case: &J) -> J {
    let d = Dir(std::env::temp_dir().join(format!("x86sim-plistbuddy-{}-{}", std::process::id(), case["name"].as_str().unwrap())));
    let _ = std::fs::remove_dir_all(d.path());
    std::fs::create_dir_all(d.path()).unwrap();
    for f in std::fs::read_dir(golden()).unwrap().flatten() {
        let n = f.file_name();
        if n != "cases.json" && n != "golden.json" {
            std::fs::copy(f.path(), d.path().join(&n)).unwrap();
        }
    }
    let t = d.path().join("t.plist");
    match case["file"].as_str().unwrap() {
        "a" => drop(std::fs::copy(d.path().join("a.plist"), &t).unwrap()),
        "bin" => plist::Value::from_file(d.path().join("a.plist")).unwrap().to_file_binary(&t).unwrap(),
        "empty" => std::fs::write(&t, b"").unwrap(),
        _ => {}
    }
    let dir = d.path().display().to_string();
    let args: Vec<String> = case["args"].as_array().unwrap().iter().map(|a| a.as_str().unwrap()).map(|a| if a == "F" { t.display().to_string() } else { a.replace("D/", &format!("{dir}/")) }).collect();
    let (mut out, mut err) = (vec![], vec![]);
    let stdin = case["stdin"].as_str().unwrap_or("").to_string();
    let rc = main(&args, &mut stdin.as_bytes(), &mut out, &mut err);
    let norm = |b: &[u8]| String::from_utf8(b.to_vec()).unwrap().replace(&dir, "D");
    let file = std::fs::read(&t).ok().map(|b| if b.starts_with(b"bplist") { "<binary>".to_string() } else { norm(&b) });
    serde_json::json!({ "name": case["name"], "rc": rc, "out": norm(&out), "err": norm(&err), "file": file })
}

fn sorted_lines(s: &str) -> Vec<&str> {
    let mut v: Vec<&str> = s.split('\n').collect();
    v.sort();
    v
}

#[test]
fn plistbuddy_as_apples() {
    // the zone the goldens were recorded in (Print's and Add's dates are local)
    std::env::set_var("TZ", "America/Denver");
    unsafe { tzset() };
    let cases: Vec<J> = serde_json::from_slice(&std::fs::read(golden().join("cases.json")).unwrap()).unwrap();
    let want: Vec<J> = serde_json::from_slice(&std::fs::read(golden().join("golden.json")).unwrap()).unwrap();
    assert_eq!(cases.len(), want.len());
    let mut bad = vec![];
    for (case, want) in cases.iter().zip(&want) {
        let got = run_case(case);
        let name = want["name"].as_str().unwrap();
        for k in ["rc", "err", "file"] {
            if got[k] != want[k] {
                bad.push(format!("{name} {k}:\n got {}\nwant {}", got[k], want[k]));
            }
        }
        let (g, w) = (got["out"].as_str().unwrap(), want["out"].as_str().unwrap());
        let xml = case["args"].as_array().unwrap().iter().any(|a| a == "-x");
        if g != w && (xml || !w.contains("Dict {") || sorted_lines(g) != sorted_lines(w)) {
            bad.push(format!("{name} out:\n got {g:?}\nwant {w:?}"));
        }
    }
    assert!(bad.is_empty(), "{} of {} cases differ from Apple's:\n{}", bad.len(), cases.len(), bad.join("\n"));
}

#[test]
fn lexer_and_entries() {
    let words = |s: &str| {
        let c: Vec<char> = s.chars().collect();
        let mut lx = Lexer { s: &c, i: 0 };
        let w = lx.next(false).unwrap().unwrap();
        (w, lx.next(true).unwrap().unwrap_or_default())
    };
    assert_eq!(words(r#":a\:b  x  "y z"'q'"#), (r":a\:b".into(), "x  y zq".into()));
    assert_eq!(words(r#"":my key" a\"b\n"#), (":my key".into(), "a\"b\n".into()));
    let e = entry(r":A\:B::0:");
    assert_eq!((e.keys, e.append), (vec!["A:B".to_string(), "0".into()], true));
    assert_eq!(entry(":").keys, Vec::<String>::new());
}

#[test]
fn numbers_as_scanf_reads_them() {
    assert_eq!(scan_integer("12abc"), Some(12));
    assert_eq!(scan_integer("abc"), None);
    assert_eq!(scan_integer("99999999999999999999"), Some(i64::MAX));
    assert_eq!(scan_real("0.1"), Some(0.1f32 as f64));
    assert_eq!(scan_real("1,5"), Some(1.0));
    assert_eq!(scan_real("."), None);
    assert_eq!(real(0.1), "0.10000000000000001");
    assert_eq!(real(-0.0), "0.0");
}
