//! `x86sim window [DEVICE]`: the device's screen in a window of its own on this machine, as Genymotion or Apple's
//! Simulator show one. The hub (`x86sim open`) streams the screen as H.264 to a browser page so it can be viewed from
//! anywhere; here nothing is encoded: the window reads simfb's shared-memory frame ring (ring.rs, every frame at the
//! panel's full size, woken by its futex) and draws it scaled to the window's physical pixels. Input goes to the
//! device's input socket as the hub's does (share/server.rs Input): the mouse is a finger, Alt+drag two fingers
//! mirrored about the centre (Simulator's Option), the wheel scrolls, the keyboard is a hardware keyboard.
//! Ctrl+Shift+H Home, Ctrl+Shift+L Lock, Ctrl+Shift+S a screenshot into the current directory.
use crate::hid::{self, Hid, WheelUnit};
use crate::instance::Instance;
use crate::ring::Ring;
use crate::share::video;
use anyhow::{Context, Result};
use std::num::NonZeroU32;
use std::rc::Rc;
use std::time::{Duration, Instant};
use winit::application::ApplicationHandler;
use winit::dpi::{LogicalSize, PhysicalPosition};
use winit::event::{ElementState, MouseButton, MouseScrollDelta, WindowEvent};
use winit::event_loop::{ActiveEventLoop, ControlFlow, EventLoop, EventLoopProxy};
use winit::keyboard::{KeyCode, ModifiersState, PhysicalKey};
use winit::window::{Window, WindowId};

/// The window's background around the picture
const BG: u32 = 0x1c1c1e;

/// A new frame is in the ring (the waiter thread's message to the event loop)
#[derive(Debug, Clone, Copy)]
struct NewFrame;

/// Where the picture is in the window, physical pixels
#[derive(Clone, Copy, Default)]
struct Placed {
    x: u32,
    y: u32,
    w: u32,
    h: u32,
}

struct Viewer {
    inst: Instance,
    hid: Hid,
    ring: Ring,
    orient: u32,
    tgt: video::Target,
    aimed: Instant,
    window: Option<Rc<Window>>,
    surface: Option<softbuffer::Surface<Rc<Window>, Rc<Window>>>,
    placed: Placed,
    mods: ModifiersState,
    cursor: PhysicalPosition<f64>,
    /// a finger (or Alt's two) is down
    touching: Option<bool>,
    down_keys: Vec<u32>,
    shown_seq: u64,
    /// frames drawn and when the count started (the title's fps)
    fps: (u32, Instant),
    title: String,
}

/// How a device is shown by default (`x86sim open DEVICE`, the hub's "Open in a window"): X86SIM_VIEWER (the
/// environment or x86sim.env) `web` the hub's page (the default), `native` this window, `auto` this window when this
/// machine has a display and the command is not run over SSH, else the hub
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Choice {
    Web,
    Native,
}

pub fn choice() -> Choice {
    choice_of(crate::config::get("X86SIM_VIEWER").as_deref(), display_available(), std::env::var_os("SSH_CONNECTION").is_some())
}

fn choice_of(setting: Option<&str>, display: bool, ssh: bool) -> Choice {
    match setting.map(|s| s.trim().to_ascii_lowercase()).as_deref() {
        Some("native" | "window") => Choice::Native,
        Some("auto") if display && !ssh => Choice::Native,
        _ => Choice::Web,
    }
}

/// This process can open a window here (a Wayland or X11 display)
pub fn display_available() -> bool {
    ["WAYLAND_DISPLAY", "DISPLAY"].iter().any(|k| std::env::var_os(k).is_some_and(|v| !v.is_empty()))
}

/// Opens the window for `inst` in a process of its own (`x86sim --phone DIR window`, detached: the hub's request
/// returns at once and the window outlives it)
pub fn spawn(inst: &Instance) -> Result<()> {
    use std::os::unix::process::CommandExt;
    anyhow::ensure!(display_available(), "no display here to open a window on (WAYLAND_DISPLAY / DISPLAY)");
    let exe = std::env::current_exe().context("x86sim window: this program's path")?;
    let mut c = std::process::Command::new(exe);
    c.arg("--phone").arg(&inst.dir).arg("window").stdin(std::process::Stdio::null()).stdout(std::process::Stdio::null()).stderr(std::process::Stdio::null());
    // SAFETY: setsid only, between fork and exec
    unsafe {
        c.pre_exec(|| {
            libc::setsid();
            Ok(())
        });
    }
    c.spawn().context("x86sim window")?;
    Ok(())
}

/// Opens the window for `inst` and runs until it is closed.
pub fn run(inst: Instance) -> Result<()> {
    anyhow::ensure!(inst.ring.exists() || inst.inner.as_ref().is_some_and(|d| d.ring.exists()), "{}: not running (no frame ring at {}); start it first", inst.name, inst.ring.display());
    let event_loop = EventLoop::<NewFrame>::with_user_event().build().context("x86sim window: no display to open a window on (WAYLAND_DISPLAY / DISPLAY); use `x86sim open` for the hub")?;
    event_loop.set_control_flow(ControlFlow::Wait);
    spawn_waiter(inst.clone(), event_loop.create_proxy());
    let mut orient = 0;
    let tgt = video::target(&inst, &mut orient);
    let mut v = Viewer {
        hid: Hid::new(&inst.sock),
        ring: Ring::new(&tgt.ring),
        title: format!("{} — {} ({})", inst.name, inst.model, inst.ios),
        inst,
        orient,
        tgt,
        aimed: Instant::now(),
        window: None,
        surface: None,
        placed: Placed::default(),
        mods: ModifiersState::empty(),
        cursor: PhysicalPosition::new(0.0, 0.0),
        touching: None,
        down_keys: vec![],
        shown_seq: 0,
        fps: (0, Instant::now()),
    };
    v.hid.display = v.tgt.display;
    v.hid.main_rot = v.tgt.main_rot;
    event_loop.run_app(&mut v).context("x86sim window")?;
    Ok(())
}

/// Wakes the event loop on every new frame (the ring's futex), and every 500 ms without one (a turned or switched
/// screen is noticed then)
fn spawn_waiter(inst: Instance, proxy: EventLoopProxy<NewFrame>) {
    std::thread::spawn(move || {
        let mut orient = 0;
        let mut path = video::target(&inst, &mut orient).ring;
        let mut ring = Ring::new(&path);
        let mut seq = 0;
        let mut checked = Instant::now();
        loop {
            seq = ring.wait(seq, Duration::from_millis(500));
            if proxy.send_event(NewFrame).is_err() {
                return;
            }
            if checked.elapsed() > Duration::from_millis(500) {
                checked = Instant::now();
                let p = video::target(&inst, &mut orient).ring;
                if p != path {
                    path = p;
                    ring = Ring::new(&path);
                    seq = 0;
                }
            }
        }
    });
}

impl Viewer {
    /// The screen shown, its turn and size (the device's orientation, a Duo's open screen): at most every 300 ms
    fn aim(&mut self, force: bool) {
        if !force && self.aimed.elapsed() < Duration::from_millis(300) {
            return;
        }
        self.aimed = Instant::now();
        let t = video::target(&self.inst, &mut self.orient);
        if t.ring != self.tgt.ring {
            self.ring = Ring::new(&t.ring);
            self.shown_seq = 0;
        }
        let resized = t.size != self.tgt.size;
        self.hid.display = t.display;
        self.hid.main_rot = t.main_rot;
        self.tgt = t;
        if resized {
            if let Some(w) = &self.window {
                // keep the window's height, turn its shape
                let s = w.inner_size();
                let h = s.height.max(s.width);
                let (uw, uh) = self.tgt.size;
                let _ = w.request_inner_size(winit::dpi::PhysicalSize::new((h as u64 * uw as u64 / uh.max(1) as u64) as u32, h));
                w.request_redraw();
            }
        }
    }

    fn draw(&mut self) {
        let (Some(window), Some(surface)) = (self.window.clone(), self.surface.as_mut()) else { return };
        let size = window.inner_size();
        let (Some(ww), Some(wh)) = (NonZeroU32::new(size.width), NonZeroU32::new(size.height)) else { return };
        if surface.resize(ww, wh).is_err() {
            return;
        }
        let Ok(mut buf) = surface.buffer_mut() else { return };
        let (ww, wh) = (size.width, size.height);
        let rot = self.tgt.rot;
        let corner = self.inst.corner;
        let mut placed = self.placed;
        let drawn = self.ring.latest_with(|f, px| {
            let (uw, uh) = if rot % 180 == 90 { (f.h, f.w) } else { (f.w, f.h) };
            // the largest picture with the screen's shape that fits
            let (pw, ph) = if ww as u64 * uh as u64 <= wh as u64 * uw as u64 { (ww, (ww as u64 * uh as u64 / uw.max(1) as u64) as u32) } else { ((wh as u64 * uw as u64 / uh.max(1) as u64) as u32, wh) };
            placed = Placed { x: (ww - pw) / 2, y: (wh - ph) / 2, w: pw.max(1), h: ph.max(1) };
            blit(&mut buf, ww, wh, placed, f, px, rot, corner);
            f.seq
        });
        match drawn {
            Some(seq) => {
                self.placed = placed;
                self.shown_seq = seq;
                self.fps.0 += 1;
                let _ = buf.present();
            }
            // a torn read (the slot was rewritten meanwhile): the next frame's wake draws again
            None => {
                if self.shown_seq == 0 {
                    buf.fill(BG);
                    let _ = buf.present();
                }
            }
        }
        let el = self.fps.1.elapsed();
        if el >= Duration::from_secs(1) {
            window.set_title(&format!("{} · {:.0} fps", self.title, self.fps.0 as f64 / el.as_secs_f64()));
            self.fps = (0, Instant::now());
        }
    }

    /// The cursor as a place on the screen (0..1, upright), None outside the picture
    fn at(&self) -> Option<(f32, f32)> {
        let p = self.placed;
        let x = (self.cursor.x as f32 - p.x as f32) / p.w as f32;
        let y = (self.cursor.y as f32 - p.y as f32) / p.h as f32;
        ((0.0..=1.0).contains(&x) && (0.0..=1.0).contains(&y)).then_some((x, y))
    }

    fn touch(&mut self, phase: &str) {
        let (x, y) = match self.at() {
            Some(v) => v,
            None if phase == "down" => return,
            // dragged out of the picture: the finger stays on its edge
            None => {
                let p = self.placed;
                (((self.cursor.x as f32 - p.x as f32) / p.w as f32).clamp(0.0, 1.0), ((self.cursor.y as f32 - p.y as f32) / p.h as f32).clamp(0.0, 1.0))
            }
        };
        let two = match phase {
            "down" => {
                self.aim(true);
                let two = self.mods.alt_key();
                self.touching = Some(two);
                two
            }
            _ => match self.touching {
                Some(t) => t,
                None => return,
            },
        };
        if two {
            self.hid.touch2(phase, x, y, 1.0 - x, 1.0 - y);
        } else {
            let edge = if phase == "down" { hid::edge_at(x, y, self.tgt.size.0, self.tgt.size.1) } else { None };
            self.hid.touch(phase, x, y, edge);
        }
        if phase == "up" {
            self.touching = None;
        }
    }

    fn key(&mut self, code: KeyCode, down: bool) {
        let ctrl_shift = self.mods.control_key() && self.mods.shift_key();
        if ctrl_shift && down {
            match code {
                KeyCode::KeyH => return self.hid.hold("home", 100),
                KeyCode::KeyL => return self.hid.hold("lock", 100),
                KeyCode::KeyS => return self.screenshot(),
                _ => {}
            }
        }
        if ctrl_shift && matches!(code, KeyCode::KeyH | KeyCode::KeyL | KeyCode::KeyS) {
            return;
        }
        let Some(u) = usage(code) else { return };
        self.down_keys.retain(|k| *k != u);
        if down {
            self.down_keys.push(u);
        }
        self.hid.key(down, u);
    }

    /// Lets go of what is held (the window lost the keyboard or closes)
    fn release(&mut self) {
        for k in std::mem::take(&mut self.down_keys) {
            self.hid.key(false, k);
        }
        if self.touching.is_some() {
            self.touch("up");
        }
    }

    fn screenshot(&mut self) {
        let Some(f) = self.ring.latest() else { return };
        let name = format!("x86sim-{}-{}.png", self.inst.name, std::time::SystemTime::now().duration_since(std::time::UNIX_EPOCH).map_or(0, |d| d.as_secs()));
        match f.png(self.tgt.rot).map(|png| std::fs::write(&name, png)) {
            Ok(Ok(())) => eprintln!("x86sim window: saved {name}"),
            _ => eprintln!("x86sim window: the screenshot could not be saved"),
        }
    }
}

impl ApplicationHandler<NewFrame> for Viewer {
    fn resumed(&mut self, el: &ActiveEventLoop) {
        if self.window.is_some() {
            return;
        }
        // the device at a size that fits the screen: 85% of the monitor's height, else the panel at a third
        let (uw, uh) = self.tgt.size;
        let monitor_h = el.primary_monitor().or_else(|| el.available_monitors().next()).map(|m| m.size().height as f64 / m.scale_factor()).unwrap_or(1000.0);
        let h = (monitor_h * 0.85).min(uh as f64);
        let w = h * uw as f64 / uh.max(1) as f64;
        let attrs = Window::default_attributes().with_title(&self.title).with_inner_size(LogicalSize::new(w, h)).with_min_inner_size(LogicalSize::new(120.0, 120.0));
        let window = match el.create_window(attrs) {
            Ok(w) => Rc::new(w),
            Err(e) => {
                eprintln!("x86sim window: {e}");
                return el.exit();
            }
        };
        let surface = softbuffer::Context::new(window.clone()).and_then(|c| softbuffer::Surface::new(&c, window.clone()));
        match surface {
            Ok(s) => self.surface = Some(s),
            Err(e) => {
                eprintln!("x86sim window: {e}");
                return el.exit();
            }
        }
        self.window = Some(window.clone());
        window.request_redraw();
    }

    fn user_event(&mut self, _: &ActiveEventLoop, _: NewFrame) {
        self.aim(false);
        if self.ring.seq() != self.shown_seq {
            if let Some(w) = &self.window {
                w.request_redraw();
            }
        }
    }

    fn window_event(&mut self, el: &ActiveEventLoop, _: WindowId, ev: WindowEvent) {
        match ev {
            WindowEvent::CloseRequested => {
                self.release();
                el.exit();
            }
            WindowEvent::RedrawRequested => self.draw(),
            WindowEvent::Resized(_) | WindowEvent::ScaleFactorChanged { .. } => {
                if let Some(w) = &self.window {
                    w.request_redraw();
                }
            }
            WindowEvent::Focused(false) => self.release(),
            WindowEvent::ModifiersChanged(m) => self.mods = m.state(),
            WindowEvent::CursorMoved { position, .. } => {
                self.cursor = position;
                if self.touching.is_some() {
                    self.touch("move");
                }
            }
            WindowEvent::MouseInput { state, button: MouseButton::Left, .. } => self.touch(if state == ElementState::Pressed { "down" } else { "up" }),
            WindowEvent::MouseWheel { delta, phase, .. } => {
                let Some((x, y)) = self.at() else { return };
                self.aim(true);
                // the wheel scrolls the content as a browser's does: down = the page moves up
                match delta {
                    MouseScrollDelta::LineDelta(dx, dy) => self.hid.wheel(WheelUnit::Notch, -dx, -dy, x, y),
                    MouseScrollDelta::PixelDelta(p) => {
                        let (pw, ph) = (self.placed.w as f32, self.placed.h as f32);
                        self.hid.wheel(WheelUnit::Px(pw, ph), -p.x as f32, -p.y as f32, x, y)
                    }
                }
                if phase == winit::event::TouchPhase::Ended {
                    self.hid.wheel_end();
                }
            }
            WindowEvent::KeyboardInput { event, is_synthetic: false, .. } => {
                if let PhysicalKey::Code(c) = event.physical_key {
                    if !event.repeat || event.state == ElementState::Released {
                        self.key(c, event.state == ElementState::Pressed);
                    }
                }
            }
            _ => {}
        }
    }
}

/// Draws the frame `px` (BGRA rows of `f.stride`), turned by `rot`, into `buf` (`ww` x `wh`, 0RGB) at `p`, the rest
/// BG; outside the screen's rounded corners (`corner`: the radius over the width) BG too. Bilinear where the picture
/// is smaller than the frame, nearest where it is as large or larger. Rows in parallel.
#[allow(clippy::too_many_arguments)]
fn blit(buf: &mut [u32], ww: u32, wh: u32, p: Placed, f: &crate::ring::Frame, px: &[u8], rot: u32, corner: f32) {
    let (fw, fh, s) = (f.w as usize, f.h as usize, f.stride as usize);
    let (uw, uh) = if rot % 180 == 90 { (fh, fw) } else { (fw, fh) };
    let sx = uw as f32 / p.w as f32;
    let sy = uh as f32 / p.h as f32;
    let smooth = sx > 1.0 || sy > 1.0;
    let radius = corner * p.w as f32;
    // an upright (u, v) in the picture -> the frame's pixel (x, y), as Frame::rgb turns
    let src = move |u: usize, v: usize| -> (usize, usize) {
        match rot % 360 {
            270 => (v, fh - 1 - u),
            90 => (fw - 1 - v, u),
            180 => (fw - 1 - u, fh - 1 - v),
            _ => (u, v),
        }
    };
    let get = move |u: usize, v: usize| -> [u32; 3] {
        let (x, y) = src(u.min(uw - 1), v.min(uh - 1));
        let o = y * s + x * 4;
        [px[o + 2] as u32, px[o + 1] as u32, px[o] as u32]
    };
    let threads = std::thread::available_parallelism().map_or(4, |n| n.get()).min(8);
    let rows_per = (wh as usize).div_ceil(threads);
    std::thread::scope(|sc| {
        for (i, chunk) in buf.chunks_mut(rows_per * ww as usize).enumerate() {
            sc.spawn(move || {
                for (r, row) in chunk.chunks_mut(ww as usize).enumerate() {
                    let wy = (i * rows_per + r) as u32;
                    if wy < p.y || wy >= p.y + p.h {
                        row.fill(BG);
                        continue;
                    }
                    let py = wy - p.y;
                    row[..p.x as usize].fill(BG);
                    row[(p.x + p.w) as usize..].fill(BG);
                    let fy = (py as f32 + 0.5) * sy - 0.5;
                    let (v0, ty) = (fy.max(0.0).floor() as usize, (fy.max(0.0) - fy.max(0.0).floor()));
                    let dy = (py as f32 + 0.5).min(p.h as f32 - py as f32 - 0.5);
                    for px_ in 0..p.w {
                        // the rounded corners
                        if radius > 0.0 && dy < radius {
                            let dx = (px_ as f32 + 0.5).min(p.w as f32 - px_ as f32 - 0.5);
                            if dx < radius {
                                let (cx, cy) = (radius - dx, radius - dy);
                                if cx * cx + cy * cy > radius * radius {
                                    row[(p.x + px_) as usize] = BG;
                                    continue;
                                }
                            }
                        }
                        let c = if smooth {
                            let fx = ((px_ as f32 + 0.5) * sx - 0.5).max(0.0);
                            let (u0, tx) = (fx.floor() as usize, fx - fx.floor());
                            let (a, b, c, d) = (get(u0, v0), get(u0 + 1, v0), get(u0, v0 + 1), get(u0 + 1, v0 + 1));
                            let (wa, wb, wc, wd) = ((1.0 - tx) * (1.0 - ty), tx * (1.0 - ty), (1.0 - tx) * ty, tx * ty);
                            let m = |k: usize| (a[k] as f32 * wa + b[k] as f32 * wb + c[k] as f32 * wc + d[k] as f32 * wd + 0.5) as u32;
                            [m(0), m(1), m(2)]
                        } else {
                            get(((px_ as f32 + 0.5) * sx) as usize, ((py as f32 + 0.5) * sy) as usize)
                        };
                        row[(p.x + px_) as usize] = (c[0] << 16) | (c[1] << 8) | c[2];
                    }
                }
            });
        }
    });
}

/// A key's HID usage (keyboard page 0x07), as Apple's Simulator sends a hardware keyboard's keys
pub fn usage(k: KeyCode) -> Option<u32> {
    use KeyCode::*;
    let letters = [KeyA, KeyB, KeyC, KeyD, KeyE, KeyF, KeyG, KeyH, KeyI, KeyJ, KeyK, KeyL, KeyM, KeyN, KeyO, KeyP, KeyQ, KeyR, KeyS, KeyT, KeyU, KeyV, KeyW, KeyX, KeyY, KeyZ];
    if let Some(i) = letters.iter().position(|c| *c == k) {
        return Some(4 + i as u32);
    }
    let digits = [Digit1, Digit2, Digit3, Digit4, Digit5, Digit6, Digit7, Digit8, Digit9, Digit0];
    if let Some(i) = digits.iter().position(|c| *c == k) {
        return Some(0x1e + i as u32);
    }
    let fkeys = [F1, F2, F3, F4, F5, F6, F7, F8, F9, F10, F11, F12];
    if let Some(i) = fkeys.iter().position(|c| *c == k) {
        return Some(0x3a + i as u32);
    }
    Some(match k {
        Enter => 0x28,
        Escape => 0x29,
        Backspace => 0x2a,
        Tab => 0x2b,
        Space => 0x2c,
        Minus => 0x2d,
        Equal => 0x2e,
        BracketLeft => 0x2f,
        BracketRight => 0x30,
        Backslash => 0x31,
        Semicolon => 0x33,
        Quote => 0x34,
        Backquote => 0x35,
        Comma => 0x36,
        Period => 0x37,
        Slash => 0x38,
        CapsLock => 0x39,
        Insert => 0x49,
        Home => 0x4a,
        PageUp => 0x4b,
        Delete => 0x4c,
        End => 0x4d,
        PageDown => 0x4e,
        ArrowRight => 0x4f,
        ArrowLeft => 0x50,
        ArrowDown => 0x51,
        ArrowUp => 0x52,
        IntlBackslash => 0x64,
        ControlLeft => 0xe0,
        ShiftLeft => 0xe1,
        AltLeft => 0xe2,
        SuperLeft => 0xe3,
        ControlRight => 0xe4,
        ShiftRight => 0xe5,
        AltRight => 0xe6,
        SuperRight => 0xe7,
        _ => return None,
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_viewer_chosen() {
        assert_eq!(choice_of(None, true, false), Choice::Web);
        assert_eq!(choice_of(Some("web"), true, false), Choice::Web);
        assert_eq!(choice_of(Some("native"), false, true), Choice::Native);
        assert_eq!(choice_of(Some(" Auto "), true, false), Choice::Native);
        assert_eq!(choice_of(Some("auto"), true, true), Choice::Web);
        assert_eq!(choice_of(Some("auto"), false, false), Choice::Web);
    }

    #[test]
    fn keys_as_hid_usages() {
        assert_eq!(usage(KeyCode::KeyA), Some(4));
        assert_eq!(usage(KeyCode::KeyZ), Some(29));
        assert_eq!(usage(KeyCode::Digit1), Some(0x1e));
        assert_eq!(usage(KeyCode::Digit0), Some(0x27));
        assert_eq!(usage(KeyCode::Enter), Some(0x28));
        assert_eq!(usage(KeyCode::ArrowUp), Some(0x52));
        assert_eq!(usage(KeyCode::SuperLeft), Some(0xe3));
        assert_eq!(usage(KeyCode::F12), Some(0x45));
        assert_eq!(usage(KeyCode::NumLock), None);
    }

    /// a 2 x 1 frame (red, blue) turned 90: upright it is 1 x 2; drawn into 3 x 2 at x 1, the sides BG
    #[test]
    fn blit_turns_and_places() {
        let f = crate::ring::Frame { w: 2, h: 1, stride: 8, seq: 1, t_ns: 0, bgra: vec![] };
        let px = [0, 0, 255, 255, 255, 0, 0, 255];
        let mut buf = vec![0u32; 6];
        blit(&mut buf, 3, 2, Placed { x: 1, y: 0, w: 1, h: 2 }, &f, &px, 90, 0.0);
        assert_eq!(buf[0], BG);
        assert_eq!(buf[2], BG);
        // 90: upright (0, 0) is the frame's (w-1, 0), blue; (0, 1) its (0, 0), red
        assert_eq!(buf[1], 0x0000ff);
        assert_eq!(buf[4], 0xff0000);
    }
}
