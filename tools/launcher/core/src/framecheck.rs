//! Coarse checks of a device's newest frame, for boot waits and smoke tests (`x86sim wait home`, `x86sim ctl
//! framecheck`, the launcher's sim status), on a 118x256 grid of samples:
//! - home: not the boot logo (~98% dark) and either colourful wallpaper (mean saturation > 25) or enough bright pixels
//!   (icons / dock, > 5%) for a black wallpaper; tvOS: the dim grey shelf, under 90% dark. An iPhone's or iPad's with
//!   too few icons on black for that: [`DarkHome`], in the waits for home and the boot watch;
//! - app: a light-mode app page (> 60% bright) and, with a reference `stats`, different from it (mean abs diff > 20).
//!
//! `wait home` also waits for the device's input, and `wait home|app` for its app list to answer once (crate::health,
//! #442, #443).
use crate::boot::proc::{self, Proc};
use crate::instance::Instance;
use crate::ring::{self, Frame};
use serde::Serialize;
use serde_json::{json, Value};
use std::path::{Path, PathBuf};
use std::time::{Duration, Instant};

const GW: usize = 118;
const GH: usize = 256;

/// The frame `stats` reads: the given ring's newest, else (no ring given) the default ring's or a fresh
/// framebuffer.bgra dump of the device
pub fn frame(ring_path: Option<&Path>, device: &Path) -> Option<Frame> {
    match ring_path {
        Some(r) => ring::Ring::new(r).latest(),
        None => ring::latest_frame(&ring::default_path(), &device.join("data/framebuffer.bgra")),
    }
}

/// The dark / bright fractions (luma < 30 / > 200), mean saturation (max - min) and every 7th sample's luma
#[derive(Debug, Clone, PartialEq, Serialize)]
pub struct Stats {
    pub seq: u64,
    pub dark: f64,
    pub bright: f64,
    pub sat: f64,
    pub grid: Vec<i64>,
}

/// The sampled grid's statistics; None for a frame too small for its stride / rows
pub fn stats(f: &Frame) -> Option<Stats> {
    let (w, h, stride) = (f.w as usize, f.h as usize, f.stride as usize);
    let (mut dark, mut bright, mut sat, mut grid) = (0usize, 0usize, 0u64, Vec::new());
    for j in 0..GH {
        let row = ((2 * j + 1) * h / (2 * GH)) * stride;
        for i in 0..GW {
            let o = row + ((2 * i + 1) * w / (2 * GW)) * 4;
            let p = f.bgra.get(o..o + 3)?;
            let (b, g, r) = (p[0] as u32, p[1] as u32, p[2] as u32);
            let sum = r + g + b;
            // (r + g + b) / 3 < 30 and > 200, in integers: sum < 90, sum > 600
            dark += (sum < 90) as usize;
            bright += (sum > 600) as usize;
            sat += (r.max(g).max(b) - r.min(g).min(b)) as u64;
            if (j * GW + i).is_multiple_of(7) {
                // round((r+g+b)/3): a third is never a tie
                grid.push(((sum as f64) / 3.0).round() as i64);
            }
        }
    }
    let n = (GW * GH) as f64;
    Some(Stats { seq: f.seq, dark: dark as f64 / n, bright: bright as f64 / n, sat: sat as f64 / n, grid })
}

/// Is the device an Apple TV, a simulator's or a retail one?
pub fn is_tvos(device: &Path) -> bool {
    crate::instance::load(device).platform == "tvos"
}

/// A check's verdict and the line it prints: the stats without the grid, floats rounded to 3 places (`diff` added
/// for an app check against a reference)
pub fn check(st: Option<Stats>, kind: &str, reference: Option<&Value>, tvos: bool) -> (bool, String) {
    let Some(st) = st else { return (false, "no frame".into()) };
    let mut diff = None;
    let ok = if kind == "home" {
        if tvos {
            st.dark < 0.9
        } else {
            st.dark < 0.95 && (st.sat > 25.0 || st.bright > 0.05)
        }
    } else {
        let mut ok = st.bright > 0.6;
        if ok {
            if let Some(r) = reference {
                let g2: Vec<f64> = r["grid"].as_array().into_iter().flatten().map(|v| v.as_f64().unwrap_or(0.0)).collect();
                // (zip: as far as the shorter grid goes)
                let sum: f64 = st.grid.iter().zip(&g2).map(|(a, b)| (*a as f64 - b).abs()).sum();
                let d = sum / st.grid.len().max(1) as f64;
                diff = Some(d);
                ok = d > 20.0;
            }
        }
        ok
    };
    let r3 = |v: f64| (v * 1000.0).round() / 1000.0;
    let mut d = json!({"seq": st.seq, "dark": r3(st.dark), "bright": r3(st.bright), "sat": r3(st.sat)});
    if let Some(x) = diff {
        d["diff"] = json!(r3(x));
    }
    (ok, d.to_string())
}

/// A home screen the pixels can't tell: a few icons on black (an iPhone Duo's two: 97% dark, 0.8% bright, saturation
/// 0.9), a watch face (86% dark), or a Vision Pro's Home View. The shell is asked for it (health::at_home), but only once something in colour has
/// been on screen for SETTLE:
/// - SpringBoard names its icons while the boot logo is still up (seen for a second); the logo is grey, saturation 0;
/// - every boot shows its icons on black for about a second before the wallpaper: such a phone passes on its pixels
///   meanwhile, and the boot watch turns accessibility on in none of them.
#[derive(Debug, Default)]
pub struct DarkHome {
    /// the boot (its launchd's pid), and since when it shows something in colour
    since: Option<(u32, Instant)>,
}

impl DarkHome {
    const SETTLE: Duration = Duration::from_secs(2);
    /// the least mean saturation of a frame with something in colour
    const COLOUR: f64 = 0.1;

    /// One poll, after the pixels said no: at home? The boot is then marked so (instance::mark_home).
    pub fn poll(&mut self, inst: &Instance) -> bool {
        if !matches!(inst.platform.as_str(), "ios" | "watchos" | "xros") {
            return false;
        }
        let Some(launchd) = crate::devlife::launchd_pid(&inst.dir) else { return false };
        let Some(boot) = Proc(launchd).stat().map(|s| proc::boot_time() + s.start as f64 / proc::hz()) else { return false };
        let frame = ring::Ring::new(&crate::ax::screen_ring(inst)).latest().filter(|f| f.t_ns as f64 / 1e9 >= boot - 2.0).as_ref().and_then(stats);
        // been home in this boot, and its screen is off now: asleep (a retail Watch is, 15 s after its face came up)
        if frame.as_ref().is_some_and(screen_off) && crate::instance::home_marked(inst, launchd) {
            return true;
        }
        if !frame.is_some_and(|s| in_colour(&s)) {
            self.since = None;
            return false;
        }
        let since = self.since.filter(|s| s.0 == launchd).map_or_else(Instant::now, |s| s.1);
        self.since = Some((launchd, since));
        let ok = since.elapsed() >= Self::SETTLE && crate::health::at_home(inst);
        if ok {
            crate::instance::mark_home(inst, launchd);
        }
        ok
    }
}

fn in_colour(s: &Stats) -> bool {
    s.sat > DarkHome::COLOUR
}

/// Nothing at all on screen: a device that sleeps (the boot logo is white on black)
fn screen_off(s: &Stats) -> bool {
    s.dark == 1.0 && s.sat == 0.0
}

/// What the checks read: an explicit ring, else the default ring / the device's dump; the device (tvOS, its input)
#[derive(Debug, Clone)]
pub struct Source {
    pub ring: Option<PathBuf>,
    pub device: PathBuf,
}

impl Source {
    /// A ring's checks on the device that draws into it (its platform picks the home check); no ring, or a ring of no
    /// device: the configured device. With the configured device for every ring, an Apple TV's home screen was
    /// judged as an iPhone's and never passed.
    pub fn new(ring: Option<PathBuf>) -> Source {
        let device = ring.as_deref().and_then(device_of_ring).unwrap_or_else(crate::devlife::configured_device);
        Source { ring, device }
    }

    pub fn stats(&self) -> Option<Stats> {
        frame(self.ring.as_deref(), &self.device).as_ref().and_then(stats)
    }

    pub fn check(&self, kind: &str, reference: Option<&Value>) -> (bool, String) {
        check(self.stats(), kind, reference, is_tvos(&self.device))
    }

    /// `wait home|app <secs>`: polls every 2 s until the check passes (for `home`, or DarkHome's), then the device's
    /// input for `home`, one answer of its app list, and for `home` SpringBoard's accessibility naming its icons
    /// (health::icons_answer: a tap on an icon by name works at once) (for the rest of the time, at least 30 s: they
    /// come up around home). The verdict and the line to print.
    pub fn wait(&self, kind: &str, secs: f64, reference: Option<&Value>) -> (bool, String) {
        if self.ring.is_none() && !self.device.join("sim.env").is_file() {
            return (false, format!("no device {} (x86sim device list)", self.device.display()));
        }
        let end = Instant::now() + Duration::from_secs_f64(secs.max(0.0));
        // (a ring of no device is checked on its pixels alone)
        let mut dark = (kind == "home" && self.ring.as_deref().is_none_or(|r| device_of_ring(r).is_some())).then(DarkHome::default);
        loop {
            let (ok, info) = self.check(kind, reference);
            let inst = crate::instance::load(&self.device);
            let ok = ok || dark.as_mut().is_some_and(|d| d.poll(&inst));
            if ok {
                let left = || end.saturating_duration_since(Instant::now()).max(Duration::from_secs(30));
                if kind == "home" {
                    let inp = crate::health::wait_input(&inst, left());
                    if !inp.ready() && !matches!(inp, crate::health::InputState::None(_)) {
                        return (false, format!("{info}; input {}", inp.describe()));
                    }
                }
                if !crate::health::apps_answer(&inst, left()) {
                    return (false, format!("{info}; its app list did not answer"));
                }
                if kind == "home" && !crate::health::icons_answer(&inst, left()) {
                    return (false, format!("{info}; SpringBoard's accessibility did not name its icons"));
                }
            }
            if ok || Instant::now() > end {
                return (ok, info);
            }
            // a boot the watchdog left stalled comes no further (#440)
            if let Some(why) = crate::bootwatch::stalled(&inst.state_dir).filter(|_| crate::devlife::running(&self.device)) {
                return (false, format!("its boot {why}"));
            }
            std::thread::sleep(Duration::from_secs(2));
        }
    }
}

/// The device whose frame ring `ring` is (its sim.env's, or the one a start from here gives it), links resolved
pub fn device_of_ring(ring: &Path) -> Option<PathBuf> {
    let real = |p: &Path| std::fs::canonicalize(p).unwrap_or_else(|_| p.to_path_buf());
    let want = real(ring);
    crate::instance::list().into_iter().find(|i| real(&i.ring) == want || real(&crate::instance::ring_for(&i.dir)) == want).map(|i| i.dir)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn solid(w: u32, h: u32, f: impl Fn(u32, u32) -> [u8; 3]) -> Frame {
        let stride = w * 4 + 8;
        let mut bgra = vec![0u8; (stride * h) as usize];
        for y in 0..h {
            for x in 0..w {
                let [r, g, b] = f(x, y);
                let o = (y * stride + x * 4) as usize;
                bgra[o..o + 4].copy_from_slice(&[b, g, r, 255]);
            }
        }
        Frame { w, h, stride, seq: 9, t_ns: 0, bgra }
    }

    #[test]
    fn checks() {
        let black = stats(&solid(300, 600, |_, _| [0, 0, 0])).unwrap();
        assert_eq!((black.dark, black.bright, black.sat), (1.0, 0.0, 0.0));
        assert_eq!(check(Some(black.clone()), "home", None, false), (false, r#"{"bright":0.0,"dark":1.0,"sat":0.0,"seq":9}"#.into()));
        // a white top tenth on black: home on iOS (bright > 5%) and on tvOS (< 90% dark)
        let mixed = stats(&solid(300, 600, |_, y| if y < 60 { [250, 250, 250] } else { [5, 5, 5] })).unwrap();
        assert!(check(Some(mixed.clone()), "home", None, false).0);
        assert!(check(Some(mixed), "home", None, true).0);
        let white = stats(&solid(300, 600, |_, _| [240, 240, 240])).unwrap();
        assert!(check(Some(white.clone()), "app", None, false).0);
        let r = serde_json::to_value(&black).unwrap();
        let (ok, line) = check(Some(white.clone()), "app", Some(&r), false);
        assert!(ok);
        assert_eq!(line, r#"{"bright":1.0,"dark":0.0,"diff":240.0,"sat":0.0,"seq":9}"#);
        // the same page: no change
        let same = serde_json::to_value(&white).unwrap();
        assert!(!check(Some(white), "app", Some(&same), false).0);
        assert_eq!(check(None, "home", None, false), (false, "no frame".into()));
    }

    #[test]
    fn a_dark_home_is_no_boot_logo() {
        // white on black, 2%: the boot logo; two coloured icons on black, 2%: a home screen, but not to the pixels
        let part = |c: [u8; 3]| solid(300, 600, move |x, y| if x < 60 && y < 60 { c } else { [0, 0, 0] });
        let (logo, icons) = (stats(&part([255, 255, 255])).unwrap(), stats(&part([40, 120, 250])).unwrap());
        assert!(!screen_off(&logo) && !screen_off(&icons));
        assert!(screen_off(&stats(&part([0, 0, 0])).unwrap()));
        assert!(!in_colour(&logo));
        assert!(in_colour(&icons));
        assert!(!check(Some(icons), "home", None, false).0);
    }
}
