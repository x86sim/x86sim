//! A retail device's boot (`x86sim ctl retail run DIR`): one process, [`super::COMM`], for as long as the device runs.
//!
//! 1. A user and mount namespace of its own (no privileges needed): the device's overlay is mounted at `DIR/root`,
//!    the firmware's prepared root below (read-only, shared), `DIR/volume/upper` above (the device's own writes: its
//!    Data volume and anything else). Nothing outside the boot sees the mount.
//! 2. ikernel runs as pid 1 of a PID namespace (and a mount namespace with that namespace's /proc: ikernel reads
//!    /proc/<pid> of the pids its forks return). A middle process makes those and waits; ending it ends ikernel by
//!    its parent-death signal, and ikernel's end ends every process of the device: a stop never looks for processes
//!    by name (guest processes rename themselves SpringBoard, backboardd, ... as a simulator device's do).
//! 3. The panel bridge ([`super::panel`]): frames into the device's ring, simhid's socket into touches and buttons;
//!    a full battery on ikernel's battery link.
//! 4. launchd's reboot() ends ikernel with `DIR/ikernel.reboot` saying "restart" (Settings > Shut Down says "halt"):
//!    a restart boots again in a new PID namespace, a halt ends the boot.
use super::{bin, of_dir, paths, COMM};
use anyhow::{bail, Context, Result};
use std::ffi::CString;
use std::os::unix::ffi::OsStrExt;
use std::os::unix::fs::{lchown, MetadataExt, PermissionsExt};
use std::path::Path;
use std::sync::atomic::{AtomicBool, AtomicI32, Ordering};
use std::sync::Arc;
use std::time::Duration;

static SIGNAL: AtomicI32 = AtomicI32::new(0);
extern "C" fn on_signal(sig: libc::c_int) {
    SIGNAL.store(sig, Ordering::SeqCst);
}

fn cstr(p: impl AsRef<std::ffi::OsStr>) -> CString {
    CString::new(p.as_ref().as_bytes()).unwrap_or_default()
}

fn write_file(p: &str, s: &str) -> Result<()> {
    std::fs::write(p, s).with_context(|| format!("writing {p}"))
}

fn sys(r: libc::c_int, what: &str) -> Result<()> {
    if r != 0 {
        bail!("{what}: {}", std::io::Error::last_os_error());
    }
    Ok(())
}

/// Gives `path`, and with `inside` all it holds, the group `gid`: the only one [`enter`]'s namespace maps. Under a
/// setgid folder of a shared workspace everything is made with that folder's group. Of a group that is not mapped,
/// overlayfs cannot make work/work (EACCES: no mount) and copies nothing up from the firmware (EOVERFLOW: the guest's
/// parts are not installed, and an iPhone restarts for ever). A folder comes after what it holds, so that a pass that
/// was interrupted is made again, and one that is done costs a stat.
fn own_group(path: &Path, gid: libc::gid_t, inside: bool) -> Result<()> {
    let meta = path.symlink_metadata()?;
    if meta.gid() == gid {
        return Ok(());
    }
    if inside && meta.is_dir() {
        for e in std::fs::read_dir(path).with_context(|| path.display().to_string())? {
            own_group(&e?.path(), gid, true)?;
        }
    }
    lchown(path, None, Some(gid)).with_context(|| format!("{}: its group", path.display()))?;
    // a folder hands its group on no more; a file's setuid and setgid bits, which the change took, come back
    let mode = meta.mode() & 0o7777;
    let want = if meta.is_dir() { mode & !libc::S_ISGID } else { mode };
    if !meta.is_symlink() && mode & (libc::S_ISUID | libc::S_ISGID) != 0 {
        std::fs::set_permissions(path, std::fs::Permissions::from_mode(want))?;
    }
    Ok(())
}

/// The user and mount namespace, and the overlay in it
/// (`developer`: Apple's developer image, a layer over the firmware)
fn enter(lower: &Path, developer: Option<&Path>, upper: &Path, work: &Path, root: &Path) -> Result<()> {
    // SAFETY: plain libc calls on this (still single-threaded) process
    let (uid, gid) = unsafe { (libc::getuid(), libc::getgid()) };
    sys(unsafe { libc::unshare(libc::CLONE_NEWUSER | libc::CLONE_NEWNS) }, "unshare (user and mount namespace; kernel.unprivileged_userns_clone, AppArmor's restrict_unprivileged_userns)")?;
    write_file("/proc/self/setgroups", "deny")?;
    write_file("/proc/self/uid_map", &format!("{uid} {uid} 1"))?;
    write_file("/proc/self/gid_map", &format!("{gid} {gid} 1"))?;
    // SAFETY: mount(2) with NUL-terminated strings that live across the calls
    sys(unsafe { libc::mount(c"none".as_ptr(), c"/".as_ptr(), std::ptr::null(), libc::MS_REC | libc::MS_PRIVATE, std::ptr::null()) }, "making mounts private")?;
    let over = developer.map(|d| format!("{}:", d.display())).unwrap_or_default();
    let opts = cstr(format!("lowerdir={over}{},upperdir={},workdir={},userxattr", lower.display(), upper.display(), work.display()));
    for p in [lower, upper, work].into_iter().chain(developer) {
        anyhow::ensure!(!p.as_os_str().as_bytes().iter().any(|b| matches!(b, b',' | b':')), "{}: a comma or colon in the path (overlayfs options)", p.display());
    }
    let target = cstr(root);
    sys(unsafe { libc::mount(c"overlay".as_ptr(), target.as_ptr(), c"overlay".as_ptr(), 0, opts.as_ptr().cast()) }, "mounting the device's overlay")?;
    Ok(())
}

/// The saved translations on 2 MB pages: a launch of a Mac app waited for code from memory 70 % of its cycles. A
/// tmpfs in the device's mount namespace, so that it goes with the device, holds the copy of the image that the first
/// process to map it makes (dynarmic's HugeImageFd; every other inherits that mapping); its size (the Mac's: 150 MB) is RAM.
fn huge_code(dir: &Path) -> Result<()> {
    let at = dir.join(".code");
    std::fs::create_dir_all(&at)?;
    let target = cstr(&at);
    // SAFETY: mount(2) with NUL-terminated strings that live across the call
    sys(unsafe { libc::mount(c"x86sim-code".as_ptr(), target.as_ptr(), c"tmpfs".as_ptr(), libc::MS_NOSUID | libc::MS_NODEV, c"huge=advise,size=1g,mode=700".as_ptr().cast()) }, "a tmpfs with huge pages")?;
    std::env::set_var("X86SIM_A64_AOT_HUGE", "1");
    std::env::set_var("X86SIM_A64_AOT_HUGE_DIR", &at);
    std::env::set_var("X86SIM_A64_AOT_HUGE_FG", "1");
    Ok(())
}

/// Forks the middle process, which makes ikernel pid 1 of a new PID namespace and waits for it; its pid
fn spawn_ikernel(dir: &Path, argv: &[CString], log: &Path) -> Result<libc::pid_t> {
    let prog = argv[0].clone();
    let mut ptrs: Vec<*const libc::c_char> = argv.iter().map(|a| a.as_ptr()).collect();
    ptrs.push(std::ptr::null());
    let cdir = cstr(dir);
    let logf = std::fs::OpenOptions::new().create(true).append(true).open(log)?;
    let log_fd = std::os::fd::AsRawFd::as_raw_fd(&logf);
    // SAFETY: getpid has no preconditions
    let outer = unsafe { libc::getpid() };
    // SAFETY: fork in a process with threads (the bridge): the children make async-signal-safe calls only (prctl,
    // unshare, fork, mount, dup2, chdir, close_range, waitpid, execv, _exit) on data made before the fork
    let middle = unsafe { libc::fork() };
    if middle < 0 {
        bail!("fork: {}", std::io::Error::last_os_error());
    }
    if middle > 0 {
        return Ok(middle);
    }
    unsafe {
        libc::prctl(libc::PR_SET_PDEATHSIG, libc::SIGKILL);
        if libc::getppid() != outer || libc::unshare(libc::CLONE_NEWPID | libc::CLONE_NEWNS) != 0 {
            libc::_exit(120);
        }
        let ik = libc::fork();
        if ik < 0 {
            libc::_exit(121);
        }
        if ik == 0 {
            libc::prctl(libc::PR_SET_PDEATHSIG, libc::SIGKILL);
            if libc::mount(c"proc".as_ptr(), c"/proc".as_ptr(), c"proc".as_ptr(), libc::MS_NOSUID | libc::MS_NODEV | libc::MS_NOEXEC, std::ptr::null()) != 0 {
                libc::_exit(122);
            }
            let null = libc::open(c"/dev/null".as_ptr(), libc::O_RDONLY);
            libc::dup2(null, 0);
            libc::dup2(log_fd, 1);
            libc::dup2(log_fd, 2);
            libc::chdir(cdir.as_ptr());
            let mut none: libc::sigset_t = std::mem::zeroed();
            libc::sigemptyset(&mut none);
            libc::sigprocmask(libc::SIG_SETMASK, &none, std::ptr::null_mut());
            libc::syscall(libc::SYS_close_range, 3u32, u32::MAX, 4u32 /* CLOSE_RANGE_CLOEXEC */);
            // ikernel without ASLR (it is static: its own addresses are fixed; the guest's layout is ikernel's own):
            // every boot then has the same translator layout, so the saved translations' relocated image is mapped
            // as it is, shared, by every process of every boot (ikernel --jit-cache)
            libc::personality(0x0040000 /* ADDR_NO_RANDOMIZE */);
            libc::execv(prog.as_ptr(), ptrs.as_ptr());
            libc::_exit(127);
        }
        // the middle: nothing open but what it needs (the spawner's pipes stay closed), then wait
        libc::syscall(libc::SYS_close_range, 3u32, u32::MAX, 0u32);
        let mut st = 0;
        while libc::waitpid(ik, &mut st, 0) < 0 {}
        libc::_exit(if libc::WIFEXITED(st) { libc::WEXITSTATUS(st) } else { 128 + libc::WTERMSIG(st) });
    }
}

/// A location fix on the battery link ('IDLC', kernel/sensors.h): X86SIM_RETAIL_LOCATION="lat,lon", else Apple Park, as
/// Apple's simulator's default location
fn location_fix() -> Vec<u8> {
    let (lat, lon) = std::env::var("X86SIM_RETAIL_LOCATION")
        .ok()
        .and_then(|v| v.split_once(',').and_then(|(a, b)| Some((a.trim().parse::<f64>().ok()?, b.trim().parse::<f64>().ok()?))))
        .unwrap_or((37.3349, -122.0090));
    let mut r = Vec::with_capacity(48);
    r.extend_from_slice(b"IDLC");
    r.extend_from_slice(&lat.to_le_bytes());
    r.extend_from_slice(&lon.to_le_bytes());
    // altitude, horizontal and vertical accuracy (m), speed and course not known
    for v in [20.0f32, 5.0, 10.0, -1.0, -1.0] {
        r.extend_from_slice(&v.to_le_bytes());
    }
    let mut ts = libc::timespec { tv_sec: 0, tv_nsec: 0 };
    // SAFETY: plain libc call into a local
    unsafe { libc::clock_gettime(libc::CLOCK_BOOTTIME, &mut ts) };
    r.extend_from_slice(&(ts.tv_sec as i64 * 1_000_000_000 + ts.tv_nsec as i64).to_le_bytes());
    r
}

/// A full battery on ikernel's battery link ('IDBT', kernel/hostlink.h): 100 %, full, on AC power, or `worn`, on
/// itself (a Watch on its charger shows Nightstand). Sent once each time the link is there (it is served from launchd's
/// start; MobileGestalt reads whether there is a battery once).
fn serve_battery(sock: std::path::PathBuf, worn: bool, alive: Arc<AtomicBool>) {
    let mut rec = Vec::with_capacity(40);
    rec.extend_from_slice(b"IDBT");
    let (status, plugged) = if worn { (3, 0) } else { (5, 1) };
    // percent, status (BatteryManager: 3 discharging, 5 full), plugged (AC), present, 0.1 °C, mV, mA, mAh left, cycles
    for v in [100i32, status, plugged, 1, 250, 4300, 0, -1, -1] {
        rec.extend_from_slice(&v.to_le_bytes());
    }
    while alive.load(Ordering::SeqCst) {
        if let Ok(mut s) = std::os::unix::net::UnixStream::connect(&sock) {
            if std::io::Write::write_all(&mut s, &rec).is_ok() && std::io::Write::write_all(&mut s, &location_fix()).is_ok() {
                // held open: the link ends when ikernel does
                let mut b = [0u8; 64];
                while std::io::Read::read(&mut s, &mut b).is_ok_and(|n| n > 0) {}
            }
        }
        std::thread::sleep(Duration::from_millis(500));
    }
}

/// iDroid's environment for a GPU boot (its Gpu.java `addRenderingEnvironment`): Core Animation's blurs and backdrops
/// as render passes rather than compute kernels; a Mac's SwiftUI (RenderBox) on the GPU, the others' on the CPU; and
/// for all but a Mac no precompiled pipelines or compressed images, and vibrancy clamped to the 8-bit framebuffer.
/// Not iDroid's: a Mac without Core Animation's generic shaders. It draws with them while a tailored one compiles, but
/// each takes Intel's Direct3D 12 driver half a minute (34,000 SPIR-V instructions; a tailored one about 50 ms), and the
/// picture stood still for three of them on a first start
fn gpu_env(driver: super::Driver) -> Vec<&'static str> {
    let mut env = vec!["CA_DISABLE_COMPUTE_BLUR=1", "CA_DISABLE_BACKDROP_COMPUTE=1", "CA_DISABLE_COMPUTE_COPY_BASE_MIP=1", "CA_DISABLE_COMPUTE_DOWNSAMPLE_BLUR=1"];
    if driver == super::Driver::Mac {
        env.extend(["RB_DISABLE_GPU=0", "CA_DISABLE_GENERIC_SHADERS=1"]);
    } else {
        env.extend(["RB_DISABLE_GPU=1", "CA_DISABLE_PRECOMPILED_PIPELINES=1", "CA_DISABLE_COMPRESSED_CG_IMAGES=1", "CA_VIBRANT_CLAMP_LIMIT=1"]);
    }
    env
}

/// gpu-host's jemalloc: background threads purge freed pages after 1 s, with no muzzy stage (round 13: 10-30 MB less
/// in gpu-host after Settings and Safari, no cost in fps or idle CPU)
const GPU_HOST_JEMALLOC: &str = "background_thread:true,dirty_decay_ms:1000,muzzy_decay_ms:0";

/// gpu-host on `g` (MESA_VK_DEVICE_SELECT: the library's pick, reims-vgpu device_choice.rs), serving `sock`; the
/// guest's Metal driver put in the device's root where it is not the build's. Waits for its socket.
fn start_gpu_host(state: &Path, sock: &Path, g: &crate::gpu::Gpu, root: &Path, fw: &super::Firmware) -> Result<std::process::Child> {
    use std::os::unix::process::CommandExt;
    let dir = super::gpu_dir();
    let ext = root.join("System/Library/Extensions/reims-graphics.bundle");
    let want = dir.join(fw.driver.folder());
    // (macOS's has its program in Contents/MacOS)
    let prog = if fw.driver == super::Driver::Mac { "Contents/MacOS/reims-graphics" } else { "reims-graphics" };
    let same = |a: &Path, b: &Path| std::fs::read(a.join(prog)).ok().zip(std::fs::read(b.join(prog)).ok()).is_some_and(|(x, y)| x == y);
    if !same(&ext, &want) {
        let _ = std::fs::remove_dir_all(&ext);
        std::fs::create_dir_all(&ext)?;
        copy_tree(&want, &ext)?;
    }
    let home = state.join("gpu");
    std::fs::create_dir_all(home.join("tmp"))?;
    let _ = std::fs::remove_file(sock);
    let log = std::fs::File::create(state.join("gpu-host.log"))?;
    let mut cmd = std::process::Command::new(dir.join("bin/gpu-host"));
    cmd.arg("-v").arg(sock).env("HOME", &home).env("TMPDIR", home.join("tmp")).stdin(std::process::Stdio::null()).stdout(log.try_clone()?).stderr(log);
    if !g.pci.is_empty() && g.kind != "cpu" {
        cmd.env("MESA_VK_DEVICE_SELECT", &g.pci);
    }
    // the GPU kept awake between frames, as mtlvk keeps it (linux/mtlvk/src/keepalive.rs: on Dozen the GPU powers
    // down ~50 ms after its queue goes idle and takes ~0.5 s to wake): MTLVK_GPU_KEEPALIVE_MS, else 10 ms on Dozen
    let keep = std::env::var("MTLVK_GPU_KEEPALIVE_MS").ok().and_then(|v| v.trim().parse::<u64>().ok()).unwrap_or(if g.driver.starts_with("Dozen") { 10 } else { 0 });
    if keep > 0 {
        cmd.env("GPU_KEEPALIVE_MS", keep.to_string());
    }
    // macOS's compositor draws into the screen, samples it and draws on, dozens of times a picture (glass, blurs), and
    // each turn has a Radeon decompress it: without colour compression a screen took a processor's own Radeon 610M
    // 6.0 ms instead of 7.4 (docs/reference/RETAIL.md "A Mac in use")
    if fw.driver == super::Driver::Mac && g.kind == "integrated" && g.driver.starts_with("radv") && std::env::var_os("RADV_DEBUG").is_none() {
        cmd.env("RADV_DEBUG", "nodcc");
    }
    // every GPU of these systems shares the CPU's memory, and so the device says on a GPU with its own too. Not a
    // Mac's: its programs make Managed buffers, which are two copies on such a GPU (docs/reference/RETAIL.md "GPU")
    if fw.driver != super::Driver::Mac {
        cmd.env("X86SIM_GPU_ONE_MEMORY", "1");
    }
    // a Vision Pro's one flat picture (iDroid's Gpu.java): linear ten-bit layers, textures shared between processes
    if fw.driver == super::Driver::Vision {
        cmd.envs([("IDROID_SHARED_TEXTURES", "1"), ("IDROID_VISION_MONO", "1")]);
    }
    // gpu-host's Rust allocations are jemalloc's (reims-vgpu-c), which purges freed pages only as it allocates again,
    // so an idle gpu-host kept them: its own threads purge them after 1 s (docs/RETAIL.md "Memory overhead"), unless
    // _RJEM_MALLOC_CONF is set already
    if std::env::var_os("_RJEM_MALLOC_CONF").is_none() {
        cmd.env("_RJEM_MALLOC_CONF", GPU_HOST_JEMALLOC);
    }
    // SAFETY: prctl in the child before exec: it ends with the boot
    unsafe {
        cmd.pre_exec(|| {
            libc::prctl(libc::PR_SET_PDEATHSIG, libc::SIGKILL);
            Ok(())
        });
    }
    let mut c = cmd.spawn().context("gpu-host")?;
    let t0 = std::time::Instant::now();
    while !sock.exists() {
        if let Some(st) = c.try_wait()? {
            bail!("gpu-host ended ({st}): {}", state.join("gpu-host.log").display());
        }
        if t0.elapsed() > Duration::from_secs(20) {
            let _ = c.kill();
            bail!("gpu-host did not listen in 20 s");
        }
        std::thread::sleep(Duration::from_millis(100));
    }
    Ok(c)
}

/// The files of `from` into `to`, those that differ
fn copy_tree(from: &Path, to: &Path) -> Result<()> {
    for e in std::fs::read_dir(from)? {
        let e = e?;
        let (s, d) = (e.path(), to.join(e.file_name()));
        if e.file_type()?.is_dir() {
            std::fs::create_dir_all(&d)?;
            copy_tree(&s, &d)?;
        } else {
            copy_changed(&s, &d)?;
        }
    }
    Ok(())
}

/// The file `s` as `d`, where `d` differs (a new file: a running program keeps the old one)
pub(super) fn copy_changed(s: &Path, d: &Path) -> Result<()> {
    if std::fs::read(s).ok() != std::fs::read(d).ok() {
        let _ = std::fs::remove_file(d);
        std::fs::copy(s, d)?;
    }
    Ok(())
}

/// The shared cache's code patches, once in the firmware every device of it shares (`fwprep cache -root`), while no
/// other device of it runs: `fwprep job` (install_guest) brings a root's patches up to date and opens every cache file
/// for writing to do it, which on a device's overlay copied the whole cache (6 GB) up into it at its first boot, even
/// with every patch made already. A copy left in a device's overlay by that, of the firmware's patches now, goes. One boot
/// at a time: two devices started together would both find nobody running, or one mount what the other is still writing.
fn share_cache(fw: &super::Firmware, dir: &Path, upper: &Path) -> Result<()> {
    let lock = std::fs::File::create(fw.dir().join(".cache.lock"))?;
    lock.lock()?;
    let others = crate::instance::list().into_iter().any(|i| i.dir != dir && super::of_dir(&i.dir).is_some_and(|f| f.id() == fw.id()) && crate::devlife::running(&i.dir));
    if !others {
        let st = std::process::Command::new(super::bin("fwprep")).args(["cache", "-root"]).arg(fw.root()).stdout(std::process::Stdio::null()).status()?;
        anyhow::ensure!(st.success(), "fwprep cache: {st}");
    }
    let stamps = ["System/Library/Caches/idroid/cache-patches.version", "System/Library/Caches/idroid/soft-pacga.version"];
    let same = stamps.iter().all(|s| std::fs::read(fw.root().join(s)).ok() == std::fs::read(upper.join(s)).ok());
    let copy = upper.join("private/preboot/Cryptexes/OS/System/Library/Caches/com.apple.dyld");
    if same && copy.is_dir() && upper.join(stamps[0]).is_file() {
        std::fs::remove_dir_all(&copy)?;
        for s in stamps {
            let _ = std::fs::remove_file(upper.join(s));
        }
    }
    Ok(())
}

/// build/retail.sh's daemons and HAL driver for this system (guest/, the Mac's guest-mac/; there are none for the
/// others) into the device's root where they differ, then fwprep registry and fwprep job, at every boot as in iDroid's
/// app: the hardware this ikernel expects, their jobs in launchd's cache, and what else this fwprep prepares otherwise
/// than the one that made the root (stamped: ms when current)
fn install_guest(root: &Path, inst: &crate::instance::Instance, driver: super::Driver) -> Result<()> {
    let dev = &*inst.dir;
    let from = match driver {
        super::Driver::Phone => Some("guest"),
        super::Driver::Mac => Some("guest-mac"),
        _ => None,
    };
    if let Some(src) = from.and_then(|f| Some(super::bin("ikernel").parent()?.join(f))).filter(|d| d.is_dir()) {
        copy_tree(&src, root)?;
    }
    // x86Sim's own (openurl's job too, which fwprep job registers)
    super::guest::install(root, dev, driver)?;
    if driver == super::Driver::Tv {
        // interrupted boots counted here send PreBoard into its hardware recovery
        let _ = std::fs::remove_file(root.join("private/var/mobile/Library/Caches/com.apple.PreBoard/BootCount"));
    }
    super::pair::prepare(root, inst)?;
    // (an iPhone's WatchConnectivity daemon is off without a Watch)
    let more = match driver {
        super::Driver::Vision => Some("-vision"),
        super::Driver::Phone => super::pair::of(inst).map(|_| "-watch-companion"),
        _ => None,
    };
    for cmd in ["registry", "job"] {
        let more = more.filter(|_| cmd == "job");
        let st = std::process::Command::new(super::bin("fwprep")).args([cmd, "-root"]).arg(root).args(more).stdout(std::process::Stdio::null()).status()?;
        anyhow::ensure!(st.success(), "fwprep {cmd}: {st}");
    }
    Ok(())
}

/// Once per device: the host's time zone in place of the firmware's UTC, as a simulator starts with it. One it has already
/// (x86sim timezone, Settings, its location) stays, and so does UTC when somebody chooses that later.
/// A Mac's link is /etc/localtime, into /var/db/timezone/zoneinfo as its tzlinkd makes it, and its firmware's zone US/Pacific.
fn time_zone(root: &Path, mac: bool) -> Result<()> {
    let done = root.join("private/var/db/.x86sim-timezone"); // (with the device's data: an erased one starts anew)
    let (link, first, into) = if mac { ("private/etc/localtime", "zoneinfo/US/Pacific", "/var/db/timezone/zoneinfo") } else { ("private/var/db/timezone/localtime", "zoneinfo/UTC", "/usr/share/zoneinfo") };
    let link = root.join(link);
    if done.exists() || !std::fs::read_link(&link).is_ok_and(|t| t.ends_with(first)) {
        return Ok(());
    }
    if let Some(zone) = crate::boot::host_time_zone().filter(|z| root.join("usr/share/zoneinfo.default").join(z).symlink_metadata().is_ok()) {
        std::fs::remove_file(&link)?;
        std::os::unix::fs::symlink(Path::new(into).join(zone), &link)?;
    }
    Ok(std::fs::write(done, "")?)
}

pub fn run(dir: &Path) -> Result<i32> {
    let dir = &crate::devlife::realpath(dir);
    super::copies::renew_ring(dir)?;
    let inst = crate::instance::load(dir);
    // a scope of its own (x86sim-retail-<pid>.scope in x86sim.slice, as a simulator boot's x86sim-<pid>.scope): the
    // device's processes as one cgroup, for its memory (memory.stat), the host's limits and stop. Re-executed through
    // systemd-run once; without a systemd user manager it runs as it is.
    if std::env::var_os("X86SIM_RETAIL_SCOPE").is_none() && crate::sim::user_systemd() {
        use std::os::unix::process::CommandExt;
        let unit = format!("x86sim-retail-{}", std::process::id());
        let exe = std::env::current_exe()?;
        let argv: Vec<&std::ffi::OsStr> = vec![exe.as_os_str(), "ctl".as_ref(), "retail".as_ref(), "run".as_ref(), dir.as_os_str()];
        let set = crate::instance::load_settings(dir);
        let var = |k: &str| set.caps().find(|c| c.0 == k).map(|c| c.1.to_string()).or_else(|| crate::config::get(k)).unwrap_or_default();
        let mut c = crate::boot::container::scope(&var, &unit, &argv, false);
        c.env("X86SIM_RETAIL_SCOPE", &unit);
        std::fs::create_dir_all(&inst.state_dir)?;
        crate::oom::record_scope(&inst.state_dir, &unit);
        return Err(anyhow::anyhow!("systemd-run: {}", c.exec()));
    }
    let fw = of_dir(dir).with_context(|| format!("{}: not a retail device (no {})", dir.display(), super::MARKER))?;
    anyhow::ensure!(fw.ready(), "{} is not prepared: x86sim firmware fetch {}", fw.id(), fw.model_id);
    let p = paths(dir, &inst.id, &inst.state_dir);
    let ikernel = bin("ikernel");
    anyhow::ensure!(ikernel.is_file(), "{} is missing: make retail", ikernel.display());
    // SAFETY: plain libc calls on this process
    unsafe {
        let name = cstr(COMM);
        libc::prctl(libc::PR_SET_NAME, name.as_ptr());
        for s in [libc::SIGTERM, libc::SIGINT, libc::SIGHUP] {
            libc::signal(s, on_signal as *const () as libc::sighandler_t);
        }
    }
    crate::boot::opt_in_ksm();
    std::fs::create_dir_all(&inst.state_dir)?;
    let me = crate::boot::proc::ProcId::of(std::process::id()).context("this process in /proc")?;
    std::fs::write(&p.pidfile, me.to_string())?;
    let _ = std::fs::remove_file(dir.join("ikernel.reboot"));
    // stale state of an earlier boot that ended without its cleanup (its shared memory: a boot on it hangs)
    let _ = std::fs::remove_dir_all(dir.join(".ikernel-shm"));
    for s in [&p.panel, &p.audio] {
        let _ = std::fs::remove_file(s);
    }
    // simaudio's host playback (X86SIM_AUDIO=1, as for a simulator device's boot): set before any thread starts
    // glibc's malloc in every process of the device (ikernel and its forks, gpu-host): two arenas instead of up to
    // eight a core, and freed memory given back from 128 KB on: ~300 MB less anonymous memory in the device's cgroup
    // (X86SIM_RETAIL_MALLOC=0: glibc's defaults; a GLIBC_TUNABLES of the caller's own is left as it is)
    if std::env::var_os("GLIBC_TUNABLES").is_none() && std::env::var("X86SIM_RETAIL_MALLOC").as_deref() != Ok("0") {
        std::env::set_var("GLIBC_TUNABLES", "glibc.malloc.arena_max=2:glibc.malloc.trim_threshold=131072:glibc.malloc.mmap_threshold=131072");
    }
    // ikernel's records of the guest's processes in <state>/jetsam (IDROID_JETSAM_DIR, kernel/jetsam.h): each one's
    // executable and pid in the guest (ps, pidof, app-state: crate::appstate::guest_pid) and memorystatus state, from
    // which this boot reclaims idle daemons, suspended extensions and suspended background apps with the simulator's
    // policy (docs/RETAIL.md "Jetsam"; services/jetsam.rs; X86SIM_RETAIL_JETSAM=0: no reclaiming)
    let records = inst.state_dir.join("jetsam");
    let _ = std::fs::remove_dir_all(&records);
    for s in ["jetsam", "suspended", "exe", "pid", "tmp"] {
        std::fs::create_dir_all(records.join(s))?;
    }
    std::env::set_var("IDROID_JETSAM_DIR", &records);
    let jetsam = (std::env::var("X86SIM_RETAIL_JETSAM").as_deref() != Ok("0") && std::env::var_os("X86SIM_RETAIL_SCOPE").is_some()).then_some(records);
    std::env::set_var("X86SIM_AUDIO_PLAYBACK", if crate::config::get("X86SIM_AUDIO").as_deref().unwrap_or("0") == "0" { "0" } else { "1" });
    // (work/work is the kernel's, made anew by the mount)
    for (at, inside) in [(&fw.root(), true), (&p.upper, true), (&p.work, false)] {
        // SAFETY: getgid has no preconditions
        if let Err(e) = own_group(at, unsafe { libc::getgid() }, inside) {
            eprintln!("retail: a folder of another group: {e:#}");
        }
    }
    if let Err(e) = share_cache(fw, &inst.dir, &p.upper) {
        eprintln!("retail: the firmware's shared cache: {e:#}");
    }
    let developer = super::devimage::layer().filter(|_| fw.driver == super::Driver::Phone);
    // (into the firmware, before it is a layer of this boot; a log without its texts is no reason not to start)
    if super::guest::takes(fw.driver) {
        if let Err(e) = super::uuidtext::ensure(&fw.root()) {
            eprintln!("retail: the system log's texts: {e:#}");
        }
    }
    if fw.driver == super::Driver::Phone {
        let runtimes: Vec<std::path::PathBuf> = crate::devices::runtimes("ios").iter().rev().map(crate::devices::Runtime::root).collect();
        match super::models::ensure(&fw.root(), &runtimes) {
            Ok((copied, missing)) => {
                if copied > 0 {
                    eprintln!("retail: {copied} of Apple's image networks copied from the iOS simulator's runtime");
                }
                if !missing.is_empty() {
                    let why = if runtimes.is_empty() { "no iOS simulator runtime is installed to copy them from".into() } else { format!("no installed iOS simulator runtime has them: {}", missing.join(", ")) };
                    eprintln!("retail: {} of Apple's image networks are for the Neural Engine alone, requests that need them fail; {why}", missing.len());
                }
            }
            Err(e) => eprintln!("retail: Apple's image networks: {e:#}"),
        }
    }
    let camera = fw.driver == super::Driver::Phone && super::camera::wanted(dir);
    if !camera {
        super::camera::remove(&p.upper);
    }
    enter(&fw.root(), developer.as_deref(), &p.upper, &p.work, &p.root)?;
    eprintln!("retail: {} ({} {}) on {}", inst.name, fw.model, fw.os(), fw.root().display());
    // its first boot: a device identity of its own (ikernel makes one where there is none; the firmware's root has the
    // one fwprep made for it)
    let reset = dir.join(".identity");
    if !reset.exists() {
        for f in ["private/var/db/idroid/device-identity", "private/var/db/idroid/.device-identity.lock"] {
            let _ = std::fs::remove_file(p.root.join(f));
        }
        std::fs::write(&reset, "new\n")?;
    }
    if camera {
        let sock = crate::camera::socket(&inst.state_dir);
        let _ = std::fs::create_dir_all(sock.parent().unwrap_or(Path::new("/")));
        match super::camera::install(&p.root, &sock, &inst.state_dir) {
            Ok(()) => {
                let dir = dir.to_path_buf();
                std::thread::spawn(move || {
                    if let Err(e) = crate::services::simcam::run(&sock, &dir) {
                        eprintln!("retail: the camera's frames: {e:#}");
                    }
                });
            }
            Err(e) => eprintln!("retail: the camera: {e:#}"),
        }
    }
    if let Err(e) = time_zone(&p.root, fw.driver == super::Driver::Mac) {
        eprintln!("retail: the time zone: {e:#}");
    }
    if let Err(e) = install_guest(&p.root, &inst, fw.driver) {
        eprintln!("retail: the guest's daemons: {e:#}");
    }
    if fw.driver == super::Driver::Phone {
        match super::services::apply(&p.root, dir, super::pair::of(&inst).is_some()) {
            Ok(0) => {}
            Ok(n) => eprintln!("retail: {n} services off (switched-off features)"),
            Err(e) => eprintln!("retail: the switched-off features: {e:#}"),
        }
    }
    let alive = Arc::new(AtomicBool::new(true));
    // the host's network for the guest: network-v4 / network-dns beside the root, as iDroid's app publishes them
    {
        let (dir, alive) = (dir.to_path_buf(), alive.clone());
        std::thread::spawn(move || super::net::publish(&dir, &alive));
    }
    {
        let (inst, root, alive) = (inst.clone(), p.root.clone(), alive.clone());
        std::thread::spawn(move || super::pair::serve(inst, fw, root, alive));
    }
    {
        let sk = crate::rundir::sockets(&inst.state_dir);
        let _ = std::fs::create_dir_all(&sk);
        let (speaker, alive) = (p.audio.clone(), alive.clone());
        std::thread::spawn(move || super::audio::serve(speaker, sk, alive));
    }
    let points = (fw.screen.0 as f32 / fw.scale as f32, fw.screen.1 as f32 / fw.scale as f32);
    let mouse = fw.mouse().then_some(points);
    let link = super::panel::Link::new(mouse.is_some() || fw.model_id.starts_with("AppleTV"), mouse, inst.sock.with_file_name("hwkeyboard"));
    let link = if fw.driver == super::Driver::Vision { link.with_gaze() } else { link };
    let link = if fw.model_id.starts_with("iPad") { link.with_pad_mouse(points) } else { link };
    {
        let (sock, ring, link, alive) = (p.panel.clone(), inst.ring.clone(), link.clone(), alive.clone());
        std::thread::spawn(move || super::panel::serve_frames(sock, ring, link, alive));
    }
    {
        let (sock, link, alive) = (inst.sock.clone(), link.clone(), alive.clone());
        let touched = jetsam.as_ref().map(|j| j.join("tmp/x86sim-input"));
        std::thread::spawn(move || {
            if let Err(e) = super::panel::serve_input(sock.clone(), link, alive, touched) {
                eprintln!("retail: input socket {}: {e}", sock.display());
            }
        });
    }
    if let Some(j) = jetsam.clone() {
        let alive = alive.clone();
        std::thread::spawn(move || {
            if let Err(e) = crate::services::jetsam::run_retail(&j, &alive) {
                eprintln!("retail: jetsam: {e:#}");
            }
        });
    }
    let battery = inst.state_dir.join("battery.sock");
    let _ = std::fs::remove_file(&battery);
    {
        let (sock, alive) = (battery.clone(), alive.clone());
        std::thread::spawn(move || serve_battery(sock, fw.driver == super::Driver::Watch, alive));
    }
    // the GPU: gpu-host on the device's GPU, the guest's Metal driver in its root (docs/RETAIL.md "GPU")
    let gpu = super::gpu_for(&inst);
    let mut host = None;
    let gpu_sock = crate::rundir::run_dir().join(format!("x86sim-{}-gpu.sock", inst.id));
    // its video decoder ([`super::video`]; X86SIM_RETAIL_VIDEO=0: the guest's own): asked while gpu-host starts
    let video_log = inst.state_dir.join("video.log");
    let wanted = std::env::var("X86SIM_RETAIL_VIDEO").as_deref() != Ok("0") && super::video::takes(fw.driver);
    let video = gpu.as_ref().filter(|_| wanted).map(|g| {
        let (id, log) = (g.id.clone(), video_log.clone());
        (g.id.clone(), std::thread::spawn(move || super::video::probe(&id, &log)))
    });
    if let Some(g) = &gpu {
        match start_gpu_host(&inst.state_dir, &gpu_sock, g, &p.root, fw) {
            Ok(c) => {
                eprintln!("retail: GPU {} ({}, {})", g.name, g.pci, g.driver);
                host = Some(c);
            }
            Err(e) => eprintln!("retail: no GPU ({e:#}): software rendering"),
        }
    }
    let refresh = std::env::var("X86SIM_RETAIL_REFRESH").ok().filter(|v| v.parse::<u32>().is_ok()).unwrap_or_else(|| "60".into());
    let mut args: Vec<String> = vec![ikernel.display().to_string(), "--root".into(), p.root.display().to_string(), "--panel-port".into(), "0".into()];
    args.extend(["--panel-ring".into(), inst.ring.display().to_string()]);
    args.extend(["--panel-socket".into(), p.panel.display().to_string(), "--audio-socket".into(), p.audio.display().to_string()]);
    args.extend(["--battery-socket".into(), battery.display().to_string(), "--refresh".into(), refresh]);
    let mut env: Vec<&str> = Vec::new();
    if host.is_some() {
        // no GPU for cameracaptured (its video pipelines)
        args.extend(["--gpu".into(), gpu_sock.display().to_string()]);
        // (the virtual camera draws its preview with Metal; ikernel publishes no camera without)
        if !camera {
            args.extend(["--gpu-not".into(), "cameracaptured".into()]);
        }
        env.extend(gpu_env(fw.driver));
        if let Some((gpu, probe)) = video {
            let started = probe.join().unwrap_or_else(|_| Err(anyhow::anyhow!("panicked"))).and_then(|mask| {
                let options = super::video::options(mask, fw.driver);
                anyhow::ensure!(!options.is_empty(), "the GPU decodes none of its codecs ({})", video_log.display());
                super::video::serve(dir.join("avc.sock"), gpu, mask, video_log, alive.clone())?;
                Ok(options)
            });
            match started {
                Ok(options) => args.extend(options),
                Err(e) => eprintln!("retail: video on the CPU: {e:#}"),
            }
        }
    } else {
        // Core Animation's commits drawn as they come (software rendering: the asynchronous path's extra thread only
        // waits)
        env.push("CA_DISABLE_ASYNCHRONOUS=1");
    }
    let set = crate::instance::load_settings(dir);
    env.extend(set.extra_env.split_whitespace());
    // experiments: X86SIM_RETAIL_ENV's NAME=VALUE added, its -NAME left out
    let by_hand = std::env::var("X86SIM_RETAIL_ENV").unwrap_or_default();
    for kv in by_hand.split_whitespace() {
        match kv.strip_prefix('-') {
            Some(name) => env.retain(|e| e.split('=').next() != Some(name)),
            None => env.push(kv),
        }
    }
    for kv in env {
        args.extend(["--system-env".into(), kv.into()]);
    }
    args.extend(super::guest::ikernel_args(&p.root, dir, fw.driver));
    // a clock that can be slowed (x86sim clock), with the device feature "clock"
    if let Some(clock) = crate::clock::boot(dir)? {
        args.extend(["--clock-file".into(), clock.display().to_string()]);
    }
    if let Err(e) = super::guest::note_app_env(&p.root, dir) {
        eprintln!("retail: the features' parts in sim.env: {e:#}");
    }
    // the shared cache's translations saved across boots (ikernel --jit-cache; X86SIM_RETAIL_JITCACHE=0: off):
    // SpringBoard's, a shared read-only image every process maps; a warm boot ~32 s instead of ~58 s, 7 GB instead of
    // 10.4 (docs/RETAIL.md)
    if std::env::var("X86SIM_RETAIL_JITCACHE").as_deref() != Ok("0") {
        let jc = super::jit_cache_dir(fw, host.is_some());
        let _ = std::fs::create_dir_all(&jc);
        if std::env::var_os("IDROID_JIT_CACHE_TRAINER").is_none() {
            std::env::set_var("IDROID_JIT_CACHE_TRAINER", fw.trainer);
        }
        args.extend(["--jit-cache".into(), jc.display().to_string()]);
        // where this firmware's code was run before (made by ikernel --jit-list): without an image yet, the first is made
        // from it before iOS starts, which else translates everything as it comes, in every process
        let blocks = crate::aot::repo_root().join(format!("cli/libexec/arm64/retail-blocks-{}.blk", fw.id()));
        if blocks.is_file() {
            args.extend(["--jit-blocks".into(), blocks.display().to_string()]);
        }
        // the image of what every process ran, not the trainer alone (ikernel's union image, made anew on a boot that finds
        // enough new code). An iPhone starts with a third less CPU and 0.7 GB less memory, a Watch with half and
        // 1 GB
        if std::env::var_os("IDROID_JIT_UNION").is_none() {
            std::env::set_var("IDROID_JIT_UNION", "1");
        }
        if let Err(e) = huge_code(dir) {
            eprintln!("retail: the saved translations on 4 KB pages: {e:#}");
        }
    }
    // no watching for a message before a sleep (ikernel's --rcv-spin, 200 us, made for slow phone cores): here a Mac's
    // launches and a dragged window are as fast without, for 10-25 % less CPU
    if fw.driver == super::Driver::Mac {
        args.extend(["--rcv-spin".into(), "0".into()]);
    }
    // a Vision Pro's panel is not turned (iDroid's Kernel.java)
    if fw.driver == super::Driver::Vision {
        args.extend(["--touch-rotate".into(), "0".into()]);
    }
    // ikernel options by hand (experiments): X86SIM_RETAIL_ARGS, split at spaces; "--log missing" logs what ikernel does
    // not know, at every call (a Mac in use: 200 MB an hour)
    args.extend(std::env::var("X86SIM_RETAIL_ARGS").unwrap_or_default().split_whitespace().map(String::from));
    args.push("/sbin/launchd".into());
    // ikernel's gdbstub puts its socket at <X86SIM_A64_DEBUG_DIR>/x86sim-dbg-<SIMULATOR_UDID>-<gpid>.sock
    if let Some(id) = dir.file_name().and_then(|n| n.to_str()) {
        std::env::set_var("SIMULATOR_UDID", id);
    }
    std::env::set_var("X86SIM_A64_DEBUG_DIR", crate::rundir::run_dir());
    let argv: Vec<CString> = args.iter().map(cstr).collect();
    let _ = std::fs::write(&p.log, b"");
    let mut code = 0;
    loop {
        let middle = spawn_ikernel(dir, &argv, &p.log)?;
        eprintln!("retail: ikernel started (pid {middle}'s child; log {})", p.log.display());
        let st = loop {
            let mut st = 0;
            // SAFETY: waitpid on our own child
            let r = unsafe { libc::waitpid(middle, &mut st, libc::WNOHANG) };
            if r == middle {
                break Some(st);
            }
            if SIGNAL.load(Ordering::SeqCst) != 0 {
                // SAFETY: our own child; its death ends ikernel (parent-death signal) and so the whole device
                unsafe {
                    libc::kill(middle, libc::SIGKILL);
                    libc::waitpid(middle, &mut st, 0);
                }
                break None;
            }
            std::thread::sleep(Duration::from_millis(200));
        };
        let Some(st) = st else {
            eprintln!("retail: stopped");
            break;
        };
        code = if libc::WIFEXITED(st) { libc::WEXITSTATUS(st) } else { 128 + libc::WTERMSIG(st) };
        let word = std::fs::read_to_string(dir.join("ikernel.reboot")).unwrap_or_default();
        let _ = std::fs::remove_file(dir.join("ikernel.reboot"));
        // launchd's exit status says it too, when the file could not be written ('R' restart, 'H' halt)
        if word.trim() == "restart" || (word.is_empty() && code == 'R' as i32) {
            eprintln!("retail: restart");
            let _ = std::fs::remove_dir_all(dir.join(".ikernel-shm"));
            continue;
        }
        eprintln!("retail: ikernel ended ({})", if word.trim() == "halt" || code == 'H' as i32 { "shut down".to_string() } else { format!("status {code}") });
        if code == 'H' as i32 {
            code = 0;
        }
        break;
    }
    alive.store(false, Ordering::SeqCst);
    if let Some(mut h) = host {
        // SIGTERM: it writes its pipeline cache (up to 2.5 s), then ends
        crate::boot::proc::kill(h.id(), libc::SIGTERM);
        let t0 = std::time::Instant::now();
        while h.try_wait().ok().flatten().is_none() && t0.elapsed() < Duration::from_secs(4) {
            std::thread::sleep(Duration::from_millis(100));
        }
        let _ = h.kill();
        let _ = h.wait();
        let _ = std::fs::remove_file(&gpu_sock);
    }
    let _ = std::fs::remove_file(&p.pidfile);
    for s in [&p.panel, &p.audio, &battery, &inst.sock] {
        let _ = std::fs::remove_file(s);
    }
    Ok(code)
}

/// A tree of another group, as a setgid folder makes one, becomes the own group's: files keep their modes, folders
/// hand it on no more. (A user with one group alone can't make such a tree: nothing to test.)
#[test]
fn a_tree_of_another_group_becomes_the_own_groups() {
    let mut groups = [0; 64];
    // SAFETY: getgid has no preconditions; getgroups writes at most the count it is given
    let (gid, n) = unsafe { (libc::getgid(), libc::getgroups(groups.len() as i32, groups.as_mut_ptr())) };
    let Some(&other) = groups[..n.max(0) as usize].iter().find(|&&g| g != gid) else { return };
    let t = crate::dev::tempdir(&crate::aot::scratch(), "retail-setgid").unwrap();
    let set = |p: &Path, mode| std::fs::set_permissions(p, std::fs::Permissions::from_mode(mode)).unwrap();
    let is = |p: &Path| p.symlink_metadata().map(|m| (m.gid(), m.mode() & 0o7777)).unwrap();
    let top = t.0.join("root");
    let (sub, file, link) = (top.join("sub"), top.join("sub/file"), top.join("sub/link"));
    std::fs::create_dir_all(&sub).unwrap();
    std::fs::write(&file, "x").unwrap();
    std::os::unix::fs::symlink("nowhere", &link).unwrap();
    for p in [&link, &file, &sub, &top] {
        lchown(p, None, Some(other)).unwrap();
    }
    set(&file, 0o4755);
    set(&sub, 0o2750);
    set(&top, 0o2755);
    own_group(&top, gid, false).unwrap();
    assert_eq!((is(&top), is(&sub)), ((gid, 0o755), (other, 0o2750)), "the folder alone");
    lchown(&top, None, Some(other)).unwrap();
    own_group(&top, gid, true).unwrap();
    assert_eq!((is(&top), is(&sub), is(&file), is(&link).0), ((gid, 0o755), (gid, 0o750), (gid, 0o4755), gid));
}
