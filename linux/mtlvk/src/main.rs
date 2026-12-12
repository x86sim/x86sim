//! mtlvk: the native Linux half of x86Sim's Metal stand-in for the iOS simulator.
//!
//! metalhostd (a Darling process running Apple's MTLSimImplementation over our MTLDevice classes) connects
//! here over a Unix socket and forwards Metal objects and command buffers in the VKMTL protocol
//! (host/metalhostd/vkmtl_proto.h). mtlvk executes them on Vulkan through metal2vulkan-runtime. Buffer memory is
//! shared without copying: metalhostd passes the memfd behind each MTLBuffer (Darling syscall 599) and
//! mtlvk maps it and imports the pages into Vulkan (VK_EXT_external_memory_host).
//!
//! Usage: mtlvk [socket path]                 (default: var/run/mtlvk.sock, relative to the repo root)
//!        mtlvk tcp://<addr:port>             (TCP server, default 127.0.0.1:7390 on Windows; loopback unless MTLVK_ALLOW_REMOTE=1)
//!        mtlvk --bridge <host:port|auto> [socket path]  (Unix: proxy local Unix socket + memfds to a remote TCP mtlvk; also MTLVK_REMOTE)
//!        mtlvk selftest                      (memfd/mirror import, clear, blits on this GPU; no Darling needed)
//!        mtlvk selftest-compute [metallib]   (stage 4: kernels of tests/metal/shaders/probe.metallib)
//!        mtlvk --list-gpus                   (every Vulkan device as JSON: name, type, driver, the id MTLVK_DEVICE_ID takes; gpus.rs)

#[cfg(unix)]
mod bridge;
mod bufstate;
mod conn;
mod gpus;
mod hang;
mod memstat;
mod proto;
#[cfg(unix)]
mod udmabuf;

use metal2vulkan_runtime::Device;
use std::net::{SocketAddr, TcpListener, ToSocketAddrs};
#[cfg(unix)]
use std::os::unix::ffi::OsStrExt;
#[cfg(unix)]
use std::os::unix::net::UnixListener;
use std::sync::Arc;

#[cfg(unix)]
pub const DEFAULT_SOCKET: &str = "var/run/mtlvk.sock";
pub const DEFAULT_TCP: &str = "127.0.0.1:7390";

#[cfg(unix)]
extern "C" fn on_usr1(_: libc::c_int) {
    conn::STATS_REQ.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
}

/// The device mtlvk serves every phone on, among the Vulkan devices above metal2vulkan-runtime's floor:
/// MTLVK_DEVICE_ID's (a GPU's "<deviceUUID>,<vendor>:<device>", or "cpu" for lavapipe; gpus.rs), else MTLVK_DEVICE=<n>'s
/// (the n-th, in the loader's order), else a discrete GPU, an integrated one, the first, a CPU device last.
///
/// Dropped with the new runtime (metal2vulkan-runtime 0.2, upstream's rewrite): the old runtime's x86Sim RAM 2 options.
/// - Ray tracing withheld: the new runtime enables only the floor's extensions and those the consumer names
///   (`DeviceOptions::extensions`); it never asks for VK_KHR_acceleration_structure / ray_query, so NVIDIA's
///   libnvidia-rtcore stays out without a knob (MTLVK_RAYTRACING is gone).
/// - METAL2VULKAN_QUEUES=8: the new runtime takes one VkQueue for its work and a second for presenting, not the
///   family's 16.
/// - The in-memory memo (MTLVK_MEMO_MB): the new runtime keeps the last 1,024 compiled contents by its own rule, and
///   its lowerings on disk in `pipeline_cache_dir` (MTLVK_PIPELINE_CACHE, default $XDG_CACHE_HOME/metal2vulkan-rt;
///   MTLVK_PIPELINE_CACHE_MB caps the lowerings, default the runtime's 128).
pub fn open_device() -> Result<(Device, gpus::Gpu, String), String> {
    use metal2vulkan_runtime::{DeviceOptions, Instance};
    gpus::prepare_loader(false);
    let instance = Instance::new(&[]).map_err(|e| format!("Vulkan instance: {e}"))?;
    let mut physical = instance.physical_devices().map_err(|e| format!("physical devices: {e}"))?;
    let mut all = gpus::describe(instance.raw().1, &physical);
    let list_json = gpus::format_list(&all);
    for (p, g) in physical.iter().zip(&all) {
        if let Err(e) = p.check() {
            eprintln!("mtlvk: a Vulkan device below the runtime's floor: {} ({}): {e:?}", g.name, g.kind);
        }
    }
    let want = gpus::want();
    let Some((pick, note)) = gpus::pick(&all, &want) else {
        return Err("no Vulkan device above metal2vulkan-runtime's floor".into());
    };
    if let Some(n) = note {
        eprintln!("mtlvk: {n}");
    }
    let gpu = all.swap_remove(pick);
    eprintln!("mtlvk: GPU {} ({}, {}, {}) id {} [asked: {want}]", gpu.name, gpu.kind, gpu.driver, gpu.pci(), gpu.uuid);
    let physical = physical.swap_remove(pick);
    let mut o = DeviceOptions::default();
    let dir = std::env::var_os("MTLVK_PIPELINE_CACHE").map(std::path::PathBuf::from).or_else(|| {
        let base = std::env::var_os("XDG_CACHE_HOME")
            .map(std::path::PathBuf::from)
            .or_else(|| std::env::var_os("HOME").map(|h| std::path::Path::new(&h).join(".cache")))
            .or_else(|| std::env::var_os("LOCALAPPDATA").map(std::path::PathBuf::from))?;
        Some(base.join("metal2vulkan-rt"))
    });
    if dir.as_deref().is_some_and(|d| d.as_os_str() != "0") {
        o.pipeline_cache_dir = dir;
    }
    o.pipeline_cache_cap = std::env::var("MTLVK_PIPELINE_CACHE_MB").ok().and_then(|v| v.parse::<u64>().ok()).map(|mb| mb << 20);
    let device = Device::new(&physical, o).map_err(|e| format!("device: {e}"))?;
    conn::grant_indices(&device)?;
    Ok((device, gpu, list_json))
}

/// x86Sim RAM 2/8/14: every MTLVK_TRIM_EVERY seconds (default 5; 0 = never), give back what this process holds and
/// does not use: clean file pages (MTLVK_FILETRIM, memstat::FileTrim) and glibc's free arena pages (malloc_trim, after
/// a quiet tick and at least every minute).
///
/// x86Sim RAM 8: compiled contents (compute kernels and render pipelines, with their VkPipelines) no pipeline state's
/// creation looked up for MTLVK_PIPELINE_IDLE seconds (default 300; 0 = never) are forgotten from the device's map
/// (`Device::forget_idle_contents`, x86Sim's addition to the new runtime): the map keeps the last 1,024 for the
/// device's life otherwise, those of every app that ended among them. Each goes once no live state holds it.
///
/// Dropped with the old runtime: Device::trim_idle (spare command pools reset with RELEASE_RESOURCES or destroyed,
/// spare descriptor pools released). The new runtime records into at most 64 idle pools and keeps one descriptor set
/// for every pipeline; after a boot and nine apps NVIDIA's command memory (memstat nvctl-small) stayed at 21 MB, where
/// the old runtime's spares grew it to 126 MB.
fn start_trim(device: Device) {
    let every = std::env::var("MTLVK_TRIM_EVERY").ok().and_then(|v| v.parse::<f64>().ok()).unwrap_or(5.0);
    if every <= 0.0 {
        return;
    }
    let log = std::env::var_os("MTLVK_MEMSTATS").is_some();
    let file_trim_mb = std::env::var("MTLVK_FILETRIM").ok().and_then(|v| v.parse::<u64>().ok()).unwrap_or(8);
    let pipeline_idle = std::env::var("MTLVK_PIPELINE_IDLE").ok().and_then(|v| v.parse::<f64>().ok()).unwrap_or(300.0);
    let pipeline_idle = (pipeline_idle > 0.0).then(|| std::time::Duration::from_secs_f64(pipeline_idle));
    let _ = std::thread::Builder::new().name("trim".into()).spawn(move || {
        let mut last_malloc_trim = std::time::Instant::now();
        let mut ft = memstat::FileTrim::new(file_trim_mb << 10);
        loop {
            std::thread::sleep(std::time::Duration::from_secs_f64(every));
            let mut quiet = false;
            if let Some(idle) = pipeline_idle {
                let forgotten = device.forget_idle_contents(idle);
                if forgotten > 0 {
                    quiet = true;
                    if log {
                        eprintln!("mtlvk trim: {forgotten} idle compiled contents forgotten");
                    }
                }
            }
            if file_trim_mb > 0 {
                if let Some((before, after)) = ft.tick(every) {
                    quiet = true;
                    if log {
                        eprintln!("mtlvk trim: file pages {} -> {} MB", before >> 10, after >> 10);
                    }
                }
            }
            // glibc keeps freed pages of its arenas (an app's pipelines and command logs, gone with it); give back
            // the whole free pages after a quiet trim and at least every minute.
            #[cfg(unix)]
            if quiet || last_malloc_trim.elapsed().as_secs() >= 60 {
                last_malloc_trim = std::time::Instant::now();
                // SAFETY: plain libc call.
                let malloc = unsafe { libc::malloc_trim(0) != 0 };
                if log {
                    eprintln!("mtlvk trim: malloc_trim {malloc}");
                }
            }
            #[cfg(not(unix))]
            let _ = (&mut quiet, &mut last_malloc_trim);
        }
    });
}

/// Client connections being served (metalhostd's, one per phone process that renders).
static CONNS: std::sync::atomic::AtomicUsize = std::sync::atomic::AtomicUsize::new(0);

pub(crate) struct ConnGuard;
impl ConnGuard {
    pub(crate) fn new() -> Self {
        CONNS.fetch_add(1, std::sync::atomic::Ordering::SeqCst);
        ConnGuard
    }
}
impl Drop for ConnGuard {
    fn drop(&mut self) {
        CONNS.fetch_sub(1, std::sync::atomic::Ordering::SeqCst);
    }
}

/// Darlingservers (one per running phone) whose environment names `sock` as their phone's mtlvk.
#[cfg(unix)]
fn phone_users(sock: &str) -> usize {
    let want = format!("X86SIM_MTLVK_SOCKET={sock}");
    // Load 1: also a path naming the same socket through another root (a symlinked var dir), compared resolved
    let canon = |p: &std::path::Path| -> Option<std::path::PathBuf> { std::fs::canonicalize(p).ok().or_else(|| Some(std::fs::canonicalize(p.parent()?).ok()?.join(p.file_name()?))) };
    let mine = canon(std::path::Path::new(sock));
    let same = |kv: &[u8]| kv == want.as_bytes() || kv.strip_prefix(b"X86SIM_MTLVK_SOCKET=").is_some_and(|v| mine.is_some() && canon(std::path::Path::new(std::ffi::OsStr::from_bytes(v))) == mine);
    let rd = |p: &std::path::Path, f: &str| std::fs::read(p.join(f)).unwrap_or_default();
    std::fs::read_dir("/proc").into_iter().flatten().flatten().filter(|e| rd(&e.path(), "comm") == b"darlingserver\n").filter(|e| rd(&e.path(), "environ").split(|b| *b == 0).any(same)).count()
}

/// x86Sim RAM 5: an mtlvk lives as long as its phones. Every stop path (launcher GUI, x86sim-aot, the boot's
/// stop, a phone that crashed or was restarted onto another mtlvk) used to have to find and end it, and a
/// shared one whose last phone stopped through a path that did not look (or a phone that moved to a new mtlvk) stayed
/// up for good (~250-600 MB). Now mtlvk ends itself once it has had no client connection and no running phone naming
/// its socket (a darlingserver's X86SIM_MTLVK_SOCKET) for MTLVK_IDLE_EXIT seconds (default 30; 0 = never; a boot's
/// darlingserver exists ~1 s after mtlvk, and a restart's new darlingserver names the socket before its old one is
/// gone or within seconds). The socket is unlinked first, so a boot that looks for it starts a fresh mtlvk.
#[cfg(unix)]
pub(crate) fn start_idle_exit(sock: String) {
    let secs = std::env::var("MTLVK_IDLE_EXIT").ok().and_then(|v| v.parse::<f64>().ok()).unwrap_or(30.0);
    if secs <= 0.0 {
        return;
    }
    let ino = |p: &str| std::fs::metadata(p).ok().map(|m| std::os::unix::fs::MetadataExt::ino(&m));
    let mine = ino(&sock);
    let _ = std::thread::Builder::new().name("idle-exit".into()).spawn(move || {
        let mut idle_since = std::time::Instant::now();
        loop {
            std::thread::sleep(std::time::Duration::from_secs(2));
            if CONNS.load(std::sync::atomic::Ordering::SeqCst) > 0 || phone_users(&sock) > 0 {
                idle_since = std::time::Instant::now();
                continue;
            }
            if idle_since.elapsed().as_secs_f64() < secs {
                continue;
            }
            // another mtlvk may have taken the path over: leave its socket alone
            if mine.is_some() && ino(&sock) == mine {
                let _ = std::fs::remove_file(&sock);
                // its buffer state too (bufstate.rs): the launcher reads it as this helper's while the file is there
                let _ = std::fs::remove_file(format!("{sock}.state"));
            }
            std::thread::sleep(std::time::Duration::from_millis(300));
            if CONNS.load(std::sync::atomic::Ordering::SeqCst) == 0 {
                eprintln!("mtlvk: no phone and no connection for {secs} s: exiting (MTLVK_IDLE_EXIT)");
                std::process::exit(0);
            }
        }
    });
}

/// x86Sim RAM 8: glibc malloc for a long-lived process whose driver compiles. NVIDIA's compiler takes large
/// short-lived blocks on the threads that make pipelines, beside the pipelines' small long-lived objects; glibc
/// raises its mmap threshold to each large block freed (up to 32 MB), so later ones came from the arenas and left
/// them holed around the long-lived objects (after a gate run: 110 MB free in the arenas, malloc_trim returning
/// little). A fixed threshold (MTLVK_MMAP_THRESHOLD KiB, default 256; 0 = glibc's dynamic one) keeps large blocks
/// in their own mappings, returned at free; MTLVK_ARENA_MAX (default 4; 0 = glibc's 8 per core) bounds the arenas
/// the many short-lived threads (one per off-class compile, the pool's) spread over.
#[cfg(unix)]
fn tune_malloc() {
    let env = |k: &str, d: i32| std::env::var(k).ok().and_then(|v| v.parse::<i32>().ok()).unwrap_or(d);
    let threshold = env("MTLVK_MMAP_THRESHOLD", 256);
    let arenas = env("MTLVK_ARENA_MAX", 4);
    // SAFETY: plain libc calls, before any other thread starts.
    unsafe {
        if threshold > 0 {
            libc::mallopt(libc::M_MMAP_THRESHOLD, threshold << 10);
        }
        if arenas > 0 {
            libc::mallopt(libc::M_ARENA_MAX, arenas);
        }
    }
}

#[cfg(not(unix))]
fn tune_malloc() {}

/// Resolves a TCP listen address and refuses non-loopback addresses unless `allow_remote` is true.
fn check_tcp_bind_addr(addr: &str, allow_remote: bool) -> Result<Vec<SocketAddr>, String> {
    let addrs: Vec<SocketAddr> = addr.to_socket_addrs().map_err(|e| format!("invalid TCP address {addr}: {e}"))?.collect();
    if addrs.is_empty() {
        return Err(format!("invalid TCP address {addr}: resolved to no addresses"));
    }
    if !allow_remote && addrs.iter().any(|a| !a.ip().is_loopback()) {
        return Err(format!(
            "refusing to bind non-loopback address {addr} (VKMTL over TCP has no authentication; set MTLVK_ALLOW_REMOTE=1 to listen beyond loopback)"
        ));
    }
    Ok(addrs)
}

#[derive(Debug, PartialEq, Eq)]
enum Mode {
    ListGpus {
        bridge: Option<String>,
        fallback_local: bool,
    },
    Selftest,
    SelftestCompute {
        path: String,
    },
    ServeTcp {
        addr: String,
    },
    ServeStdio,
    #[cfg(unix)]
    ServeBridge {
        remote: String,
        sock: String,
        fallback_unix: bool,
    },
    #[cfg(unix)]
    ServeUnix {
        sock: String,
    },
}

#[cfg(unix)]
fn remote_disabled(val: &str) -> bool {
    let v = val.trim();
    v == "0" || v.eq_ignore_ascii_case("off") || v.eq_ignore_ascii_case("none")
}

fn parse_cli(args: &[String], env_remote: Option<&str>, env_tcp: Option<&str>, env_device_id: Option<&str>, auto_win_exe: Option<&str>) -> Result<Mode, String> {
    #[cfg(not(unix))]
    let _ = (env_remote, env_device_id, auto_win_exe);
    let mut bridge_arg: Option<String> = None;
    let mut rest: Vec<&str> = Vec::new();
    let mut i = 0;
    while i < args.len() {
        if args[i] == "--bridge" {
            let Some(val) = args.get(i + 1) else {
                return Err("--bridge requires <exec:mtlvk.exe|host:port|tcp://host:port|auto>".into());
            };
            bridge_arg = Some(val.clone());
            i += 2;
        } else if let Some(val) = args[i].strip_prefix("--bridge=") {
            bridge_arg = Some(val.to_string());
            i += 1;
        } else {
            rest.push(&args[i]);
            i += 1;
        }
    }

    #[cfg(not(unix))]
    if bridge_arg.is_some() {
        return Err("--bridge is only supported on Unix (run mtlvk.exe --stdio or mtlvk.exe tcp://127.0.0.1:7390 on Windows)".into());
    }

    let first = rest.first().copied();
    if matches!(first, Some("--list-gpus" | "list-gpus")) {
        #[cfg(unix)]
        let (bridge, fallback_local) = if let Some(b) = bridge_arg {
            (Some(b), false)
        } else if let Some(r) = env_remote.map(str::trim).filter(|s| !s.is_empty()) {
            if remote_disabled(r) {
                (None, false)
            } else {
                (Some(r.to_string()), false)
            }
        } else if let Some(exe) = auto_win_exe {
            (Some(format!("exec:{exe}")), true)
        } else {
            (None, false)
        };
        #[cfg(not(unix))]
        let (bridge, fallback_local) = (None, false);
        return Ok(Mode::ListGpus { bridge, fallback_local });
    }
    if first == Some("--stdio") {
        return Ok(Mode::ServeStdio);
    }
    if first == Some("selftest") {
        return Ok(Mode::Selftest);
    }
    if first == Some("selftest-compute") {
        let path = rest.get(1).copied().unwrap_or("tests/metal/shaders/probe.metallib").to_string();
        return Ok(Mode::SelftestCompute { path });
    }
    if let Some(addr) = first.and_then(|a| a.strip_prefix("tcp://")) {
        return Ok(Mode::ServeTcp { addr: addr.to_string() });
    }

    #[cfg(unix)]
    {
        let sock = first.unwrap_or(DEFAULT_SOCKET).to_string();
        let want_cpu = env_device_id.map(str::trim) == Some("cpu");
        let (remote, fallback_unix) = if let Some(b) = bridge_arg {
            (Some(b), false)
        } else if want_cpu {
            (None, false)
        } else if let Some(r) = env_remote.map(str::trim).filter(|s| !s.is_empty()) {
            if remote_disabled(r) {
                (None, false)
            } else {
                (Some(r.to_string()), false)
            }
        } else if let Some(exe) = auto_win_exe {
            (Some(format!("exec:{exe}")), true)
        } else {
            (None, false)
        };
        if let Some(remote) = remote {
            return Ok(Mode::ServeBridge { remote, sock, fallback_unix });
        }
        let _ = env_tcp;
        Ok(Mode::ServeUnix { sock })
    }

    #[cfg(not(unix))]
    {
        let addr = first
            .map(str::to_string)
            .or_else(|| env_tcp.filter(|s| !s.trim().is_empty()).map(str::to_string))
            .unwrap_or_else(|| DEFAULT_TCP.to_string());
        Ok(Mode::ServeTcp { addr })
    }
}

fn serve_tcp_loop(addrs: &[SocketAddr], addr: &str, allow_remote: bool, device: Device, gpu: &gpus::Gpu, list_json: String) -> ! {
    if allow_remote && addrs.iter().any(|a| !a.ip().is_loopback()) {
        eprintln!("mtlvk: WARNING: listening on non-loopback {addr} (MTLVK_ALLOW_REMOTE=1); VKMTL has no authentication");
    }
    let listener = TcpListener::bind(addrs).unwrap_or_else(|e| {
        eprintln!("mtlvk: bind tcp://{addr}: {e}");
        std::process::exit(1);
    });
    let bound = listener.local_addr().map(|a| a.to_string()).unwrap_or_else(|_| addr.to_string());
    eprintln!("mtlvk: listening on tcp://{bound}");
    let gpu_info = Arc::new((list_json, gpus::record_json(gpu)));
    for (n, stream) in listener.incoming().enumerate() {
        match stream {
            Ok(s) => {
                let device = device.clone();
                let gi = gpu_info.clone();
                let guard = ConnGuard::new();
                std::thread::Builder::new()
                    .name(format!("conn{n}"))
                    .spawn(move || {
                        let _g = guard;
                        conn::serve_tcp(n, device, s, gi)
                    })
                    .ok();
            }
            Err(e) => eprintln!("mtlvk: accept: {e}"),
        }
    }
    std::process::exit(0)
}

/// A selftest's verdict on stdout and as the exit code.
fn exit_with(what: &str, r: Result<(), String>) -> ! {
    match r {
        Ok(()) => {
            println!("{what}: PASS");
            std::process::exit(0)
        }
        Err(e) => {
            println!("{what}: FAIL: {e}");
            std::process::exit(1)
        }
    }
}

fn main() {
    tune_malloc();
    // x86Sim Speed 7: SIGUSR1 -> per-connection object counts on stderr (next request)
    #[cfg(unix)]
    // SAFETY: the handler only bumps an atomic.
    unsafe {
        libc::signal(libc::SIGUSR1, on_usr1 as extern "C" fn(libc::c_int) as libc::sighandler_t);
    }
    let args: Vec<String> = std::env::args().skip(1).collect();
    let env_remote = std::env::var("MTLVK_REMOTE").ok();
    let env_tcp = std::env::var("MTLVK_TCP_ADDR").ok();
    let env_device_id = std::env::var("MTLVK_DEVICE_ID").ok();
    #[cfg(unix)]
    let auto_win_exe = bridge::discover_win_exe();
    #[cfg(not(unix))]
    let auto_win_exe: Option<String> = None;
    let mode = parse_cli(&args, env_remote.as_deref(), env_tcp.as_deref(), env_device_id.as_deref(), auto_win_exe.as_deref()).unwrap_or_else(|e| {
        eprintln!("mtlvk: {e}");
        std::process::exit(2);
    });
    let mode = match mode {
        Mode::ListGpus { bridge, fallback_local } => {
            #[cfg(unix)]
            if let Some(remote) = bridge {
                match bridge::list_gpus(&remote) {
                    Ok(()) => std::process::exit(0),
                    Err(e) if fallback_local => {
                        eprintln!("mtlvk: WSL Windows GPU bridge unavailable ({e}); falling back to local Vulkan");
                    }
                    Err(e) => {
                        eprintln!("mtlvk: {e}");
                        std::process::exit(1);
                    }
                }
            }
            #[cfg(not(unix))]
            let _ = (bridge, fallback_local);
            std::process::exit(match gpus::list() {
                Ok(()) => 0,
                Err(e) => {
                    eprintln!("mtlvk: {e}");
                    1
                }
            });
        }
        #[cfg(unix)]
        Mode::ServeBridge { remote, sock, fallback_unix } => match bridge::run(&remote, &sock) {
            Ok(()) => std::process::exit(0),
            Err(e) if fallback_unix => {
                eprintln!("mtlvk: WSL Windows GPU bridge unavailable ({e}); falling back to local Vulkan");
                Mode::ServeUnix { sock }
            }
            Err(e) => {
                eprintln!("mtlvk: {e}");
                std::process::exit(1);
            }
        },
        other => other,
    };
    {
        // Validate TCP bind address before opening Vulkan so refused/bad addresses fail immediately.
        let tcp_bind = match &mode {
            Mode::ServeTcp { addr } => {
                let allow_remote = std::env::var("MTLVK_ALLOW_REMOTE").ok().as_deref() == Some("1");
                let addrs = check_tcp_bind_addr(addr, allow_remote).unwrap_or_else(|e| {
                    eprintln!("mtlvk: {e}");
                    std::process::exit(1);
                });
                Some((addrs, allow_remote))
            }
            _ => None,
        };
        let (device, gpu, list_json) = match open_device() {
            Ok(d) => d,
            Err(e) => {
                eprintln!("mtlvk: no Vulkan device: {e}");
                std::process::exit(1);
            }
        };
        let (name, registry) = conn::device_identity(&device);
        eprintln!("mtlvk: device {name} (registryID {registry:#x})");
        match mode {
            Mode::SelftestCompute { path } => {
                let data = std::fs::read(&path).unwrap_or_else(|e| {
                    eprintln!("mtlvk: {path}: {e}");
                    std::process::exit(1);
                });
                exit_with("mtlvk selftest-compute", conn::selftest_compute(&device, &data));
            }
            Mode::Selftest => {
                exit_with("mtlvk selftest", conn::selftest(&device));
            }
            Mode::ServeTcp { addr } => {
                let (addrs, allow_remote) = tcp_bind.unwrap();
                hang::start(device.clone());
                memstat::start(device.clone());
                start_trim(device.clone());
                serve_tcp_loop(&addrs, &addr, allow_remote, device, &gpu, list_json);
            }
            Mode::ServeStdio => {
                hang::start(device.clone());
                memstat::start(device.clone());
                start_trim(device.clone());
                let gpu_info = Arc::new((list_json, gpus::record_json(&gpu)));
                conn::serve_stdio(device, gpu_info);
            }
            #[cfg(unix)]
            Mode::ServeUnix { sock: path } => {
                hang::start(device.clone());
                memstat::start(device.clone());
                start_trim(device.clone());
                let _ = std::fs::remove_file(&path);
                if let Some(dir) = std::path::Path::new(&path).parent() {
                    let _ = std::fs::create_dir_all(dir);
                }
                gpus::record(&path, &gpu);
                let listener = UnixListener::bind(&path).unwrap_or_else(|e| {
                    eprintln!("mtlvk: bind {path}: {e}");
                    std::process::exit(1);
                });
                eprintln!("mtlvk: listening on {path}");
                bufstate::init(&path, &name);
                start_idle_exit(path.clone());
                for (n, stream) in listener.incoming().enumerate() {
                    match stream {
                        Ok(s) => {
                            let device = device.clone();
                            // counted until the thread ends, a panic included (the guard drops on unwind or if spawn fails)
                            let guard = ConnGuard::new();
                            std::thread::Builder::new()
                                .name(format!("conn{n}"))
                                .spawn(move || {
                                    let _g = guard;
                                    conn::serve(n, device, s)
                                })
                                .ok();
                        }
                        Err(e) => eprintln!("mtlvk: accept: {e}"),
                    }
                }
            }
            Mode::ListGpus { .. } => unreachable!(),
            #[cfg(unix)]
            Mode::ServeBridge { .. } => unreachable!(),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn tcp_bind_requires_loopback_by_default() {
        assert!(check_tcp_bind_addr("127.0.0.1:7390", false).is_ok());
        assert!(check_tcp_bind_addr("[::1]:7390", false).is_ok());
        assert!(check_tcp_bind_addr("0.0.0.0:7390", false).is_err());
        assert!(check_tcp_bind_addr("0.0.0.0:7390", true).is_ok());
    }

    #[test]
    fn cli_parses_tcp_and_selftest() {
        let s = |v: &[&str]| v.iter().map(|x| (*x).to_string()).collect::<Vec<_>>();
        assert_eq!(parse_cli(&s(&["tcp://127.0.0.1:7391"]), None, None, None, None).unwrap(), Mode::ServeTcp { addr: "127.0.0.1:7391".into() });
        assert_eq!(parse_cli(&s(&["--stdio"]), None, None, None, None).unwrap(), Mode::ServeStdio);
        assert_eq!(parse_cli(&s(&["selftest"]), None, None, None, None).unwrap(), Mode::Selftest);
        assert_eq!(
            parse_cli(&s(&["selftest-compute", "foo.metallib"]), None, None, None, None).unwrap(),
            Mode::SelftestCompute { path: "foo.metallib".into() }
        );
    }

    #[cfg(unix)]
    #[test]
    fn cli_parses_unix_and_bridge_modes() {
        let s = |v: &[&str]| v.iter().map(|x| (*x).to_string()).collect::<Vec<_>>();
        assert_eq!(parse_cli(&s(&[]), None, None, None, None).unwrap(), Mode::ServeUnix { sock: DEFAULT_SOCKET.into() });
        assert_eq!(
            parse_cli(&s(&["--bridge", "127.0.0.1:7390", "/tmp/a.sock"]), None, None, None, None).unwrap(),
            Mode::ServeBridge { remote: "127.0.0.1:7390".into(), sock: "/tmp/a.sock".into(), fallback_unix: false }
        );
        assert_eq!(
            parse_cli(&s(&["/tmp/a.sock"]), Some("auto"), None, None, None).unwrap(),
            Mode::ServeBridge { remote: "auto".into(), sock: "/tmp/a.sock".into(), fallback_unix: false }
        );
        // Auto-discovered Windows mtlvk.exe on WSL 2 becomes the zero-config default with safe local fallback.
        assert_eq!(
            parse_cli(&s(&["/tmp/a.sock"]), None, None, None, Some("/mnt/c/mtlvk.exe")).unwrap(),
            Mode::ServeBridge { remote: "exec:/mnt/c/mtlvk.exe".into(), sock: "/tmp/a.sock".into(), fallback_unix: true }
        );
        assert_eq!(
            parse_cli(&s(&["--list-gpus"]), None, None, None, Some("/mnt/c/mtlvk.exe")).unwrap(),
            Mode::ListGpus { bridge: Some("exec:/mnt/c/mtlvk.exe".into()), fallback_local: true }
        );
        // MTLVK_REMOTE=0 explicitly opts out of auto-discovered Windows GPU bridging.
        assert_eq!(parse_cli(&s(&["/tmp/a.sock"]), Some("0"), None, None, Some("/mnt/c/mtlvk.exe")).unwrap(), Mode::ServeUnix { sock: "/tmp/a.sock".into() });
        // MTLVK_DEVICE_ID=cpu bypasses both MTLVK_REMOTE and auto-discovered mtlvk.exe.
        assert_eq!(
            parse_cli(&s(&["/tmp/a.sock"]), Some("127.0.0.1:7390"), None, Some("cpu"), Some("/mnt/c/mtlvk.exe")).unwrap(),
            Mode::ServeUnix { sock: "/tmp/a.sock".into() }
        );
        assert_eq!(
            parse_cli(&s(&["--list-gpus"]), Some("127.0.0.1:7390"), None, None, None).unwrap(),
            Mode::ListGpus { bridge: Some("127.0.0.1:7390".into()), fallback_local: false }
        );
    }
}
