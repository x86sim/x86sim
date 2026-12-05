//! Apple's ibtool 27.0 output (tests/dev/fixtures/ibtool/golden, made by its compile-golden.sh on a Mac): our nibs and
//! storyboardc trees must be byte-identical
use super::nib::Archive;
use super::*;
use std::collections::BTreeMap;

fn fixtures() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("../../../tests/dev/fixtures/ibtool")
}

fn tree(root: &Path) -> BTreeMap<String, Vec<u8>> {
    let mut out = BTreeMap::new();
    let mut stack = vec![root.to_path_buf()];
    while let Some(d) = stack.pop() {
        for e in std::fs::read_dir(&d).into_iter().flatten().flatten() {
            if e.path().is_dir() {
                stack.push(e.path());
            } else {
                out.insert(e.path().strip_prefix(root).unwrap().to_string_lossy().into_owned(), std::fs::read(e.path()).unwrap());
            }
        }
    }
    out
}

fn ctx(module: Option<&str>) -> Ctx {
    Ctx { module: module.map(String::from), ..Default::default() }
}

#[test]
fn golden_nibs_round_trip_and_key_order() {
    let golden = tree(&fixtures().join("golden"));
    let nibs: Vec<_> = golden.iter().filter(|(k, _)| k.ends_with(".nib")).collect();
    assert_eq!(nibs.len(), 77);
    for (name, raw) in nibs {
        let a = Archive::parse(raw).unwrap();
        assert_eq!(&a.encode(b"LNE\0").unwrap(), raw, "round trip {name}");
        assert_eq!(keyorder::key_order(&keyorder::first_use_order(&a)), a.keys, "key order {name}");
    }
}

#[test]
fn cf_string_hash() {
    // CFStringHash values pinned from the Python original
    for (s, h) in [("UIBounds", 16036535914978476561u64), ("NSInlinedValue", 15330385121467368047), ("UINibEncoderEmptyKey", 2186199993844835779), ("a", 1062)] {
        assert_eq!(keyorder::cf_str_hash(s), h, "{s}");
    }
}

#[test]
fn golden_xibs() {
    let (src, golden) = (fixtures().join("src"), fixtures().join("golden"));
    // the NetNewsWire goldens were compiled with --module NetNewsWire, as Xcode does; Module/Name with --module Module
    for (name, path, module) in [
        ("TinyView", "TinyView.xib", None),
        ("TinyLabel", "TinyLabel.xib", None),
        ("SettingsTableViewCell", "NetNewsWire/SettingsTableViewCell.xib", Some("NetNewsWire")),
        ("SettingsComboTableViewCell", "NetNewsWire/SettingsComboTableViewCell.xib", Some("NetNewsWire")),
        ("ChartsDemo/OwnerModule", "ChartsDemo/OwnerModule.xib", Some("ChartsDemo")),
    ] {
        let out = compile_xib(&ctx(module), src.join(path).to_str().unwrap()).unwrap_or_else(|e| panic!("{name}: {e:?}"));
        assert_eq!(out, std::fs::read(golden.join(format!("{name}.nib"))).unwrap(), "{name}");
    }
}

/// Apple's ibtool 27.0 on macOS xibs (golden-mac, compiled without --module): the .lproj ones localized
#[test]
fn golden_mac_xibs() {
    let (src, golden) = (fixtures().join("src-mac"), fixtures().join("golden-mac"));
    let mut n = 0;
    for dir in [src.clone(), src.join("Base.lproj")] {
        for e in std::fs::read_dir(&dir).unwrap().flatten().filter(|e| e.path().extension().is_some_and(|x| x == "xib")) {
            let name = e.path().file_stem().unwrap().to_string_lossy().into_owned();
            let out = compile_xib(&Ctx::default(), e.path().to_str().unwrap()).unwrap_or_else(|e| panic!("{name}: {e:?}"));
            assert_eq!(out, std::fs::read(golden.join(format!("{name}.nib"))).unwrap(), "{name}");
            n += 1;
        }
    }
    assert_eq!(n, 7);
}

#[test]
fn golden_storyboards() {
    let (src, golden) = (fixtures().join("src"), fixtures().join("golden"));
    let tmp = std::env::temp_dir().join(format!("x86sim-ibtool-test-{}", std::process::id()));
    let golden_tree = tree(&golden);
    for (src_rel, golden_rel) in [
        ("NetNewsWire/Base.lproj/LaunchScreenPhone.storyboard", "Base.lproj/LaunchScreenPhone.storyboardc"),
        ("NetNewsWire/Base.lproj/LaunchScreenPad.storyboard", "Base.lproj/LaunchScreenPad.storyboardc"),
        ("Mastodon/Base.lproj/Main.storyboard", "Mastodon/Base.lproj/Main.storyboardc"),
        ("ShareActionExtension/Base.lproj/MainInterface.storyboard", "ShareActionExtension/Base.lproj/MainInterface.storyboardc"),
        ("NetNewsWire/Base.lproj/Main.storyboard", "Base.lproj/Main.storyboardc"),
        ("NetNewsWire/Settings.storyboard", "Settings.storyboardc"),
        ("NetNewsWire/Inspector.storyboard", "Inspector.storyboardc"),
        // Flutter's template storyboards: legacy layout guides, calibratedWhite, frameless views
        ("Runner/Base.lproj/Main.storyboard", "Runner/Base.lproj/Main.storyboardc"),
        ("Runner/Base.lproj/LaunchScreen.storyboard", "Runner/Base.lproj/LaunchScreen.storyboardc"),
        ("Runner/Base.lproj/white-third.storyboard", "Runner/Base.lproj/white-third.storyboardc"),
        ("Runner/Base.lproj/white-twothirds-half.storyboard", "Runner/Base.lproj/white-twothirds-half.storyboardc"),
        ("Runner/Base.lproj/white-quarter-tenth.storyboard", "Runner/Base.lproj/white-quarter-tenth.storyboardc"),
        // React Native's, .NET's, RDVTabBarController's, Shimmer's (iPad-only) and MAUI's launch screens
        ("HelloWorld/LaunchScreen.storyboard", "HelloWorld/LaunchScreen.storyboardc"),
        ("HelloNet/LaunchScreen.storyboard", "HelloNet/LaunchScreen.storyboardc"),
        ("RDVTabBar/Base.lproj/LaunchScreen.storyboard", "RDVTabBar/Base.lproj/LaunchScreen.storyboardc"),
        ("ShimmerLogo/Base.lproj/Main_iPad.storyboard", "ShimmerLogo/Base.lproj/Main_iPad.storyboardc"),
        ("HelloMaui/MauiSplash.storyboard", "HelloMaui/MauiSplash.storyboardc"),
    ] {
        let _ = std::fs::remove_dir_all(&tmp);
        let dirpart = Path::new(golden_rel).parent().unwrap().to_str().unwrap();
        // the module segment: Mastodon/Base.lproj -> Mastodon; NetNewsWire's Base.lproj or top level -> none
        let top = dirpart.split('/').next().unwrap();
        let module = if !top.is_empty() && !top.ends_with(".lproj") { top } else { "" };
        let c = ctx(src_rel.starts_with("NetNewsWire/").then_some("NetNewsWire"));
        let sbc = compile_storyboard(&c, src.join(src_rel).to_str().unwrap(), tmp.join("stage").join(dirpart).to_str().unwrap()).unwrap_or_else(|e| panic!("{src_rel}: {e:?}"));
        let out = tmp.join("out").join(module);
        link_storyboards(out.to_str().unwrap(), &[sbc]).unwrap();
        let cut = if module.is_empty() { 0 } else { module.len() + 1 };
        let want: BTreeMap<_, _> = golden_tree.iter().filter(|(k, _)| k.starts_with(&format!("{golden_rel}/"))).map(|(k, v)| (k[cut..].to_string(), v.clone())).collect();
        assert_eq!(tree(&out), want, "{src_rel}");
    }
    // below iOS 17 a frameless scene view takes the default device's size (golden-pre17, --minimum-deployment-target 16.6)
    let _ = std::fs::remove_dir_all(&tmp);
    let c = Ctx { min_deploy: Some((16, 6)), ..Default::default() };
    let sbc = compile_storyboard(&c, src.join("Runner/Base.lproj/LaunchScreen.storyboard").to_str().unwrap(), tmp.to_str().unwrap()).unwrap();
    let nib = "01J-lp-oVM-view-Ze5-6b-2t3.nib";
    assert_eq!(std::fs::read(Path::new(&sbc).join(nib)).unwrap(), std::fs::read(fixtures().join("golden-pre17/Runner/Base.lproj/LaunchScreen.storyboardc").join(nib)).unwrap());
    let _ = std::fs::remove_dir_all(&tmp);
}

#[test]
fn command_line() {
    assert_eq!(swift_module("Pkg_My-Target", &["a/Intermediates.noindex/Pkg.build/x".into(), "y".into()]), "My_Target");
    assert_eq!(swift_module("Pkg_1x", &["Intermediates.noindex/Pkg.build/x".into()]), "_1x");
    assert_eq!(swift_module("Other", &["Intermediates.noindex/Pkg.build/x".into()]), "Other");
    assert_eq!(deployment_target("16.6"), Some((16, 6)));
    assert_eq!(deployment_target("17"), Some((17, 0)));
    assert_eq!(deployment_target("x"), None);
    assert_eq!(deployment_target(""), None);
}

/// Refusals keep their exact `error:` text (Swift Build shows it); documents outside the byte-identical compiler's
/// shapes go to the general compiler (gen/), which refuses only what it does not know
#[test]
fn refusals() {
    let tmp = std::env::temp_dir().join(format!("x86sim-ibtool-refuse-{}", std::process::id()));
    std::fs::create_dir_all(&tmp).unwrap();
    let xib = |objects: &str, runtime: &str| {
        format!("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<document type=\"com.apple.InterfaceBuilder3.CocoaTouch.XIB\" version=\"3.0\" targetRuntime=\"{runtime}\"><objects>{objects}</objects></document>")
    };
    let ph = "<placeholder placeholderIdentifier=\"IBFilesOwner\" id=\"-1\"/><placeholder placeholderIdentifier=\"IBFirstResponder\" id=\"-2\"/>";
    for (doc, want) in [
        (xib(ph, "AppleTV.CocoaTouch"), Some("T.xib: targetRuntime \"AppleTV.CocoaTouch\" is not iOS or tvOS")),
        (xib(&format!("{ph}<button id=\"b\" frobnicate=\"YES\"/>"), "iOS.CocoaTouch"), Some("T.xib: <button> frobnicate=\"YES\" isn't something x86Sim's ibtool compiles yet")),
        (xib(&format!("{ph}<pickerView id=\"b\"/>"), "iOS.CocoaTouch"), Some("T.xib: <pickerView> isn't an object x86Sim's ibtool compiles yet")),
        ("<document targetRuntime=\"iOS.CocoaTouch\"/>".into(), Some("T.xib: no <objects>")),
        ("<document".into(), Some("unclosed token: line 1, column 0")),
        // the general compiler's: placeholders only, a bare button
        (xib(ph, "iOS.CocoaTouch"), None),
        (xib(&format!("{ph}<button id=\"b\"/>"), "iOS.CocoaTouch"), None),
    ] {
        let p = tmp.join("t.xib");
        std::fs::write(&p, &doc).unwrap();
        let path = p.to_str().unwrap();
        match (compile_xib(&Ctx::default(), path), want) {
            (Err(Fail::Refuse(m)), Some(want)) => assert_eq!(m.replace(path, "T.xib"), want),
            (Ok(_), None) => {}
            (r, want) => panic!("{want:?}: {r:?}"),
        }
    }
    let _ = std::fs::remove_dir_all(&tmp);
}
