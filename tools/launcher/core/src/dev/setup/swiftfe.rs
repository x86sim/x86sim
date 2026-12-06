//! x86Sim's swift-frontend (build/swift-frontend.sh: swift.org's at SWIFT_VERSION + tools/dev/patches/swift-*.patch, so
//! that it compiles as Apple's compiler does where the two differ). It runs with the toolchain's own libraries and
//! resource dir: dev_home()/swift-frontend is a view of the toolchain with only usr/bin/swift-frontend replaced, and
//! env() points the Swift driver at it (SWIFT_DRIVER_SWIFT_FRONTEND_EXEC: the swiftc, swift build, Swift Build and
//! SwiftPM drivers all ask it for the frontend) while the toolchain on PATH is the one the view was made for.
use super::{dev_home, Say};
use anyhow::{Context, Result};
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};

/// What build/swift-frontend.sh writes, in the checkout and in a release AppImage's payload
pub fn built() -> PathBuf {
    super::super::assets().join("target/swift-frontend")
}

/// The toolchain view
pub fn view() -> PathBuf {
    dev_home().join("swift-frontend")
}

/// The release a swift-frontend --version names (swift-6.4.3-RELEASE)
fn release_of(frontend: &Path) -> Option<String> {
    let o = Command::new(frontend).arg("--version").stdin(Stdio::null()).stderr(Stdio::null()).envs(super::env()).output().ok()?;
    let s = String::from_utf8_lossy(&o.stdout);
    let i = s.find("(swift-")?;
    Some(s[i + 1..].split(')').next()?.to_string())
}

/// The frontend env() hands the driver for the toolchain at `root`: the view's, when it was made for that toolchain
pub fn exec_for(root: &Path) -> Option<PathBuf> {
    exec_in(&view(), root)
}

fn exec_in(v: &Path, root: &Path) -> Option<PathBuf> {
    let lib = std::fs::read_link(v.join("usr/lib")).ok()?;
    let fe = v.join("usr/bin/swift-frontend");
    (lib == root.join("usr/lib") && fe.is_file()).then_some(fe)
}

/// install() as a part of a larger setup: a failure is said, not returned (the stock frontend stays in use)
pub fn setup(say: Say) {
    if let Err(e) = install(say) {
        say(&format!("WARNING: swift-frontend: {e:#}"));
    }
}

/// Makes the view for the Swift toolchain on PATH from built(). Returns 0, or 1 with the reason said (no build for
/// this release: the stock frontend stays in use)
pub fn install(say: Say) -> Result<i32> {
    let root = super::sdk::toolchain_root()?;
    let stock = root.join("usr/bin/swift-frontend");
    let rel = release_of(&stock).with_context(|| format!("{} --version", stock.display()))?;
    let src = built();
    let want = std::fs::read_to_string(src.join("VERSION")).unwrap_or_default().trim().to_string();
    if !src.join("swift-frontend").is_file() || want.split(' ').next() != Some(rel.as_str()) {
        say(&format!(
            "swift-frontend: no x86Sim build for {rel} in {} ({}): the toolchain's own compiler stays in use (SwiftUI previews with @State in a local type do not compile). build/swift-frontend.sh builds it for the swiftc on PATH.",
            src.display(),
            if want.is_empty() { "none".to_string() } else { want.clone() }
        ));
        let _ = std::fs::remove_dir_all(view());
        return Ok(1);
    }
    let v = view();
    if exec_for(&root).is_some() && std::fs::read_to_string(v.join("VERSION")).is_ok_and(|s| s.trim() == want) {
        say(&format!("swift-frontend: {want} ({})", v.display()));
        return Ok(0);
    }
    say(&format!("== swift-frontend: {want} for {}", root.display()));
    let tmp = dev_home().join(".swift-frontend.tmp");
    let _ = std::fs::remove_dir_all(&tmp);
    std::fs::create_dir_all(tmp.join("usr/bin"))?;
    // the frontend finds its libraries ($ORIGIN/../lib/swift/...), resource dir and plugins from its own path
    for e in std::fs::read_dir(root.join("usr"))?.flatten() {
        if e.file_name() != "bin" {
            std::os::unix::fs::symlink(e.path(), tmp.join("usr").join(e.file_name()))?;
        }
    }
    super::sdk::install(&src.join("swift-frontend"), &tmp.join("usr/bin/swift-frontend"), 0o755)?;
    std::fs::copy(src.join("VERSION"), tmp.join("VERSION"))?;
    let got = release_of(&tmp.join("usr/bin/swift-frontend"));
    anyhow::ensure!(got.as_deref() == Some(rel.as_str()), "{} does not run with {} ({got:?})", src.join("swift-frontend").display(), root.display());
    let _ = std::fs::remove_dir_all(&v);
    std::fs::rename(&tmp, &v)?;
    say(&format!("swift-frontend: {want} ({})", v.display()));
    Ok(0)
}

/// The setup page's line for it
pub fn piece() -> super::super::Piece {
    use super::super::Piece;
    let ver = |p: &Path| std::fs::read_to_string(p.join("VERSION")).unwrap_or_default().trim().to_string();
    let active = super::sdk::toolchain_root().ok().and_then(|r| exec_for(&r));
    match active {
        Some(_) => Piece::new("swift-frontend", "Swift compiler", "ok", format!("x86Sim's swift-frontend, {} ({})", ver(&view()), view().display()), ""),
        None if built().join("swift-frontend").is_file() => {
            Piece::new("swift-frontend", "Swift compiler", "warn", format!("swift.org's; x86Sim's {} is not set up for the toolchain on PATH", ver(&built())), "x86sim dev setup swift-frontend")
        }
        None => Piece::new(
            "swift-frontend",
            "Swift compiler",
            "warn",
            "swift.org's (a #Preview with @State in a local type does not compile); no x86Sim build in this install",
            "build/swift-frontend.sh, then x86sim dev setup swift-frontend",
        ),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// the view's frontend is used only for the toolchain the view was made for
    #[test]
    fn view_matches_its_toolchain() {
        let t = std::env::temp_dir().join(format!("swiftfe-test-{}", std::process::id()));
        let (a, b, v) = (t.join("a"), t.join("b"), t.join("view"));
        for d in [a.join("usr/lib"), b.join("usr/lib"), v.join("usr/bin")] {
            std::fs::create_dir_all(d).unwrap();
        }
        assert_eq!(exec_in(&v, &a), None);
        std::os::unix::fs::symlink(a.join("usr/lib"), v.join("usr/lib")).unwrap();
        assert_eq!(exec_in(&v, &a), None, "no frontend in the view yet");
        std::fs::write(v.join("usr/bin/swift-frontend"), b"").unwrap();
        assert_eq!(exec_in(&v, &a), Some(v.join("usr/bin/swift-frontend")));
        assert_eq!(exec_in(&v, &b), None, "another toolchain");
        std::fs::remove_dir_all(&t).unwrap();
    }
}
