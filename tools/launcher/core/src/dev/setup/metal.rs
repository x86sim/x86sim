//! Apple's Metal shader compiler (`metal` and `metallib`), downloaded straight from Apple's public MobileAsset
//! catalogue (no Mac, no Apple ID) and run under Darling.
//!
//! Installed into `$XDG_DATA_HOME/omarchy-apple-dev/metal/metal-<build>` with `current` pointing at it (same layout
//! as `swiftbuild`), so it persists across AppImage updates. Also finds a repo checkout's `sdks/metal-<build>` from
//! `build/metal-toolchain.py` or an explicit `X86SIM_METAL_TOOLCHAIN`.
use super::super::status::Piece;
use super::super::{data_dir, home, sdk_bundle, shims, stream, which};
use super::{pods::tempdir, tc_command, Say};
use crate::aot::{repo_root, scratch};
use anyhow::{bail, Context, Result};
use std::ffi::{OsStr, OsString};
use std::io::Write;
use std::os::unix::process::ExitStatusExt;
use std::path::{Component, Path, PathBuf};
use std::process::{Command, Stdio};

/// Xcode 27.2's Metal toolchain build (matches the 27.2 SDKs and runtimes)
pub const PINNED: &str = "27B47";
const ASSET_TYPE: &str = "com.apple.MobileAsset.MetalToolchain";
const KEEP: &[&str] = &["bin/metal", "bin/air-lld", "bin/metallib", "lib/clang", "lib/metalfe", "ToolchainInfo.plist"];
const SHIM_C: &str = include_str!("../../../../../../build/metal-shim.c");
const DVIEW: &str = "/Volumes/SystemRoot";

pub fn metal_dir() -> PathBuf {
    data_dir("metal")
}

/// The installed Metal toolchain directory, if any: `$X86SIM_METAL_TOOLCHAIN`, else `data_dir("metal")/current` (or
/// newest `metal-*` there), else a repo checkout's `sdks/metal-*` (`build/metal-toolchain.py`).
pub fn installed() -> Option<PathBuf> {
    if let Some(p) = std::env::var_os("X86SIM_METAL_TOOLCHAIN").filter(|v| !v.is_empty()).map(PathBuf::from) {
        if has_metal_bin(&p) {
            return Some(p);
        }
    }
    let dir = metal_dir();
    let cur = dir.join("current");
    if has_metal_bin(&cur) {
        return Some(std::fs::canonicalize(&cur).unwrap_or(cur));
    }
    if let Some(p) = find_in_dir(&dir) {
        return Some(p);
    }
    find_in_dir(&repo_root().join("sdks"))
}

fn has_metal_bin(dir: &Path) -> bool {
    dir.join("bin/metal").is_file()
}

fn find_in_dir(dir: &Path) -> Option<PathBuf> {
    let entries: Vec<String> = std::fs::read_dir(dir)
        .into_iter()
        .flatten()
        .flatten()
        .map(|e| e.file_name().to_string_lossy().into_owned())
        .filter(|n| n.starts_with("metal-") || n.starts_with("metal-toolchain-"))
        .collect();
    // prefer the pinned build, then reverse-sorted (newest build first)
    for prefix in [format!("metal-{PINNED}"), format!("metal-toolchain-{PINNED}")] {
        let p = dir.join(&prefix);
        if has_metal_bin(&p) {
            return Some(p);
        }
    }
    let mut rest = entries;
    rest.sort();
    rest.reverse();
    rest.into_iter().map(|n| dir.join(n)).find(|p| has_metal_bin(p))
}

fn build_label(dir: &Path) -> String {
    let name = dir.file_name().map(|n| n.to_string_lossy().into_owned()).unwrap_or_default();
    if let Some(b) = name.strip_prefix("metal-toolchain-").or_else(|| name.strip_prefix("metal-")) {
        return b.to_string();
    }
    "custom".to_string()
}

pub fn piece() -> Piece {
    match installed() {
        Some(dir) if dir.join("libmetalshim.dylib").is_file() => Piece::new(
            "metal",
            "Metal toolchain",
            "ok",
            format!("Metal toolchain {} ({})", build_label(&dir), dir.display()),
            "",
        ),
        Some(dir) => Piece::new(
            "metal",
            "Metal toolchain",
            "warn",
            format!("Metal toolchain {} in {} is missing libmetalshim.dylib", build_label(&dir), dir.display()),
            "x86sim dev setup metal",
        ),
        None => Piece::new(
            "metal",
            "Metal toolchain",
            "warn",
            "not installed (apps with .metal shaders need it; about 360 MB, no Apple ID)",
            "x86sim dev setup metal",
        ),
    }
}

fn find_tool(names: &[&str]) -> Option<PathBuf> {
    let app_bin = std::fs::canonicalize(repo_root().join("tools")).ok().and_then(|t| t.parent().map(|p| p.join("bin")));
    for n in names {
        let bundled = repo_root().join("bin").join(n);
        if bundled.is_file() {
            return Some(bundled);
        }
        if let Some(p) = app_bin.as_ref().map(|b| b.join(n)).filter(|p| p.is_file()) {
            return Some(p);
        }
        let local = home().join(".local/bin").join(n);
        if local.is_file() {
            return Some(local);
        }
        if let Some(p) = which(n) {
            return Some(p);
        }
    }
    None
}

fn macos_sdk() -> Option<PathBuf> {
    let sdks_dir = sdk_bundle().join("Developer/Platforms/MacOSX.platform/Developer/SDKs");
    let direct = sdks_dir.join("MacOSX.sdk");
    if direct.is_dir() {
        return Some(direct);
    }
    if let Ok(rd) = std::fs::read_dir(&sdks_dir) {
        let mut cands: Vec<PathBuf> = rd
            .flatten()
            .map(|e| e.path())
            .filter(|p| p.is_dir() && p.file_name().is_some_and(|n| n.to_string_lossy().starts_with("MacOSX") && n.to_string_lossy().ends_with(".sdk")))
            .collect();
        cands.sort();
        if let Some(p) = cands.pop() {
            return Some(p);
        }
    }
    let repo_sdk = repo_root().join("sdks/MacOSX.sdk");
    repo_sdk.is_dir().then_some(repo_sdk)
}

/// Compiles `build/metal-shim.c` into `<dst>/libmetalshim.dylib` (macOS x86_64) using clang + ld64.lld + MacOSX.sdk.
pub fn build_shim(dst: &Path, say: Say) -> Result<()> {
    let sdk = macos_sdk().context("no MacOSX.sdk found (run x86sim dev setup sdk first)")?;
    let src = dst.join(".metal-shim.c");
    std::fs::write(&src, SHIM_C)?;
    let out = dst.join("libmetalshim.dylib");
    let mut c = tc_command("clang");
    c.arg("-fuse-ld=lld");
    let ld = sdk_bundle().join("toolset/bin/ld64.lld");
    if ld.is_file() {
        c.arg(format!("--ld-path={}", ld.display()));
    }
    c.args(["-isysroot"])
        .arg(&sdk)
        .args(["-target", "x86_64-apple-macos10.15", "-dynamiclib", "-O1", "-Wno-unused-command-line-argument", "-o"])
        .arg(&out)
        .arg(&src);
    let rc = stream(c, say);
    let _ = std::fs::remove_file(&src);
    anyhow::ensure!(rc? == 0 && out.is_file(), "compiling libmetalshim.dylib failed");
    Ok(())
}

fn find_dmg(dir: &Path) -> Option<PathBuf> {
    let mut best: Option<(u64, PathBuf)> = None;
    fn walk(dir: &Path, best: &mut Option<(u64, PathBuf)>) {
        for e in std::fs::read_dir(dir).into_iter().flatten().flatten() {
            let p = e.path();
            if e.file_type().is_ok_and(|t| t.is_dir()) {
                walk(&p, best);
            } else if p.extension().is_some_and(|x| x == "dmg") {
                let sz = e.metadata().map(|m| m.len()).unwrap_or(0);
                if best.as_ref().is_none_or(|(b, _)| sz > *b) {
                    *best = Some((sz, p));
                }
            }
        }
    }
    walk(dir, &mut best);
    best.map(|(_, p)| p)
}

/// `x86sim dev setup metal [BUILD]`
pub fn install(build: Option<&str>, say: Say) -> Result<i32> {
    let build = build.filter(|b| !b.is_empty()).unwrap_or(PINNED);
    say(&format!("== metal: install {build}"));
    let root = metal_dir();
    let name = format!("metal-{build}");
    let dest = root.join(&name);

    if has_metal_bin(&dest) {
        if !dest.join("libmetalshim.dylib").is_file() {
            say("== metal: build shim");
            build_shim(&dest, say)?;
        }
        link_current(&root, &name)?;
        say(&format!("metal: already installed at {}", dest.display()));
        return Ok(0);
    }

    let ipsw = find_tool(&["ipsw"]).context("ipsw not found (run x86sim dev setup toolchain)")?;
    let sevenz = find_tool(&["7zz", "7z"]).context("7z / 7zz not found")?;
    let lipo = shims::llvm_lipo().context("no lipo found (install the Darwin SDK or llvm-lipo)")?;
    if macos_sdk().is_none() {
        bail!("no MacOSX.sdk found (run x86sim dev setup sdk first)");
    }

    say("== metal: query Apple catalogue");
    let body = serde_json::json!({
        "AssetAudience": crate::runtimefetch::XCODE_SIM_AUDIENCE,
        "AssetType": ASSET_TYPE,
        "ClientVersion": 2,
        "CertIssuanceDay": "2023-12-10",
        "RequestedBuild": build,
        "Build": build,
        "BuildVersion": build,
    });
    let resp = crate::runtimefetch::gdmf(&body)?;
    let asset = resp["Assets"]
        .as_array()
        .into_iter()
        .flatten()
        .find(|a| a["Build"].as_str() == Some(build))
        .cloned()
        .with_context(|| format!("gdmf has no Metal toolchain for build {build}"))?;
    let url = crate::runtimefetch::url(&asset);
    let size = asset["_DownloadSize"].as_u64().context("no _DownloadSize in Metal toolchain asset")?;
    let key = asset["ArchiveDecryptionKey"].as_str().context("no ArchiveDecryptionKey in Metal toolchain asset")?;

    std::fs::create_dir_all(&root)?;
    let tmp = tempdir(&root, &format!(".{name}.download"))?;
    let aar = tmp.0.join("toolchain.aar");
    say(&format!("== metal: download {build} ({:.0} MB)", size as f64 / 1e6));
    let have = || std::fs::metadata(&aar).map(|m| m.len()).unwrap_or(0);
    if have() != size {
        let mut c = Command::new("curl");
        c.args(["-fL", "--retry", "3", "-C", "-", "-o"]).arg(&aar).arg(&url);
        anyhow::ensure!(stream(c, say)? == 0, "download failed: {url}");
    }
    anyhow::ensure!(have() == size, "metal toolchain size mismatch: got {}, expected {size}", have());

    say("== metal: unpack");
    let dec = tmp.0.join("decrypted");
    std::fs::create_dir_all(&dec)?;
    let mut c = Command::new(&ipsw);
    c.args(["fw", "aea"]).arg(&aar).args(["-b", key, "-o"]).arg(&dec);
    anyhow::ensure!(stream(c, say)? == 0, "ipsw fw aea decryption failed");
    let _ = std::fs::remove_file(&aar);

    let bundle = tmp.0.join("bundle");
    for e in std::fs::read_dir(&dec)?.flatten() {
        let p = e.path();
        if p.is_file() {
            crate::aar::extract(&p, &bundle)?;
        }
    }
    let _ = std::fs::remove_dir_all(&dec);

    let dmg = find_dmg(&bundle).context("no disk image in Metal toolchain archive")?;
    let list = Command::new(&sevenz).args(["l", "-slt"]).arg(&dmg).output().context("running 7z l")?;
    anyhow::ensure!(list.status.success(), "7z l failed on {}", dmg.display());
    let tc_rel = String::from_utf8_lossy(&list.stdout)
        .lines()
        .filter_map(|l| l.strip_prefix("Path = "))
        .filter(|p| p.ends_with("/bin/metal") && p.contains("/usr/metal/"))
        .map(|p| p.trim_end_matches("/bin/metal").to_string())
        .min()
        .context("no usr/metal/<n>/bin/metal in disk image")?;

    let ex = tmp.0.join("x");
    let mut c = Command::new(&sevenz);
    c.args(["x", "-snld", "-y"]).arg(format!("-o{}", ex.display())).arg(&dmg);
    for k in KEEP {
        c.arg(format!("{tc_rel}/{k}"));
    }
    c.arg("-r").stdout(Stdio::null());
    let st = c.status().context("running 7z x")?;
    anyhow::ensure!(st.success(), "7z x failed ({st})");

    let extracted = ex.join(&tc_rel);
    anyhow::ensure!(has_metal_bin(&extracted), "extracted Metal toolchain missing bin/metal");

    // thin to x86_64: Darling runs that slice
    for bin in ["metal", "air-lld", "metallib"] {
        let p = extracted.join("bin").join(bin);
        if p.symlink_metadata().is_ok_and(|m| m.is_file()) {
            let thin = extracted.join("bin").join(format!("{bin}.x86_64"));
            let st = Command::new(&lipo).args(["-thin", "x86_64"]).arg(&p).arg("-output").arg(&thin).status().context("running lipo")?;
            if st.success() && thin.is_file() {
                std::fs::rename(&thin, &p)?;
            } else {
                let _ = std::fs::remove_file(&thin);
            }
        }
    }

    say("== metal: build shim");
    build_shim(&extracted, say)?;

    if let Some(obj) = asset.as_object() {
        let mut scrubbed = obj.clone();
        scrubbed.remove("ArchiveDecryptionKey");
        let _ = std::fs::write(extracted.join("asset.json"), serde_json::to_string_pretty(&scrubbed)?);
    }

    let _ = std::fs::remove_dir_all(&dest);
    std::fs::rename(&extracted, &dest)?;
    link_current(&root, &name)?;
    say(&format!("metal: {} (metal and metallib use it)", dest.display()));
    Ok(0)
}

fn link_current(root: &Path, name: &str) -> Result<()> {
    let cur = root.join("current");
    let _ = std::fs::remove_file(&cur);
    std::os::unix::fs::symlink(name, &cur)?;
    Ok(())
}

/// Lexically normalizes an absolute path without requiring it to exist on disk.
fn normalize_abs(p: &Path) -> PathBuf {
    let mut out = PathBuf::new();
    for c in p.components() {
        match c {
            Component::Prefix(pre) => out.push(pre.as_os_str()),
            Component::RootDir => out.push(c.as_os_str()),
            Component::CurDir => {}
            Component::ParentDir => {
                out.pop();
            }
            Component::Normal(n) => out.push(n),
        }
    }
    out
}

fn to_dview(p: &Path) -> String {
    let norm = normalize_abs(p);
    let s = norm.to_string_lossy();
    if s.starts_with(DVIEW) {
        s.into_owned()
    } else {
        format!("{DVIEW}{s}")
    }
}

fn sh_quote(s: &str) -> String {
    format!("'{}'", s.replace('\'', "'\\''"))
}

fn resolve_sdk_name(name: &str) -> Option<PathBuf> {
    let lower = name.to_ascii_lowercase();
    let plat = if lower.starts_with("iphonesimulator") {
        "iPhoneSimulator"
    } else if lower.starts_with("iphoneos") {
        "iPhoneOS"
    } else if lower.starts_with("appletvsimulator") {
        "AppleTVSimulator"
    } else if lower.starts_with("appletvos") {
        "AppleTVOS"
    } else if lower.starts_with("watchsimulator") {
        "WatchSimulator"
    } else if lower.starts_with("watchos") {
        "WatchOS"
    } else if lower.starts_with("xrsimulator") {
        "XRSimulator"
    } else if lower.starts_with("xros") {
        "XROS"
    } else if lower.starts_with("macosx") {
        "MacOSX"
    } else {
        return None;
    };
    let sdks_dir = shims::bundle().join(format!("Developer/Platforms/{plat}.platform/Developer/SDKs"));
    let direct = sdks_dir.join(format!("{plat}.sdk"));
    if direct.is_dir() {
        return Some(direct);
    }
    if let Ok(rd) = std::fs::read_dir(&sdks_dir) {
        let mut cands: Vec<PathBuf> = rd
            .flatten()
            .map(|e| e.path())
            .filter(|p| p.is_dir() && p.file_name().is_some_and(|n| n.to_string_lossy().starts_with(plat) && n.to_string_lossy().ends_with(".sdk")))
            .collect();
        cands.sort();
        if let Some(p) = cands.pop() {
            return Some(p);
        }
    }
    let repo_sdk = repo_root().join("sdks").join(format!("{plat}.sdk"));
    repo_sdk.is_dir().then_some(repo_sdk)
}

#[derive(Debug, PartialEq)]
struct Rewritten {
    args: Vec<String>,
    sdkroot: Option<String>,
    depfile: Option<PathBuf>,
}

fn rewrite_args(args: &[OsString], env_sdkroot: Option<&OsStr>, cwd: &Path, sdk_lookup: impl Fn(&str) -> Option<PathBuf>) -> Result<Rewritten> {
    let mut out = Vec::with_capacity(args.len());
    let mut sdkroot = env_sdkroot.and_then(|v| {
        let s = v.to_string_lossy();
        if s.is_empty() {
            None
        } else if s.starts_with('/') {
            Some(to_dview(Path::new(&*s)))
        } else {
            Some(s.into_owned())
        }
    });
    let mut depfile: Option<PathBuf> = None;
    let mut i = 0;
    while i < args.len() {
        let a = args[i].to_string_lossy();
        if a == "-sdk" {
            let Some(name) = args.get(i + 1) else {
                bail!("metal: -sdk requires an argument");
            };
            let name_s = name.to_string_lossy();
            let resolved = sdk_lookup(&name_s).with_context(|| format!("metal: unknown or missing SDK '{name_s}'"))?;
            sdkroot = Some(to_dview(&resolved));
            i += 2;
            continue;
        }
        if a == "-MF" {
            out.push("-MF".to_string());
            if let Some(next) = args.get(i + 1) {
                let ns = next.to_string_lossy();
                let p = Path::new(&*ns);
                depfile = Some(if p.is_absolute() { p.to_path_buf() } else { cwd.join(p) });
                out.push(if ns.starts_with('/') { to_dview(p) } else { ns.into_owned() });
                i += 2;
                continue;
            }
            i += 1;
            continue;
        }
        if let Some(rest) = a.strip_prefix("-MF=") {
            let p = Path::new(rest);
            depfile = Some(if p.is_absolute() { p.to_path_buf() } else { cwd.join(p) });
            out.push(if rest.starts_with('/') { format!("-MF={}", to_dview(p)) } else { a.into_owned() });
            i += 1;
            continue;
        }
        let rewritten = if a.starts_with('/') {
            to_dview(Path::new(&*a))
        } else if let Some((flag, path)) = split_glued_path(&a) {
            format!("{flag}{}", to_dview(Path::new(path)))
        } else {
            a.into_owned()
        };
        out.push(rewritten);
        i += 1;
    }
    Ok(Rewritten { args: out, sdkroot, depfile })
}

fn split_glued_path(a: &str) -> Option<(&str, &str)> {
    for prefix in ["-I", "-o", "-F", "-L", "-isysroot=", "-o=", "--serialize-diagnostics="] {
        if let Some(rest) = a.strip_prefix(prefix) {
            if rest.starts_with('/') {
                return Some((prefix, rest));
            }
        }
    }
    None
}

fn strip_dview_from_depfile(path: &Path) {
    let Ok(bytes) = std::fs::read(path) else { return };
    let text = String::from_utf8_lossy(&bytes);
    if text.contains(DVIEW) {
        let fixed = text.replace(DVIEW, "");
        let _ = std::fs::write(path, fixed);
    }
}

/// Runs Apple's `metal` or `metallib` from the installed Metal toolchain under Darling.
pub fn run(tool: &str, args: &[OsString]) -> Result<i32> {
    use std::os::fd::AsRawFd;
    let tc = installed().context("Metal shaders need Apple's Metal toolchain: x86sim dev setup metal (downloads it from Apple, no Apple ID)")?;
    let shim = tc.join("libmetalshim.dylib");
    if !shim.is_file() {
        build_shim(&tc, &mut |_| {}).context("Metal toolchain is missing libmetalshim.dylib; run x86sim dev setup metal")?;
    }
    let bin = tc.join("bin").join(tool);
    anyhow::ensure!(bin.exists(), "{} is missing from Metal toolchain {}", bin.display(), tc.display());

    let cwd = std::env::current_dir().context("current_dir")?;
    let rw = rewrite_args(args, std::env::var_os("SDKROOT").as_deref(), &cwd, resolve_sdk_name)?;

    let rootless = super::super::macos::in_user_namespace();
    let scratch_dir = scratch();
    std::fs::create_dir_all(&scratch_dir)?;
    let prefix = std::env::var_os("X86SIM_METAL_DPREFIX")
        .filter(|v| !v.is_empty())
        .map(PathBuf::from)
        .unwrap_or_else(|| scratch_dir.join(if rootless { "metal-prefix-rootless" } else { "metal-prefix" }));

    // serialize Darling invocations sharing this prefix (parallel CompileMetalFile tasks otherwise race on startup)
    let lock = std::fs::OpenOptions::new().create(true).truncate(false).write(true).open(prefix.with_extension("lock"))?;
    while unsafe { libc::flock(lock.as_raw_fd(), libc::LOCK_EX) } != 0 {
        if std::io::Error::last_os_error().raw_os_error() != Some(libc::EINTR) {
            bail!("locking {}: {}", prefix.display(), std::io::Error::last_os_error());
        }
    }

    let darling = super::super::macos::darling();
    let mut env_prefix = format!("DYLD_FORCE_FLAT_NAMESPACE=1 DYLD_INSERT_LIBRARIES={}", sh_quote(&to_dview(&shim)));
    if let Some(sdk) = &rw.sdkroot {
        env_prefix.push_str(&format!(" SDKROOT={}", sh_quote(sdk)));
    }
    let quoted_args: Vec<String> = rw.args.iter().map(|a| sh_quote(a)).collect();
    let shell_cmd = format!(
        "cd {} && {env_prefix} exec {} {}",
        sh_quote(&to_dview(&cwd)),
        sh_quote(&to_dview(&bin)),
        quoted_args.join(" ")
    );

    let mut rc = 1;
    let mut final_out = Vec::new();
    let mut final_err = Vec::new();
    for attempt in 1..=2 {
        // clean a dead darlingserver socket left by a cancelled build
        let sock = prefix.join(".darlingserver.sock");
        if sock.exists() && std::os::unix::net::UnixStream::connect(&sock).is_err() {
            let _ = std::fs::remove_file(&sock);
        }
        let mut c = Command::new(&darling);
        c.args(["shell", "/bin/sh", "-c", &shell_cmd]).env("DPREFIX", &prefix).stdin(Stdio::null());
        if rootless {
            c.env("DARLING_ROOTLESS", "1");
        }
        let out = c.output().with_context(|| format!("running {tool} under Darling ({})", darling.display()))?;
        rc = out.status.code().unwrap_or(128 + out.status.signal().unwrap_or(0));
        let err_str = String::from_utf8_lossy(&out.stderr);
        if attempt == 1 && rc != 0 && err_str.contains("is not an initialized Darling prefix") {
            let stale = prefix.with_extension(format!("stale-{}", std::process::id()));
            let _ = std::fs::rename(&prefix, &stale);
            continue;
        }
        final_out = out.stdout;
        final_err = out.stderr;
        break;
    }

    if rootless {
        // a rootless container left up holds the user's one rootless darlingserver socket
        let _ = Command::new(&darling)
            .arg("shutdown")
            .env("DARLING_ROOTLESS", "1")
            .env("DPREFIX", &prefix)
            .stdin(Stdio::null())
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .status();
    }
    drop(lock);

    if !final_out.is_empty() {
        let _ = std::io::stdout().write_all(&final_out);
    }
    if !final_err.is_empty() {
        let _ = std::io::stderr().write_all(&final_err);
    }
    if rc == 0 {
        if let Some(df) = &rw.depfile {
            strip_dview_from_depfile(df);
        }
    }
    Ok(rc)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn os(v: &[&str]) -> Vec<OsString> {
        v.iter().map(OsString::from).collect()
    }

    #[test]
    fn rewrites_paths_flags_and_depfile() {
        let cwd = Path::new("/work/pkg");
        let rw = rewrite_args(
            &os(&[
                "-c",
                "-target",
                "air64-apple-ios18.0-simulator",
                "-I/work/include",
                "-F/work/fw",
                "-isysroot",
                "/sdks/iPhoneSimulator27.2.sdk",
                "-o",
                "/out/a.air",
                "-MMD",
                "-MF",
                "/out/a.dat",
                "/work/pkg/Shaders.metal",
            ]),
            None,
            cwd,
            |_| None,
        )
        .unwrap();
        assert_eq!(
            rw.args,
            vec![
                "-c",
                "-target",
                "air64-apple-ios18.0-simulator",
                "-I/Volumes/SystemRoot/work/include",
                "-F/Volumes/SystemRoot/work/fw",
                "-isysroot",
                "/Volumes/SystemRoot/sdks/iPhoneSimulator27.2.sdk",
                "-o",
                "/Volumes/SystemRoot/out/a.air",
                "-MMD",
                "-MF",
                "/Volumes/SystemRoot/out/a.dat",
                "/Volumes/SystemRoot/work/pkg/Shaders.metal",
            ]
        );
        assert_eq!(rw.depfile, Some(PathBuf::from("/out/a.dat")));
        assert_eq!(rw.sdkroot, None);
    }

    #[test]
    fn rewrites_sdk_flag_and_env_sdkroot() {
        let rw = rewrite_args(&os(&["-sdk", "iphonesimulator", "k.metal", "-o", "k.metallib"]), None, Path::new("/w"), |n| {
            assert_eq!(n, "iphonesimulator");
            Some(PathBuf::from("/sdks/iPhoneSimulator.sdk"))
        })
        .unwrap();
        assert_eq!(rw.sdkroot.as_deref(), Some("/Volumes/SystemRoot/sdks/iPhoneSimulator.sdk"));
        assert_eq!(rw.args, vec!["k.metal", "-o", "k.metallib"]);

        let rw2 = rewrite_args(&os(&["a.metal"]), Some(OsStr::new("/sdks/MacOSX.sdk")), Path::new("/w"), |_| None).unwrap();
        assert_eq!(rw2.sdkroot.as_deref(), Some("/Volumes/SystemRoot/sdks/MacOSX.sdk"));
    }

    #[test]
    fn finds_both_metal_and_metal_toolchain_dirs() {
        let t = std::env::temp_dir().join(format!("x86sim-metal-find-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&t);
        std::fs::create_dir_all(t.join("metal-27B40/bin")).unwrap();
        std::fs::write(t.join("metal-27B40/bin/metal"), "").unwrap();
        assert_eq!(find_in_dir(&t), Some(t.join("metal-27B40")));

        std::fs::create_dir_all(t.join(format!("metal-{PINNED}/bin"))).unwrap();
        std::fs::write(t.join(format!("metal-{PINNED}/bin/metal")), "").unwrap();
        assert_eq!(find_in_dir(&t), Some(t.join(format!("metal-{PINNED}"))));

        let _ = std::fs::remove_dir_all(&t);
    }

    #[test]
    fn strips_systemroot_from_depfile() {
        let f = std::env::temp_dir().join(format!("x86sim-metal-dep-{}.dat", std::process::id()));
        std::fs::write(&f, "dependencies: /Volumes/SystemRoot/home/u/a.metal \\\n  /Volumes/SystemRoot/home/u/b.h\n").unwrap();
        strip_dview_from_depfile(&f);
        assert_eq!(std::fs::read_to_string(&f).unwrap(), "dependencies: /home/u/a.metal \\\n  /home/u/b.h\n");
        let _ = std::fs::remove_file(&f);
    }
}
