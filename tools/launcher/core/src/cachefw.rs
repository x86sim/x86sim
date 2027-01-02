//! On-disk executables for the runtime's frameworks that embed XPC services.
//!
//! iOS 27 ships many frameworks' executables only in the dyld shared cache; their on-disk trees keep the Info.plist,
//! resources and XPCServices/*.xpc. Without the on-disk executable CFBundle / xpc_bundle / launchd_sim cannot always
//! resolve the framework for its embedded services, so lookups of those services fail ("No such process"): Metal's
//! MTLCompilerService (a LaunchDaemon for the label breaks multi-instance create-copy), MobileInstallation's
//! com.apple.MobileInstallationHelperService (#279: launchd_sim "Failed to bootstrap path ... MobileInstallation,
//! error = 2", so installcoordinationd made no staging dir and every install failed with IXErrorDomain code 2).
//! So every such framework's executable is extracted from the cache into the framework (`Cache::extract`),
//! once per runtime: when it is fetched, and when a device on it is set up (mksimdevice, which a boot also runs:
//! there it is one read of the marker). libarm64jit hides every cached image's path from dyld_sim, which keeps the
//! cache's copy (linux/arm64jit/host.cpp); only CFBundle and xpc see the files. runtimes/ is never committed.
use crate::dyldcache::{Cache, CacheImage};
use anyhow::{Context, Result};
use std::io::Write;
use std::os::unix::fs::PermissionsExt;
use std::path::{Path, PathBuf};
use tracing::{info, warn};

/// In RuntimeRoot: the UUID of the cache whose frameworks were all extracted
const MARK: &str = ".x86sim-service-frameworks";

/// The cache's framework images whose framework has XPC services but no executable on disk
fn missing<'a>(runtime: &Path, cache: &'a Cache) -> Vec<&'a CacheImage> {
    let mut v: Vec<&CacheImage> = cache
        .images
        .iter()
        .filter(|i| {
            let file = runtime.join(i.path.trim_start_matches('/'));
            let Some(fw) = file.parent().filter(|d| d.extension().is_some_and(|e| e == "framework")) else { return false };
            let Ok(xpcs) = std::fs::read_dir(fw.join("XPCServices")) else { return false };
            let has = xpcs.flatten().any(|e| e.path().extension().is_some_and(|x| x == "xpc"));
            has && !std::fs::metadata(&file).is_ok_and(|m| m.len() > 0)
        })
        .collect();
    v.sort_by(|a, b| a.path.cmp(&b.path));
    v.dedup_by(|a, b| a.path == b.path);
    v
}

/// Holds `RuntimeRoot/.x86sim-service-frameworks.lock` (flock, released on drop): two devices set up on one new
/// runtime at once would each extract them (x86sim#264). Also held while a boot rebuilds the runtime's dyld cache
/// (runtimefetch.rs `ensure_shared_cache`), which comes first.
pub(crate) struct ExtractLock(#[allow(dead_code)] Option<std::fs::File>);

impl ExtractLock {
    pub(crate) fn take(runtime: &Path) -> ExtractLock {
        use std::os::fd::AsRawFd;
        let f = std::fs::OpenOptions::new().create(true).truncate(false).write(true).open(runtime.join(format!("{MARK}.lock")));
        // no lock file (a read-only runtime): extract without it, as before
        let Ok(f) = f else { return ExtractLock(None) };
        while unsafe { libc::flock(f.as_raw_fd(), libc::LOCK_EX) } != 0 {
            if std::io::Error::last_os_error().raw_os_error() != Some(libc::EINTR) {
                return ExtractLock(None);
            }
        }
        ExtractLock(Some(f))
    }
}

/// Extracts what `missing` lists, then marks the runtime done. Already done for this cache: one file read.
pub fn ensure(runtime: &Path) -> Result<()> {
    let mark = runtime.join(MARK);
    let cache = Cache::open(runtime)?;
    let uuid = cache.uuid_hex();
    if std::fs::read_to_string(&mark).is_ok_and(|s| s.trim() == uuid) {
        return Ok(());
    }
    // another setup on this runtime may be extracting: wait for it, then look again (it may have marked it done)
    let _lock = ExtractLock::take(runtime);
    if std::fs::read_to_string(&mark).is_ok_and(|s| s.trim() == uuid) {
        return Ok(());
    }
    let todo = missing(runtime, &cache);
    if !todo.is_empty() {
        info!("extracting {} frameworks with XPC services from the dyld cache (once per runtime)...", todo.len());
        let t0 = std::time::Instant::now();
        let failed: Vec<String> = todo.iter().filter_map(|i| extract(&cache, runtime, i).err().map(|e| format!("{}: {e:#}", i.path))).collect();
        info!("extracted {} frameworks in {:.0} s", todo.len() - failed.len(), t0.elapsed().as_secs_f64());
        // not marked: the next device setup tries the ones that failed again
        anyhow::ensure!(failed.is_empty(), "{} of {} not extracted, their XPC services will not start: {}", failed.len(), todo.len(), failed.join("; "));
    }
    std::fs::write(&mark, format!("{uuid}\n")).with_context(|| format!("writing {}", mark.display()))
}

/// `ensure` with its failure as a warning (a device without these still boots; their services don't start)
pub fn ensure_or_warn(runtime: &Path) {
    if let Err(e) = ensure(runtime) {
        warn!("framework executables in {}: {e:#}", runtime.display());
    }
}

fn extract(cache: &Cache, runtime: &Path, image: &CacheImage) -> Result<()> {
    let out = runtime.join(image.path.trim_start_matches('/'));
    // write + rename: another device being set up on this runtime never sees a partial file
    let part = PathBuf::from(format!("{}.extract.{}", out.display(), std::process::id()));
    // on disk before the runtime is marked as done: after a crash of the host nothing would look at an empty file again
    let data = cache.extract(image)?;
    let r = std::fs::File::create(&part)
        .and_then(|mut f| f.write_all(&data).and_then(|_| f.set_permissions(PermissionsExt::from_mode(0o755))).and_then(|_| f.sync_data()))
        .and_then(|_| std::fs::rename(&part, &out));
    if r.is_err() {
        let _ = std::fs::remove_file(&part);
    }
    r.with_context(|| format!("writing {}", out.display()))
}
