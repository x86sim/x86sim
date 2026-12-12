//! Unix-socket -> remote TCP bridge for `mtlvk` (e.g. WSL 2 -> Windows native `mtlvk.exe`).
//!
//! metalhostd connects to a local Unix socket and passes guest `MTLBuffer` / `IOSurface` memfds via
//! `SCM_RIGHTS`. This bridge maps those memfds locally on Unix, forwards `(st_dev, st_ino)` in an
//! extended `BUF_NEW` so `VRAM_TARGETS` works unchanged on the remote server, and synchronizes 4 KiB
//! dirty pages in both directions (`BUF_WRITE` before `TEX_NEW_BUF` / `CB_COMMIT`, `EV_BUF_SYNC`
//! before `EV_CB_DONE`).

use crate::proto::*;
use std::collections::HashMap;
use std::io::{BufReader, Read, Write};
use std::net::{Ipv4Addr, Shutdown, SocketAddr, TcpStream, ToSocketAddrs};
use std::os::fd::{AsRawFd, FromRawFd, OwnedFd};
use std::os::unix::net::{UnixListener, UnixStream};
use std::path::Path;
use std::process::{Child, Command, Stdio};
use std::sync::{Arc, Mutex};
use std::time::Duration;

const DEFAULT_PORT: u16 = 7390;

fn send_frame(w: &mut impl Write, op: u32, seq: u64, payload: &[u8]) -> std::io::Result<()> {
    let mut hdr = [0u8; 16];
    hdr[0..4].copy_from_slice(&op.to_le_bytes());
    hdr[4..8].copy_from_slice(&(payload.len() as u32).to_le_bytes());
    hdr[8..16].copy_from_slice(&seq.to_le_bytes());
    if payload.len() <= 65536 {
        let mut buf = Vec::with_capacity(16 + payload.len());
        buf.extend_from_slice(&hdr);
        buf.extend_from_slice(payload);
        w.write_all(&buf)
    } else {
        w.write_all(&hdr)?;
        w.write_all(payload)
    }
}

fn recv_frame_into(r: &mut impl Read, body: &mut Vec<u8>) -> std::io::Result<(u32, u64)> {
    let mut hdr = [0u8; 16];
    r.read_exact(&mut hdr)?;
    let op = u32::from_le_bytes(hdr[0..4].try_into().unwrap());
    let size = u32::from_le_bytes(hdr[4..8].try_into().unwrap()) as usize;
    let seq = u64::from_le_bytes(hdr[8..16].try_into().unwrap());
    body.resize(size, 0);
    if size > 0 {
        r.read_exact(body)?;
    }
    Ok((op, seq))
}

fn recv_frame(r: &mut impl Read) -> std::io::Result<(u32, u64, Vec<u8>)> {
    let mut body = Vec::new();
    let (op, seq) = recv_frame_into(r, &mut body)?;
    Ok((op, seq, body))
}

/// Parses Linux `/proc/net/route` for the default gateway IPv4 address (WSL 2 NAT host IP).
fn parse_default_gateway(route_table: &str) -> Option<Ipv4Addr> {
    for line in route_table.lines().skip(1) {
        let cols: Vec<&str> = line.split_whitespace().collect();
        if cols.len() < 4 {
            continue;
        }
        // Destination == 00000000 and RTF_GATEWAY (0x2) set.
        let dest = u32::from_str_radix(cols[1], 16).ok()?;
        let gw = u32::from_str_radix(cols[2], 16).ok()?;
        let flags = u32::from_str_radix(cols[3], 16).ok()?;
        if dest == 0 && (flags & 0x2) != 0 && gw != 0 {
            return Some(Ipv4Addr::from(gw.to_le_bytes()));
        }
    }
    None
}

fn probe_tcp(addr: &str, timeout: Duration) -> bool {
    let Ok(addrs) = addr.to_socket_addrs() else { return false };
    for a in addrs {
        if TcpStream::connect_timeout(&a, timeout).is_ok() {
            return true;
        }
    }
    false
}

/// Remote transport target for `--bridge` / `MTLVK_REMOTE`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum RemoteTarget {
    /// Connect to a remote VKMTL TCP server (`host:port`, `tcp://host:port`, or `auto`).
    Tcp(String),
    /// Spawn a host executable with `--stdio` over binary stdin/stdout (e.g. WSL 2 interop `hvsocket` pipe to Windows `mtlvk.exe`).
    Exec(String),
}

impl std::fmt::Display for RemoteTarget {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            RemoteTarget::Tcp(a) => write!(f, "tcp://{a}"),
            RemoteTarget::Exec(p) => write!(f, "exec:{p}"),
        }
    }
}

/// Returns true when `/proc/sys/kernel/osrelease` identifies WSL (Windows Subsystem for Linux).
fn is_wsl_osrelease(osrelease: &str) -> bool {
    let lower = osrelease.to_ascii_lowercase();
    lower.contains("microsoft") || lower.contains("wsl")
}

/// Returns true when running inside WSL on Linux.
pub fn is_wsl() -> bool {
    std::fs::read_to_string("/proc/sys/kernel/osrelease").is_ok_and(|s| is_wsl_osrelease(&s))
}

/// Finds a live WSL 2 interop socket (`/run/WSL/<pid>_interop`) when `WSL_INTEROP` is unset
/// (for example, when `mtlvk` is launched inside a `systemd --user` scope or `x86sim serve`).
fn find_wsl_interop() -> Option<std::path::PathBuf> {
    if let Some(p) = std::env::var_os("WSL_INTEROP").filter(|v| !v.is_empty()).map(std::path::PathBuf::from) {
        if p.exists() {
            return Some(p);
        }
    }
    let entries = std::fs::read_dir("/run/WSL").ok()?;
    let mut best: Option<(std::time::SystemTime, std::path::PathBuf)> = None;
    for e in entries.flatten() {
        let name = e.file_name();
        let Some(s) = name.to_str() else { continue };
        let Some(pid_str) = s.strip_suffix("_interop") else { continue };
        if !pid_str.bytes().all(|b| b.is_ascii_digit()) || pid_str.is_empty() {
            continue;
        }
        if !Path::new(&format!("/proc/{pid_str}")).exists() {
            continue;
        }
        let mtime = e.metadata().and_then(|m| m.modified()).unwrap_or(std::time::UNIX_EPOCH);
        if best.as_ref().is_none_or(|(bt, _)| mtime >= *bt) {
            best = Some((mtime, e.path()));
        }
    }
    best.map(|(_, p)| p)
}

/// Discovers a Windows `mtlvk.exe` reachable from WSL 2:
/// 1. `MTLVK_WIN_EXE` environment variable
/// 2. `mtlvk.exe` next to the current Linux `mtlvk` executable
/// 3. `mtlvk.exe` on `PATH`
pub fn discover_win_exe() -> Option<String> {
    if !is_wsl() {
        return None;
    }
    if let Some(p) = std::env::var_os("MTLVK_WIN_EXE").filter(|v| !v.is_empty()) {
        let path = Path::new(&p);
        if path.is_file() {
            return Some(path.to_string_lossy().into_owned());
        }
    }
    if let Ok(exe) = std::env::current_exe() {
        if let Some(dir) = exe.parent() {
            let sibling = dir.join("mtlvk.exe");
            if sibling.is_file() {
                return Some(sibling.to_string_lossy().into_owned());
            }
        }
    }
    if let Some(paths) = std::env::var_os("PATH") {
        for dir in std::env::split_paths(&paths) {
            let cand = dir.join("mtlvk.exe");
            if cand.is_file() {
                return Some(cand.to_string_lossy().into_owned());
            }
        }
    }
    None
}

/// Resolves `--bridge` / `MTLVK_REMOTE` (`exec:<path>`, `stdio:<path>`, `host:port`, `tcp://host:port`, or `auto`).
/// `auto` prefers a discovered Windows `mtlvk.exe` over WSL 2 `hvsocket` (`--stdio`) when on WSL,
/// then tries `127.0.0.1:7390` (WSL 2 mirrored / localhost forwarding), then the default IPv4 gateway
/// from `/proc/net/route` on port 7390 (WSL 2 NAT mode).
pub fn resolve_remote(spec: &str) -> Result<RemoteTarget, String> {
    let s = spec.trim();
    if let Some(exe) = s.strip_prefix("exec:").or_else(|| s.strip_prefix("stdio:")) {
        let exe = exe.trim();
        if exe.is_empty() {
            return Err("empty executable path for exec:/stdio: bridge".into());
        }
        return Ok(RemoteTarget::Exec(exe.to_string()));
    }
    let s = s.strip_prefix("tcp://").unwrap_or(s);
    if s.eq_ignore_ascii_case("auto") {
        if let Some(exe) = discover_win_exe() {
            return Ok(RemoteTarget::Exec(exe));
        }
        let local = format!("127.0.0.1:{DEFAULT_PORT}");
        let timeout = Duration::from_millis(500);
        if probe_tcp(&local, timeout) {
            return Ok(RemoteTarget::Tcp(local));
        }
        let mut tried = vec![local];
        if let Ok(table) = std::fs::read_to_string("/proc/net/route") {
            if let Some(gw) = parse_default_gateway(&table) {
                let candidate = format!("{gw}:{DEFAULT_PORT}");
                if probe_tcp(&candidate, timeout) {
                    return Ok(RemoteTarget::Tcp(candidate));
                }
                tried.push(candidate);
            }
        }
        return Err(format!("cannot reach remote mtlvk (tried {}; place mtlvk.exe beside mtlvk or start mtlvk.exe on Windows)", tried.join(", ")));
    }
    if s.is_empty() {
        return Err("empty remote address (want exec:<mtlvk.exe>, host:port, tcp://host:port, or auto)".into());
    }
    if s.contains(':') {
        Ok(RemoteTarget::Tcp(s.to_string()))
    } else {
        Ok(RemoteTarget::Tcp(format!("{s}:{DEFAULT_PORT}")))
    }
}

fn spawn_stdio_server(exe: &str) -> Result<Child, String> {
    let mut cmd = Command::new(exe);
    cmd.arg("--stdio").stdin(Stdio::piped()).stdout(Stdio::piped());
    if let Some(interop) = find_wsl_interop() {
        cmd.env("WSL_INTEROP", interop);
    }
    if let Ok(log_path) = std::env::var("MTLVK_STDIO_LOG") {
        if !log_path.trim().is_empty() {
            let f = std::fs::OpenOptions::new()
                .create(true)
                .append(true)
                .open(&log_path)
                .map_err(|e| format!("open MTLVK_STDIO_LOG {log_path}: {e}"))?;
            cmd.stderr(Stdio::from(f));
        } else {
            cmd.stderr(Stdio::inherit());
        }
    } else {
        cmd.stderr(Stdio::inherit());
    }
    // Forward MTLVK_* knobs across WSL 2 interop into the Windows child via WSLENV.
    const FORWARD_VARS: &str = "MTLVK_TIMING:MTLVK_SYNC_STATS:MTLVK_SYNC_LZ4:MTLVK_GPU:MTLVK_DEVICE_ID:MTLVK_SKIP_OFFSCREEN_SYNC:MTLVK_VRAM_TARGETS:MTLVK_LOG:MTLVK_HANG_SECS:MTLVK_PIPELINE_CACHE_MB";
    let wslenv = match std::env::var("WSLENV") {
        Ok(cur) if !cur.trim().is_empty() => format!("{cur}:{FORWARD_VARS}"),
        _ => FORWARD_VARS.to_string(),
    };
    cmd.env("WSLENV", wslenv);
    cmd.spawn().map_err(|e| format!("spawn {exe} --stdio: {e}"))
}

fn connect_tcp(remote: &str) -> Result<TcpStream, String> {
    let addrs: Vec<SocketAddr> = remote.to_socket_addrs().map_err(|e| format!("resolve {remote}: {e}"))?.collect();
    if addrs.is_empty() {
        return Err(format!("resolve {remote}: no addresses"));
    }
    let mut last_err = None;
    for a in addrs {
        match TcpStream::connect_timeout(&a, Duration::from_secs(5)) {
            Ok(s) => {
                let _ = s.set_nodelay(true);
                let sz: libc::c_int = 4 << 20;
                // SAFETY: standard setsockopt on our connected TCP socket.
                unsafe {
                    libc::setsockopt(s.as_raw_fd(), libc::SOL_SOCKET, libc::SO_SNDBUF, &sz as *const _ as *const libc::c_void, std::mem::size_of_val(&sz) as libc::socklen_t);
                    libc::setsockopt(s.as_raw_fd(), libc::SOL_SOCKET, libc::SO_RCVBUF, &sz as *const _ as *const libc::c_void, std::mem::size_of_val(&sz) as libc::socklen_t);
                }
                return Ok(s);
            }
            Err(e) => last_err = Some(e),
        }
    }
    Err(format!("connect {remote}: {}", last_err.map(|e| e.to_string()).unwrap_or_else(|| "failed".into())))
}

fn parse_list_gpus_reply(op: u32, body: &[u8]) -> Result<(String, String), String> {
    if op != (LIST_GPUS | REPLY) {
        return Err(format!("unexpected LIST_GPUS reply op {op:#x}"));
    }
    let mut r = Rd::new(body);
    let l1 = r.u32() as usize;
    let list_json = String::from_utf8_lossy(r.bytes(l1)).into_owned();
    let l2 = r.u32() as usize;
    let active_json = String::from_utf8_lossy(r.bytes(l2)).into_owned();
    if r.short {
        return Err("truncated LIST_GPUS reply".into());
    }
    Ok((list_json, active_json))
}

/// Queries the remote server's GPU list and active `.gpu` JSON record (`LIST_GPUS`).
pub fn query_remote_gpus(target: &RemoteTarget) -> Result<(String, String), String> {
    match target {
        RemoteTarget::Tcp(remote) => {
            let mut s = connect_tcp(remote)?;
            let _ = s.set_read_timeout(Some(Duration::from_secs(10)));
            let _ = s.set_write_timeout(Some(Duration::from_secs(10)));
            send_frame(&mut s, LIST_GPUS, 1, &[]).map_err(|e| format!("send LIST_GPUS to {remote}: {e}"))?;
            let (op, _seq, body) = recv_frame(&mut s).map_err(|e| format!("read LIST_GPUS from {remote}: {e}"))?;
            parse_list_gpus_reply(op, &body)
        }
        RemoteTarget::Exec(exe) => {
            let mut child = spawn_stdio_server(exe)?;
            let mut stdin = child.stdin.take().ok_or_else(|| format!("{exe}: missing stdin"))?;
            let mut stdout = child.stdout.take().ok_or_else(|| format!("{exe}: missing stdout"))?;
            let res = (|| -> Result<(String, String), String> {
                send_frame(&mut stdin, LIST_GPUS, 1, &[]).map_err(|e| format!("send LIST_GPUS to {exe}: {e}"))?;
                let (op, _seq, body) = recv_frame(&mut stdout).map_err(|e| format!("read LIST_GPUS from {exe}: {e}"))?;
                parse_list_gpus_reply(op, &body)
            })();
            drop(stdin);
            drop(stdout);
            let _ = child.wait();
            res
        }
    }
}

/// Merges local Unix CPU (lavapipe) device rows into a remote `LIST_GPUS` JSON array so `x86sim gpu`
/// and the hub continue offering `cpu` alongside bridged remote GPUs.
fn merge_gpu_list_json(remote_json: &str, local_cpu_rows: &[String]) -> String {
    if local_cpu_rows.is_empty() || remote_json.contains("\"type\":\"cpu\"") {
        return remote_json.to_string();
    }
    let trimmed = remote_json.trim();
    let Some(inner) = trimmed.strip_prefix('[').and_then(|s| s.strip_suffix(']')) else {
        return remote_json.to_string();
    };
    if inner.trim().is_empty() {
        format!("[{}]", local_cpu_rows.join(",\n "))
    } else {
        format!("[{inner},\n {}]", local_cpu_rows.join(",\n "))
    }
}

/// `mtlvk --bridge <remote> --list-gpus` (or `MTLVK_REMOTE=... mtlvk --list-gpus`).
pub fn list_gpus(spec: &str) -> Result<(), String> {
    let remote = resolve_remote(spec)?;
    let (list_json, _) = query_remote_gpus(&remote)?;
    let start_index = list_json.matches("\"index\":").count();
    let local_cpu = crate::gpus::local_cpu_json_rows(start_index);
    println!("{}", merge_gpu_list_json(&list_json, &local_cpu));
    Ok(())
}

/// Replaces `"pid":<old>` in a `.gpu` JSON record with the local bridge's PID.
fn replace_pid_in_json(json: &str, pid: u32) -> String {
    let Some(pos) = json.rfind("\"pid\":") else { return json.to_string() };
    let val_start = pos + 6;
    let Some(rel_end) = json[val_start..].find([',', '}']) else { return json.to_string() };
    format!("{}{pid}{}", &json[..val_start], &json[val_start + rel_end..])
}

/// Extracts a string value for `"key":"..."` from a compact JSON object (handling `\"` and `\\`).
fn extract_json_str(json: &str, key: &str) -> Option<String> {
    let pat = format!("\"{key}\":\"");
    let start = json.find(&pat)? + pat.len();
    let mut out = String::new();
    let mut esc = false;
    for c in json[start..].chars() {
        if esc {
            out.push(c);
            esc = false;
        } else if c == '\\' {
            esc = true;
        } else if c == '"' {
            return Some(out);
        } else {
            out.push(c);
        }
    }
    None
}

fn write_atomic(path: &Path, content: &str) {
    let mut tmp = path.as_os_str().to_os_string();
    tmp.push(".tmp");
    let tmp = std::path::PathBuf::from(tmp);
    if std::fs::write(&tmp, content).is_ok() {
        let _ = std::fs::rename(&tmp, path);
    }
}

struct MappedBuf {
    map_base: *mut u8,
    map_len: usize,
    ptr: *mut u8,
    len: usize,
    shadow: Vec<u8>,
}

// SAFETY: `MappedBuf` owns a `MAP_SHARED` mapping and is only accessed while holding its `Mutex`.
unsafe impl Send for MappedBuf {}

impl Drop for MappedBuf {
    fn drop(&mut self) {
        if !self.map_base.is_null() && self.map_len > 0 {
            // SAFETY: unmapping the mapping we created in `map_memfd`.
            unsafe { libc::munmap(self.map_base.cast(), self.map_len) };
        }
    }
}

impl MappedBuf {
    fn map_memfd(fd: &OwnedFd, off: u64, length: u64) -> std::io::Result<Self> {
        let page = SYNC_PAGE as u64;
        let map_off = off & !(page - 1);
        let delta = off - map_off;
        let map_len = ((delta + length.max(1) + page - 1) & !(page - 1)) as usize;
        // SAFETY: mapping a memfd passed over SCM_RIGHTS.
        let base = unsafe { libc::mmap(std::ptr::null_mut(), map_len, libc::PROT_READ | libc::PROT_WRITE, libc::MAP_SHARED, fd.as_raw_fd(), map_off as libc::off_t) };
        if base == libc::MAP_FAILED {
            return Err(std::io::Error::last_os_error());
        }
        let map_base = base.cast::<u8>();
        // SAFETY: `delta + length <= map_len`.
        let ptr = unsafe { map_base.add(delta as usize) };
        Ok(MappedBuf { map_base, map_len, ptr, len: length as usize, shadow: vec![0u8; length as usize] })
    }

    fn as_slice(&self) -> &[u8] {
        if self.len == 0 {
            return &[];
        }
        // SAFETY: `ptr..ptr+len` lies within our live `mmap`.
        unsafe { std::slice::from_raw_parts(self.ptr, self.len) }
    }

    fn write_synced(&mut self, off: usize, data: &[u8]) {
        if off <= self.len && data.len() <= self.len - off && !data.is_empty() {
            // SAFETY: `off + data.len() <= self.len` within our live `MAP_SHARED` mapping.
            unsafe { std::ptr::copy_nonoverlapping(data.as_ptr(), self.ptr.add(off), data.len()) };
            self.shadow[off..off + data.len()].copy_from_slice(data);
        }
    }

    fn write_synced_lz4(&mut self, off: usize, raw_len: usize, comp: &[u8]) {
        if off <= self.len && raw_len <= self.len - off && raw_len > 0 {
            // Decompress directly into `shadow` (zero extra allocation), then copy to the shared mmap.
            if let Ok(dec) = lz4_flex::block::decompress_into(comp, &mut self.shadow[off..off + raw_len]) {
                if dec > 0 {
                    // SAFETY: `off + dec <= self.len` within our live `MAP_SHARED` mapping.
                    unsafe { std::ptr::copy_nonoverlapping(self.shadow.as_ptr().add(off), self.ptr.add(off), dec) };
                }
            }
        }
    }
}

#[derive(Default)]
struct BridgeMirrors {
    by_id: HashMap<u64, Arc<Mutex<MappedBuf>>>,
    /// Deduplicates mappings of the same guest memfd `(dev, ino, off, length)` across buffer IDs,
    /// matching `State::shared_remote_mirrors` on the remote server 1:1 so secondary `BUF_NEW`s over
    /// an already-synced IOSurface never bounce stale shadow diffs back over TCP.
    by_key: HashMap<(u64, u64, u64, u64), (Arc<Mutex<MappedBuf>>, usize)>,
    id_keys: HashMap<u64, (u64, u64, u64, u64)>,
}

impl BridgeMirrors {
    fn remove_id(&mut self, id: u64) {
        self.by_id.remove(&id);
        if let Some(k) = self.id_keys.remove(&id) {
            if let Some((_, count)) = self.by_key.get_mut(&k) {
                *count = count.saturating_sub(1);
                if *count == 0 {
                    self.by_key.remove(&k);
                }
            }
        }
    }
}

struct BridgeConn {
    mirrors: Mutex<BridgeMirrors>,
}

impl BridgeConn {
    fn push_dirty_buf<W: Write>(remote: &mut W, scratch: &mut Vec<u8>, id: u64, m: &mut MappedBuf) -> std::io::Result<()> {
        if m.len == 0 {
            return Ok(());
        }
        let cur_ptr = m.ptr;
        let len = m.len;
        // SAFETY: `cur_ptr..cur_ptr+len` is a live mmap disjoint from `m.shadow`.
        let cur = unsafe { std::slice::from_raw_parts(cur_ptr, len) };
        let mut res: std::io::Result<()> = Ok(());
        diff_dirty_pages(cur, &mut m.shadow, |off, chunk| {
            if res.is_err() {
                return;
            }
            encode_sync_frame(scratch, BUF_WRITE, BUF_WRITE_LZ4, id, off as u64, chunk);
            res = remote.write_all(scratch);
        });
        res
    }

    fn push_all_dirty<W: Write>(&self, remote: &mut W, scratch: &mut Vec<u8>) -> std::io::Result<()> {
        let items: Vec<(u64, Arc<Mutex<MappedBuf>>)> = {
            let map = self.mirrors.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
            map.by_id.iter().map(|(&id, m)| (id, m.clone())).collect()
        };
        for (id, arc) in items {
            let mut m = arc.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
            Self::push_dirty_buf(remote, scratch, id, &mut m)?;
        }
        Ok(())
    }

    fn push_dirty_ids<W: Write>(&self, remote: &mut W, scratch: &mut Vec<u8>, ids: &[u64]) -> std::io::Result<()> {
        if ids.is_empty() {
            return Ok(());
        }
        let items: Vec<(u64, Arc<Mutex<MappedBuf>>)> = {
            let map = self.mirrors.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
            ids.iter().filter_map(|&id| map.by_id.get(&id).map(|m| (id, m.clone()))).collect()
        };
        for (id, arc) in items {
            let mut m = arc.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
            Self::push_dirty_buf(remote, scratch, id, &mut m)?;
        }
        Ok(())
    }

    fn run_remote_to_unix<R: Read>(&self, mut remote: R, mut unix: UnixStream) {
        // Reuse a single scratch buffer across frames to avoid glibc mmap/munmap page-fault storms.
        let mut body = Vec::new();
        while let Ok((op, seq)) = recv_frame_into(&mut remote, &mut body) {
            if (op == EV_BUF_SYNC || op == EV_BUF_SYNC_LZ4) && body.len() >= 24 {
                let mut r = Rd::new(&body);
                let (id, off, raw_len) = (r.u64(), r.u64() as usize, r.u64() as usize);
                let target = {
                    let map = self.mirrors.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
                    map.by_id.get(&id).cloned()
                };
                if let Some(arc) = target {
                    if op == EV_BUF_SYNC {
                        let data = r.bytes(raw_len);
                        if !r.short {
                            let mut m = arc.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
                            m.write_synced(off, data);
                        }
                    } else {
                        let comp = r.rest();
                        let mut m = arc.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
                        m.write_synced_lz4(off, raw_len, comp);
                    }
                }
                continue;
            }
            if send_frame(&mut unix, op, seq, &body).is_err() {
                break;
            }
        }
        let _ = unix.shutdown(Shutdown::Both);
    }

    fn run_unix_to_remote<W: Write>(&self, mut unix: UnixStream, mut remote: W) {
        let unix_fd = unix.as_raw_fd();
        // Maps each TEX_NEW_BUF texture (and views of it) to its backing buffer ID so CB_COMMIT
        // only scans dirty pages for buffers referenced by that command buffer.
        let mut tex_buf: HashMap<u64, u64> = HashMap::new();
        let mut body = Vec::new();
        let mut scratch = Vec::new();
        while let Ok((hdr, passed)) = crate::conn::recv_header(unix_fd) {
            // SAFETY: `recv_header` received this fd via SCM_RIGHTS; we own it exclusively.
            let fd = passed.map(|f| unsafe { OwnedFd::from_raw_fd(f) });
            let op = u32::from_le_bytes(hdr[0..4].try_into().unwrap());
            let size = u32::from_le_bytes(hdr[4..8].try_into().unwrap()) as usize;
            let seq = u64::from_le_bytes(hdr[8..16].try_into().unwrap());
            body.resize(size, 0);
            if size > 0 && unix.read_exact(&mut body).is_err() {
                break;
            }

            if op == BUF_NEW && body.len() >= 40 {
                if let Some(fd) = fd {
                    let mut r = Rd::new(&body);
                    let (id, length, _opts, off, _has_fd, shared) = (r.u64(), r.u64(), r.u64(), r.u64(), r.u32(), r.u32());
                    // SAFETY: fstat of our own OwnedFd.
                    let mut st: libc::stat = unsafe { std::mem::zeroed() };
                    let (dev, ino) = if unsafe { libc::fstat(fd.as_raw_fd(), &mut st) } == 0 { (st.st_dev as u64, st.st_ino as u64) } else { (0, 0) };

                    if shared != 0 {
                        let dedup_key = (dev != 0 || ino != 0).then_some((dev, ino, off, length));
                        let reused = dedup_key.and_then(|dk| {
                            let mut map = self.mirrors.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
                            map.remove_id(id);
                            if let Some((arc, count)) = map.by_key.get_mut(&dk) {
                                *count += 1;
                                let arc = arc.clone();
                                map.by_id.insert(id, arc.clone());
                                map.id_keys.insert(id, dk);
                                Some(arc)
                            } else {
                                None
                            }
                        });
                        let mapped = match reused {
                            Some(arc) => Ok((arc, true)),
                            None => MappedBuf::map_memfd(&fd, off, length).map(|m| {
                                let arc = Arc::new(Mutex::new(m));
                                let mut map = self.mirrors.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
                                map.remove_id(id);
                                map.by_id.insert(id, arc.clone());
                                if let Some(dk) = dedup_key {
                                    map.by_key.insert(dk, (arc.clone(), 1));
                                    map.id_keys.insert(id, dk);
                                }
                                (arc, false)
                            }),
                        };
                        match mapped {
                            Ok((arc, was_reused)) => {
                                drop(fd);
                                // Extended BUF_NEW: has_fd=0, shared=1, + trailing (dev, ino).
                                let mut ext = Vec::with_capacity(56);
                                ext.extend_from_slice(&body[..32]);
                                ext.extend_from_slice(&0u32.to_le_bytes()); // has_fd = 0
                                ext.extend_from_slice(&1u32.to_le_bytes()); // shared = 1 (bridge marker)
                                ext.extend_from_slice(&dev.to_le_bytes());
                                ext.extend_from_slice(&ino.to_le_bytes());
                                if send_frame(&mut remote, BUF_NEW, seq, &ext).is_err() {
                                    break;
                                }
                                let mut m = arc.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
                                let initial_ok = if was_reused || m.as_slice().iter().any(|&b| b != 0) {
                                    Self::push_dirty_buf(&mut remote, &mut scratch, id, &mut m).is_ok()
                                } else {
                                    true
                                };
                                if !initial_ok {
                                    break;
                                }
                                continue;
                            }
                            Err(e) => {
                                eprintln!("mtlvk bridge: mmap failed for buf {id:#x} ({e}); falling back to copied=1");
                            }
                        }
                    }
                    // Snapshot buffer (shared == 0) or mmap failure: keep has_fd=1 so remote replies copied=1.
                    drop(fd);
                    if send_frame(&mut remote, op, seq, &body).is_err() {
                        break;
                    }
                    continue;
                }
            }
            drop(fd);

            if op == TEX_NEW_BUF && body.len() >= 16 {
                let tex_id = u64::from_le_bytes(body[0..8].try_into().unwrap());
                let buf_id = u64::from_le_bytes(body[8..16].try_into().unwrap());
                tex_buf.insert(tex_id, buf_id);
                let target = {
                    let map = self.mirrors.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
                    map.by_id.get(&buf_id).cloned()
                };
                if let Some(arc) = target {
                    let mut m = arc.lock().unwrap_or_else(std::sync::PoisonError::into_inner);
                    if Self::push_dirty_buf(&mut remote, &mut scratch, buf_id, &mut m).is_err() {
                        break;
                    }
                }
            } else if op == TEX_VIEW && body.len() >= 16 {
                let tex_id = u64::from_le_bytes(body[0..8].try_into().unwrap());
                let parent_id = u64::from_le_bytes(body[8..16].try_into().unwrap());
                if let Some(&buf_id) = tex_buf.get(&parent_id) {
                    tex_buf.insert(tex_id, buf_id);
                }
            } else if op == CB_COMMIT {
                let ok = match collect_cb_refs(&body) {
                    Some((mut bufs, texes)) => {
                        for t in texes {
                            if let Some(&b) = tex_buf.get(&t) {
                                if !bufs.contains(&b) {
                                    bufs.push(b);
                                }
                            }
                        }
                        self.push_dirty_ids(&mut remote, &mut scratch, &bufs).is_ok()
                    }
                    None => self.push_all_dirty(&mut remote, &mut scratch).is_ok(),
                };
                if !ok {
                    break;
                }
            } else if op == OBJ_DEL && body.len() >= 8 {
                let id = u64::from_le_bytes(body[0..8].try_into().unwrap());
                tex_buf.remove(&id);
                self.mirrors.lock().unwrap_or_else(std::sync::PoisonError::into_inner).remove_id(id);
            }

            if send_frame(&mut remote, op, seq, &body).is_err() {
                break;
            }
        }
        let _ = unix.shutdown(Shutdown::Both);
        drop(remote);
    }
}

fn serve_conn(n: usize, unix: UnixStream, target: &RemoteTarget) {
    match target {
        RemoteTarget::Tcp(remote) => {
            let tcp = match connect_tcp(remote) {
                Ok(s) => s,
                Err(e) => {
                    eprintln!("{} mtlvk bridge: conn{n}: {e}", crate::conn::log_time());
                    return;
                }
            };
            let (Ok(unix_down), Ok(tcp_down), Ok(tcp_close)) = (unix.try_clone(), tcp.try_clone(), tcp.try_clone()) else {
                eprintln!("{} mtlvk bridge: conn{n}: failed to clone sockets", crate::conn::log_time());
                return;
            };
            let state = Arc::new(BridgeConn { mirrors: Mutex::new(BridgeMirrors::default()) });
            let s2 = state.clone();
            let down = std::thread::Builder::new().name(format!("bridge{n}-down")).spawn(move || {
                s2.run_remote_to_unix(BufReader::with_capacity(256 << 10, tcp_down), unix_down);
            });
            state.run_unix_to_remote(unix, tcp);
            let _ = tcp_close.shutdown(Shutdown::Both);
            if let Ok(h) = down {
                let _ = h.join();
            }
        }
        RemoteTarget::Exec(exe) => {
            let mut child = match spawn_stdio_server(exe) {
                Ok(c) => c,
                Err(e) => {
                    eprintln!("{} mtlvk bridge: conn{n}: {e}", crate::conn::log_time());
                    return;
                }
            };
            let (Some(stdin), Some(stdout), Ok(unix_down)) = (child.stdin.take(), child.stdout.take(), unix.try_clone()) else {
                eprintln!("{} mtlvk bridge: conn{n}: failed to setup stdio pipes", crate::conn::log_time());
                let _ = child.kill();
                let _ = child.wait();
                return;
            };
            let state = Arc::new(BridgeConn { mirrors: Mutex::new(BridgeMirrors::default()) });
            let s2 = state.clone();
            let down = std::thread::Builder::new().name(format!("bridge{n}-down")).spawn(move || {
                s2.run_remote_to_unix(BufReader::with_capacity(256 << 10, stdout), unix_down);
            });
            state.run_unix_to_remote(unix, stdin);
            if let Ok(h) = down {
                let _ = h.join();
            }
            let _ = child.wait();
        }
    }
}

/// Runs the Unix-socket -> remote bridge on `sock_path`.
pub fn run(spec: &str, sock_path: &str) -> Result<(), String> {
    // Ignore SIGPIPE so a client disconnect turns into EPIPE rather than killing the bridge.
    // SAFETY: standard POSIX signal disposition.
    unsafe { libc::signal(libc::SIGPIPE, libc::SIG_IGN) };

    let remote = resolve_remote(spec)?;
    let (_list_json, active_json) = query_remote_gpus(&remote)?;

    let sp = Path::new(sock_path);
    if let Some(dir) = sp.parent().filter(|p| !p.as_os_str().is_empty()) {
        let _ = std::fs::create_dir_all(dir);
    }
    let _ = std::fs::remove_file(sp);

    // Write `<sock>.gpu` (with local bridge PID) and `<sock>.state` so the launcher and hub show the remote GPU.
    let gpu_path = sp.with_extension("gpu");
    write_atomic(&gpu_path, &replace_pid_in_json(&active_json, std::process::id()));

    let gpu_name = extract_json_str(&active_json, "name").unwrap_or_else(|| "Remote Vulkan GPU".into());
    let mode_tag = match remote {
        RemoteTarget::Tcp(_) => "TCP bridge",
        RemoteTarget::Exec(_) => "stdio hvsocket bridge",
    };
    let state_json = format!(
        "{{\"gpu\":{},\"udmabuf\":\"off: tcp-bridge\",\"direct\":0,\"udmabuf_buffers\":0,\"mirrored\":0,\"mirror_reason\":\"tcp-bridge\",\"indices\":{{\"sampler_used\":0,\"sampler_max\":3999,\"sampler_objects\":0,\"sampler_states\":0,\"texture_used\":0,\"texture_max\":65535}}}}",
        crate::gpus::json_str(&format!("{gpu_name} ({mode_tag})"))
    );
    write_atomic(Path::new(&format!("{sock_path}.state")), &state_json);

    let listener = UnixListener::bind(sp).map_err(|e| format!("bind {sock_path}: {e}"))?;
    eprintln!("mtlvk: bridge listening on {sock_path} -> {remote} (GPU: {gpu_name})");
    crate::start_idle_exit(sock_path.to_string());

    for (n, stream) in listener.incoming().enumerate() {
        match stream {
            Ok(s) => {
                let remote = remote.clone();
                let guard = crate::ConnGuard::new();
                let _ = std::thread::Builder::new().name(format!("bridge{n}")).spawn(move || {
                    let _g = guard;
                    serve_conn(n, s, &remote);
                });
            }
            Err(e) => eprintln!("mtlvk bridge: accept: {e}"),
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::net::TcpListener;

    #[test]
    fn parse_default_gateway_reads_proc_net_route() {
        let sample = "\
Iface\tDestination\tGateway\tFlags\tRefCnt\tUse\tMetric\tMask\tMTU\tWindow\tIRTT
eth0\t00000000\t010010AC\t0003\t0\t0\t0\t00000000\t0\t0\t0
eth0\t000010AC\t00000000\t0001\t0\t0\t0\t0000FFFF\t0\t0\t0
";
        assert_eq!(parse_default_gateway(sample), Some(Ipv4Addr::new(172, 16, 0, 1)));
        assert_eq!(parse_default_gateway("Iface\tDestination\tGateway\tFlags\n"), None);
    }

    #[test]
    fn json_helpers_replace_pid_and_extract_name() {
        let j = "{\"want\":\"auto\",\"name\":\"AMD Radeon \\\"RX\\\" 6750 XT\",\"pid\":3672}\n";
        assert_eq!(replace_pid_in_json(j, 9999), "{\"want\":\"auto\",\"name\":\"AMD Radeon \\\"RX\\\" 6750 XT\",\"pid\":9999}\n");
        assert_eq!(extract_json_str(j, "name").as_deref(), Some("AMD Radeon \"RX\" 6750 XT"));
    }

    #[test]
    fn resolve_remote_accepts_explicit_forms() {
        assert_eq!(resolve_remote("tcp://127.0.0.1:7391").unwrap(), RemoteTarget::Tcp("127.0.0.1:7391".into()));
        assert_eq!(resolve_remote("127.0.0.1:7390").unwrap(), RemoteTarget::Tcp("127.0.0.1:7390".into()));
        assert_eq!(resolve_remote("127.0.0.1").unwrap(), RemoteTarget::Tcp("127.0.0.1:7390".into()));
        assert_eq!(resolve_remote("exec:/mnt/c/mtlvk.exe").unwrap(), RemoteTarget::Exec("/mnt/c/mtlvk.exe".into()));
        assert_eq!(resolve_remote("stdio:/mnt/c/mtlvk.exe").unwrap(), RemoteTarget::Exec("/mnt/c/mtlvk.exe".into()));
        assert!(resolve_remote("exec:   ").is_err());
        assert!(resolve_remote("   ").is_err());
    }

    #[test]
    fn is_wsl_osrelease_detects_wsl() {
        assert!(is_wsl_osrelease("6.6.87.2-microsoft-standard-WSL2\n"));
        assert!(is_wsl_osrelease("5.15.167.4-microsoft-standard-WSL2"));
        assert!(!is_wsl_osrelease("6.12.10-arch1-1\n"));
        assert!(!is_wsl_osrelease("6.8.0-49-generic\n"));
    }

    #[test]
    fn bridge_stdio_pipe_roundtrip_ev_buf_sync_lz4() {
        let make_pipe = || -> (std::fs::File, std::fs::File) {
            let mut fds = [0i32; 2];
            // SAFETY: creating an anonymous OS pipe for test transport.
            assert_eq!(unsafe { libc::pipe(fds.as_mut_ptr()) }, 0);
            // SAFETY: `pipe` returned two valid owned fds.
            unsafe { (std::fs::File::from_raw_fd(fds[0]), std::fs::File::from_raw_fd(fds[1])) }
        };
        let (mut srv_in, bridge_out) = make_pipe();
        let (bridge_in, mut srv_out) = make_pipe();

        const LEN: usize = SYNC_PAGE * 2;
        // SAFETY: creating and mapping a test memfd.
        let mfd = unsafe { libc::memfd_create(c"bridge-stdio-test".as_ptr(), 0) };
        assert!(mfd >= 0);
        assert_eq!(unsafe { libc::ftruncate(mfd, LEN as i64) }, 0);
        let base = unsafe { libc::mmap(std::ptr::null_mut(), LEN, libc::PROT_READ | libc::PROT_WRITE, libc::MAP_SHARED, mfd, 0) } as *mut u8;
        assert_ne!(base as *mut libc::c_void, libc::MAP_FAILED);
        let mem = unsafe { std::slice::from_raw_parts_mut(base, LEN) };
        mem[0..16].fill(0x33);

        let srv = std::thread::spawn(move || {
            let (op, seq, body) = recv_frame(&mut srv_in).unwrap();
            assert_eq!(op, BUF_NEW);
            assert_eq!(body.len(), 56);
            let mut rep = Wr::default();
            rep.i32(0).u32(0).u64(0x1234);
            send_frame(&mut srv_out, BUF_NEW | REPLY, seq, &rep.0).unwrap();

            let mut seen_write = false;
            loop {
                let (op, _, _body) = recv_frame(&mut srv_in).unwrap();
                if op == BUF_WRITE || op == BUF_WRITE_LZ4 {
                    seen_write = true;
                } else if op == CB_COMMIT {
                    assert!(seen_write);
                    let mut sync_frame = Vec::new();
                    let gpu_out = vec![0x99u8; SYNC_PAGE];
                    encode_sync_frame(&mut sync_frame, EV_BUF_SYNC, EV_BUF_SYNC_LZ4, 7, SYNC_PAGE as u64, &gpu_out);
                    srv_out.write_all(&sync_frame).unwrap();
                    let mut done_ev = Wr::default();
                    done_ev.u64(55).u32(4).u32(0).f64(0.0).f64(0.0);
                    send_frame(&mut srv_out, EV_CB_DONE, 0, &done_ev.0).unwrap();
                    break;
                }
            }
        });

        let (mut client, bridge_unix) = UnixStream::pair().unwrap();
        let bridge_unix_down = bridge_unix.try_clone().unwrap();
        let state = Arc::new(BridgeConn { mirrors: Mutex::new(BridgeMirrors::default()) });
        let s2 = state.clone();
        let down = std::thread::spawn(move || s2.run_remote_to_unix(BufReader::new(bridge_in), bridge_unix_down));
        let up = std::thread::spawn(move || state.run_unix_to_remote(bridge_unix, bridge_out));

        let mut bnew = Wr::default();
        bnew.u64(7).u64(LEN as u64).u64(0).u64(0).u32(1).u32(1);
        send_with_fd(&client, BUF_NEW, 1, &bnew.0, mfd);
        let (op, seq, _) = recv_frame(&mut client).unwrap();
        assert_eq!((op, seq), (BUF_NEW | REPLY, 1));

        let mut cb = Wr::default();
        cb.u64(1).u64(55).u32(0).u32(0);
        send_frame(&mut client, CB_COMMIT, 0, &cb.0).unwrap();
        let (op, _, done) = recv_frame(&mut client).unwrap();
        assert_eq!(op, EV_CB_DONE);
        assert_eq!(Rd::new(&done).u64(), 55);
        assert!(mem[SYNC_PAGE..SYNC_PAGE * 2].iter().all(|&b| b == 0x99));

        drop(client);
        srv.join().unwrap();
        up.join().unwrap();
        down.join().unwrap();
        // SAFETY: cleaning up our test mapping and memfd.
        unsafe {
            libc::munmap(base.cast(), LEN);
            libc::close(mfd);
        }
    }

    #[test]
    fn merge_gpu_list_appends_local_cpu_without_duplicating() {
        let remote = "[{\"index\":0,\"type\":\"discrete\",\"name\":\"RX 6750 XT\",\"auto\":true}]";
        let cpu = vec!["{\"index\":1,\"type\":\"cpu\",\"name\":\"llvmpipe\",\"auto\":false}".to_string()];
        let merged = merge_gpu_list_json(remote, &cpu);
        assert!(merged.contains("RX 6750 XT") && merged.contains("llvmpipe"));
        assert_eq!(merge_gpu_list_json(&merged, &cpu), merged);
        assert_eq!(merge_gpu_list_json("[]", &cpu), "[{\"index\":1,\"type\":\"cpu\",\"name\":\"llvmpipe\",\"auto\":false}]");
    }

    fn send_with_fd(sock: &UnixStream, op: u32, seq: u64, payload: &[u8], fd: i32) {
        let mut hdr = [0u8; 16];
        hdr[0..4].copy_from_slice(&op.to_le_bytes());
        hdr[4..8].copy_from_slice(&(payload.len() as u32).to_le_bytes());
        hdr[8..16].copy_from_slice(&seq.to_le_bytes());
        let mut iov = libc::iovec { iov_base: hdr.as_mut_ptr().cast(), iov_len: hdr.len() };
        let mut cbuf = [0u64; 8];
        // SAFETY: sending a valid SCM_RIGHTS control message over a Unix stream socket.
        unsafe {
            let mut msg: libc::msghdr = std::mem::zeroed();
            msg.msg_iov = &mut iov;
            msg.msg_iovlen = 1;
            msg.msg_control = cbuf.as_mut_ptr().cast();
            msg.msg_controllen = libc::CMSG_SPACE(std::mem::size_of::<i32>() as u32) as usize;
            let cm = libc::CMSG_FIRSTHDR(&msg);
            (*cm).cmsg_level = libc::SOL_SOCKET;
            (*cm).cmsg_type = libc::SCM_RIGHTS;
            (*cm).cmsg_len = libc::CMSG_LEN(std::mem::size_of::<i32>() as u32) as _;
            std::ptr::copy_nonoverlapping(&fd as *const i32 as *const u8, libc::CMSG_DATA(cm), std::mem::size_of::<i32>());
            assert_eq!(libc::sendmsg(sock.as_raw_fd(), &msg, 0), 16);
        }
        let mut s = sock;
        s.write_all(payload).unwrap();
    }

    /// End-to-end protocol test of `bridge`: real Linux `memfd` + `SCM_RIGHTS` over `UnixStream` <->
    /// mock TCP server exercising `LIST_GPUS`, extended 56-byte `BUF_NEW` `(dev, ino)`, `BUF_WRITE`
    /// dirty-page upload, `EV_BUF_SYNC` writeback into the client's mmap, and `EV_CB_DONE` ordering.
    #[test]
    fn bridge_roundtrip_memfd_and_ev_buf_sync() {
        let listener = TcpListener::bind("127.0.0.1:0").unwrap();
        let addr = listener.local_addr().unwrap().to_string();

        // 1. Test LIST_GPUS query against mock TCP server.
        let srv_list = {
            let l = listener.try_clone().unwrap();
            std::thread::spawn(move || {
                let (mut s, _) = l.accept().unwrap();
                let (op, seq, _) = recv_frame(&mut s).unwrap();
                assert_eq!(op, LIST_GPUS);
                let mut w = Wr::default();
                w.text("[{\"name\":\"MockGPU\"}]").text("{\"name\":\"MockGPU\",\"pid\":123}");
                send_frame(&mut s, LIST_GPUS | REPLY, seq, &w.0).unwrap();
            })
        };
        let (lj, aj) = query_remote_gpus(&RemoteTarget::Tcp(addr.clone())).unwrap();
        srv_list.join().unwrap();
        assert_eq!(lj, "[{\"name\":\"MockGPU\"}]");
        assert_eq!(aj, "{\"name\":\"MockGPU\",\"pid\":123}");

        // 2. Test full memfd SCM_RIGHTS -> BUF_WRITE -> CB_COMMIT -> EV_BUF_SYNC -> EV_CB_DONE.
        const LEN: usize = SYNC_PAGE * 3;
        // SAFETY: creating and mapping a test memfd.
        let mfd = unsafe { libc::memfd_create(c"bridge-test".as_ptr(), 0) };
        assert!(mfd >= 0);
        assert_eq!(unsafe { libc::ftruncate(mfd, LEN as i64) }, 0);
        let mut st: libc::stat = unsafe { std::mem::zeroed() };
        assert_eq!(unsafe { libc::fstat(mfd, &mut st) }, 0);
        let expected_key = (st.st_dev as u64, st.st_ino as u64);
        let base = unsafe { libc::mmap(std::ptr::null_mut(), LEN, libc::PROT_READ | libc::PROT_WRITE, libc::MAP_SHARED, mfd, 0) } as *mut u8;
        assert_ne!(base as *mut libc::c_void, libc::MAP_FAILED);
        let mem = unsafe { std::slice::from_raw_parts_mut(base, LEN) };
        mem[0..16].fill(0x11); // initial dirty page 0

        let mock_srv = std::thread::spawn(move || {
            let (mut s, _) = listener.accept().unwrap();
            let mut remote_buf = vec![0u8; LEN];
            // Expect extended 56-byte BUF_NEW (has_fd=0, shared=1, dev, ino)
            let (op, seq, body) = recv_frame(&mut s).unwrap();
            assert_eq!(op, BUF_NEW);
            assert_eq!(body.len(), 56);
            let mut r = Rd::new(&body);
            let (id, length, _opts, _off, has_fd, shared, dev, ino) = (r.u64(), r.u64(), r.u64(), r.u64(), r.u32(), r.u32(), r.u64(), r.u64());
            assert_eq!((id, length, has_fd, shared), (42, LEN as u64, 0, 1));
            assert_eq!((dev, ino), expected_key);
            let mut rep = Wr::default();
            rep.i32(0).u32(0).u64(0xDEAD_BEEF);
            send_frame(&mut s, BUF_NEW | REPLY, seq, &rep.0).unwrap();

            // Receive BUF_WRITE / BUF_WRITE_LZ4 frames until CB_COMMIT arrives.
            loop {
                let (op, _seq, body) = recv_frame(&mut s).unwrap();
                if op == BUF_WRITE {
                    let mut r = Rd::new(&body);
                    let (bid, off, blen) = (r.u64(), r.u64() as usize, r.u64() as usize);
                    assert_eq!(bid, 42);
                    remote_buf[off..off + blen].copy_from_slice(r.bytes(blen));
                } else if op == BUF_WRITE_LZ4 {
                    let mut r = Rd::new(&body);
                    let (bid, off, blen) = (r.u64(), r.u64() as usize, r.u64() as usize);
                    assert_eq!(bid, 42);
                    let dec = lz4_flex::block::decompress_into(r.rest(), &mut remote_buf[off..off + blen]).unwrap();
                    assert_eq!(dec, blen);
                } else if op == CB_COMMIT {
                    // Verify both initial page 0 and post-BUF_NEW page 2 writes arrived before CB_COMMIT!
                    assert!(remote_buf[0..16].iter().all(|&b| b == 0x11));
                    assert!(remote_buf[SYNC_PAGE * 2..SYNC_PAGE * 2 + 8].iter().all(|&b| b == 0x22));
                    // Send LZ4-compressed EV_BUF_SYNC_LZ4 updating page 1 with 0x77, then EV_CB_DONE.
                    let gpu_out = vec![0x77u8; SYNC_PAGE];
                    let mut sync_frame = Vec::new();
                    let (comp, _) = encode_sync_frame(&mut sync_frame, EV_BUF_SYNC, EV_BUF_SYNC_LZ4, 42, SYNC_PAGE as u64, &gpu_out);
                    assert!(comp);
                    s.write_all(&sync_frame).unwrap();
                    let mut done_ev = Wr::default();
                    done_ev.u64(99).u32(4).u32(0).f64(0.0).f64(0.0);
                    send_frame(&mut s, EV_CB_DONE, 0, &done_ev.0).unwrap();
                    break;
                } else {
                    panic!("unexpected op {op}");
                }
            }
            // Secondary BUF_NEW (id 43) over the SAME memfd must reuse the synced shadow and send
            // zero bounce-back BUF_WRITE frames before the next CB_COMMIT.
            let (op, seq, body) = recv_frame(&mut s).unwrap();
            assert_eq!(op, BUF_NEW);
            assert_eq!(Rd::new(&body).u64(), 43);
            let mut rep = Wr::default();
            rep.i32(0).u32(0).u64(0xCAFE_BABE);
            send_frame(&mut s, BUF_NEW | REPLY, seq, &rep.0).unwrap();

            let (op, _, _) = recv_frame(&mut s).unwrap();
            assert_eq!(op, CB_COMMIT, "secondary BUF_NEW over synced memfd must not re-upload BUF_WRITE");
            let mut done_ev = Wr::default();
            done_ev.u64(100).u32(4).u32(0).f64(0.0).f64(0.0);
            send_frame(&mut s, EV_CB_DONE, 0, &done_ev.0).unwrap();

            // Expect OBJ_DEL for 42 and 43 before client closes.
            let (op, _, body) = recv_frame(&mut s).unwrap();
            assert_eq!(op, OBJ_DEL);
            assert_eq!(Rd::new(&body).u64(), 42);
            let (op, _, body) = recv_frame(&mut s).unwrap();
            assert_eq!(op, OBJ_DEL);
            assert_eq!(Rd::new(&body).u64(), 43);
        });

        let (mut client, bridge_unix) = UnixStream::pair().unwrap();
        let addr2 = RemoteTarget::Tcp(addr.clone());
        let bridge_thread = std::thread::spawn(move || serve_conn(0, bridge_unix, &addr2));

        // Client sends BUF_NEW with real SCM_RIGHTS memfd.
        let mut bnew = Wr::default();
        bnew.u64(42).u64(LEN as u64).u64(0).u64(0).u32(1).u32(1);
        send_with_fd(&client, BUF_NEW, 1, &bnew.0, mfd);
        let (op, seq, rep) = recv_frame(&mut client).unwrap();
        assert_eq!((op, seq), (BUF_NEW | REPLY, 1));
        let mut r = Rd::new(&rep);
        assert_eq!((r.i32(), r.u32(), r.u64()), (0, 0, 0xDEAD_BEEF));

        // Client mutates page 2 in its mmap and commits a command buffer referencing buf 42.
        mem[SYNC_PAGE * 2..SYNC_PAGE * 2 + 8].fill(0x22);
        let mut use_cmd = Wr::default();
        use_cmd.u64(42).u32(1 | 2).u32(0);
        let mut cb = Wr::default();
        cb.u64(1).u64(99).u32(1).u32(0).u32(C_CS_USE).u32(use_cmd.0.len() as u32).bytes(&use_cmd.0);
        send_frame(&mut client, CB_COMMIT, 0, &cb.0).unwrap();

        // Client must receive EV_CB_DONE directly (EV_BUF_SYNC is intercepted by the bridge),
        // and page 1 in its mmap must already contain the GPU-rendered 0x77 bytes.
        let (op, _, done) = recv_frame(&mut client).unwrap();
        assert_eq!(op, EV_CB_DONE);
        assert_eq!(Rd::new(&done).u64(), 99);
        assert!(mem[SYNC_PAGE..SYNC_PAGE * 2].iter().all(|&b| b == 0x77));

        // Open a second buffer (43) over the exact same memfd and commit referencing 43:
        // zero BUF_WRITE frames should bounce back to the server.
        let mut bnew2 = Wr::default();
        bnew2.u64(43).u64(LEN as u64).u64(0).u64(0).u32(1).u32(1);
        send_with_fd(&client, BUF_NEW, 2, &bnew2.0, mfd);
        let (op, seq, _) = recv_frame(&mut client).unwrap();
        assert_eq!((op, seq), (BUF_NEW | REPLY, 2));

        let mut use_cmd2 = Wr::default();
        use_cmd2.u64(43).u32(1).u32(0);
        let mut cb2 = Wr::default();
        cb2.u64(1).u64(100).u32(1).u32(0).u32(C_CS_USE).u32(use_cmd2.0.len() as u32).bytes(&use_cmd2.0);
        send_frame(&mut client, CB_COMMIT, 0, &cb2.0).unwrap();
        let (op, _, done2) = recv_frame(&mut client).unwrap();
        assert_eq!(op, EV_CB_DONE);
        assert_eq!(Rd::new(&done2).u64(), 100);

        let mut del = Wr::default();
        del.u64(42);
        send_frame(&mut client, OBJ_DEL, 0, &del.0).unwrap();
        let mut del2 = Wr::default();
        del2.u64(43);
        send_frame(&mut client, OBJ_DEL, 0, &del2.0).unwrap();
        drop(client);

        mock_srv.join().unwrap();
        bridge_thread.join().unwrap();

        // SAFETY: cleaning up our test mapping and memfd.
        unsafe {
            libc::munmap(base.cast(), LEN);
            libc::close(mfd);
        }
    }
}
