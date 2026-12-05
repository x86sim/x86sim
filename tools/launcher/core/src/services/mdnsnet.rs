//! Multicast DNS on the host's network for the mDNSResponder stand-in (services::mdns). Apple's simulator asks the
//! Mac's own daemon, so a phone finds the Bonjour services of the Mac and its LAN: an Expo / React Native Metro
//! (`_expo._tcp`, which the Expo dev client lists), printers, AirPlay. This asks the network the same way (RFC 6762
//! queries from port 5353, shared with avahi and the like) and keeps every record it hears, also the unsolicited
//! announcements, by its TTL; a goodbye (TTL 0) removes one. Opened on the first `.local` question, not before.
use super::dns::{self, Record};
use std::net::{Ipv4Addr, SocketAddrV4, UdpSocket};
use std::os::fd::FromRawFd;
use std::sync::{Arc, Condvar, Mutex, OnceLock};
use std::time::{Duration, Instant};
use tracing::debug;

const GROUP: Ipv4Addr = Ipv4Addr::new(224, 0, 0, 251);
const PORT: u16 = 5353;

/// Called with each record added (true) or said goodbye to (false) for the (owner, type) watched; false: stop watching
pub type Watch = Box<dyn Fn(&Record, bool) -> bool + Send>;
/// Whether the asker is still there
pub type Alive = Arc<dyn Fn() -> bool + Send + Sync>;

pub struct Net {
    sock: UdpSocket,
    /// (record with its owner lowercased, expiry)
    cache: Mutex<Vec<(Record, Instant)>>,
    heard: Condvar,
    watches: Mutex<Vec<(String, u16, Watch, Alive)>>,
}

/// The host network's mDNS (None when port 5353 can't be shared or the group joined: then device-local only)
pub fn net() -> Option<&'static Net> {
    static N: OnceLock<Option<&'static Net>> = OnceLock::new();
    *N.get_or_init(|| match open() {
        Ok(sock) => {
            let n: &'static Net = Box::leak(Box::new(Net { sock, cache: Mutex::new(vec![]), heard: Condvar::new(), watches: Mutex::new(vec![]) }));
            std::thread::spawn(move || n.listen());
            Some(n)
        }
        Err(e) => {
            debug!("multicast DNS unavailable: {e}");
            None
        }
    })
}

/// A UDP socket on *:5353 (SO_REUSEADDR / SO_REUSEPORT, as avahi and mDNSResponder share it), in 224.0.0.251
fn open() -> std::io::Result<UdpSocket> {
    // SAFETY: plain socket calls on a descriptor this function owns
    unsafe {
        let fd = libc::socket(libc::AF_INET, libc::SOCK_DGRAM | libc::SOCK_CLOEXEC, 0);
        if fd < 0 {
            return Err(std::io::Error::last_os_error());
        }
        let sock = UdpSocket::from_raw_fd(fd);
        let one: libc::c_int = 1;
        for opt in [libc::SO_REUSEADDR, libc::SO_REUSEPORT] {
            libc::setsockopt(fd, libc::SOL_SOCKET, opt, &one as *const _ as *const libc::c_void, 4);
        }
        let addr = libc::sockaddr_in { sin_family: libc::AF_INET as u16, sin_port: PORT.to_be(), sin_addr: libc::in_addr { s_addr: 0 }, sin_zero: [0; 8] };
        if libc::bind(fd, &addr as *const _ as *const libc::sockaddr, std::mem::size_of::<libc::sockaddr_in>() as u32) != 0 {
            return Err(std::io::Error::last_os_error());
        }
        sock.join_multicast_v4(&GROUP, &Ipv4Addr::UNSPECIFIED)?;
        sock.set_multicast_ttl_v4(255)?;
        Ok(sock)
    }
}

fn key(name: &str) -> String {
    let n = name.to_ascii_lowercase();
    if n.ends_with('.') {
        n
    } else {
        n + "."
    }
}

impl Net {
    fn listen(&self) {
        let mut buf = vec![0u8; 9000];
        loop {
            let Ok((n, _)) = self.sock.recv_from(&mut buf) else { continue };
            let Some(recs) = dns::mdns_records(&buf[..n]) else { continue };
            for mut r in recs {
                r.owner = key(&r.owner);
                self.heard_record(r);
            }
        }
    }

    fn heard_record(&self, r: Record) {
        let now = Instant::now();
        let added = {
            let mut c = self.cache.lock().unwrap();
            c.retain(|(_, until)| *until > now);
            let at = c.iter().position(|(x, _)| x.owner == r.owner && x.rtype == r.rtype && x.rdata == r.rdata);
            match (at, r.ttl) {
                (Some(i), 0) => {
                    c.remove(i);
                    Some(false)
                }
                (None, 0) => None,
                (Some(i), ttl) => {
                    c[i] = (r.clone(), now + Duration::from_secs(ttl.into()));
                    None
                }
                (None, ttl) => {
                    c.push((r.clone(), now + Duration::from_secs(ttl.into())));
                    Some(true)
                }
            }
        };
        self.heard.notify_all();
        if let Some(add) = added {
            debug!("mdns {} {} {} ttl {}", if add { "add" } else { "goodbye" }, r.owner, r.rtype, r.ttl);
            self.watches.lock().unwrap().retain(|(o, t, w, alive)| alive() && (*o != r.owner || *t != r.rtype || w(&r, add)));
        }
    }

    /// Records cached for (name, type)
    pub fn cached(&self, name: &str, rtype: u16) -> Vec<Record> {
        let (k, now) = (key(name), Instant::now());
        let c = self.cache.lock().unwrap();
        c.iter().filter(|(r, until)| r.owner == k && r.rtype == rtype && *until > now).map(|(r, until)| Record { ttl: (*until - now).as_secs() as u32, ..r.clone() }).collect()
    }

    /// Asks the network for (name, type)s
    pub fn ask(&self, questions: &[(&str, u16)]) {
        if let Some(q) = dns::mdns_query(questions) {
            let _ = self.sock.send_to(&q, SocketAddrV4::new(GROUP, PORT));
        }
    }

    /// The records of (name, type): the cache's, else asked for and waited on until one comes or `wait` passes
    pub fn lookup(&self, name: &str, rtype: u16, wait: Duration) -> Vec<Record> {
        let end = Instant::now() + wait;
        let mut next_ask = Instant::now();
        let mut asked = Duration::from_millis(250);
        loop {
            let got = self.cached(name, rtype);
            let now = Instant::now();
            if !got.is_empty() || now >= end {
                return got;
            }
            if now >= next_ask {
                self.ask(&[(name, rtype)]);
                next_ask = now + asked;
                asked *= 2;
            }
            let g = self.cache.lock().unwrap();
            let _ = self.heard.wait_timeout(g, next_ask.min(end) - now);
        }
    }

    /// Calls `w` with the records of (name, type) cached now, then with each one heard or said goodbye to after,
    /// asking the network at once and again after 1, 3, 9, ... s (at most every hour), as mDNSResponder's continuous
    /// queries do, until `w` (or `alive`) answers false
    pub fn watch(&'static self, name: &str, rtype: u16, w: Watch, alive: Alive) {
        for r in self.cached(name, rtype) {
            if !w(&r, true) {
                return;
            }
        }
        self.watches.lock().unwrap().push((key(name), rtype, w, alive.clone()));
        let name = key(name);
        std::thread::spawn(move || {
            let mut pause = Duration::from_secs(1);
            while alive() {
                self.ask(&[(&name, rtype)]);
                let until = Instant::now() + pause;
                while alive() && Instant::now() < until {
                    std::thread::sleep(Duration::from_millis(250));
                }
                pause = (pause * 3).min(Duration::from_secs(3600));
            }
            self.watches.lock().unwrap().retain(|(.., alive)| alive());
        });
    }
}
