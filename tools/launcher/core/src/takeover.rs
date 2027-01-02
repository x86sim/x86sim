//! "Take over": a person has the device for themselves. The hub's button marks it (`<state dir>/taken-over`); from then
//! on what an agent asks of it is refused at once, whatever it came through (an MCP tool, a batch's or flow's step, an
//! x86sim command), except what only looks: snapshots, screenshots, logs. The hub's own controls, which are the
//! person's, go on. It ends when they hand it back, when the device stops, or TTL after their last input in the hub.
//! `x86sim --force COMMAND` is for a person at a terminal: a refusal does not name it, or agents would use it.
use crate::instance::Instance;
use anyhow::{bail, Result};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, Ordering};
use std::time::{Duration, SystemTime};

const TTL: Duration = Duration::from_secs(30 * 60);

static FORCED: AtomicBool = AtomicBool::new(false);

/// This process was told to act on taken-over devices too (`x86sim --force`)
pub fn force() {
    FORCED.store(true, Ordering::Relaxed);
}

fn marker(st: &Path) -> PathBuf {
    st.join("taken-over")
}

/// The device whose state dir is `st` is taken over; the mark's time is the person's last input
pub(crate) fn held(st: &Path) -> bool {
    std::fs::metadata(marker(st)).and_then(|m| m.modified()).is_ok_and(|t| t.elapsed().map_or(true, |age| age < TTL))
}

pub fn take(inst: &Instance) -> Result<()> {
    if let Some(off) = off(inst) {
        bail!(off);
    }
    std::fs::write(marker(&inst.state_dir), "")?;
    tracing::info!(device = %inst.name, "taken over");
    Ok(())
}

pub fn hand_back(inst: &Instance) -> Result<()> {
    match std::fs::remove_file(marker(&inst.state_dir)) {
        Err(e) if e.kind() != std::io::ErrorKind::NotFound => Err(e.into()),
        _ => Ok(()),
    }
}

/// The person used it (the hub's input)
pub(crate) fn used(inst: &Instance) {
    if held(&inst.state_dir) {
        let _ = std::fs::File::options().write(true).open(marker(&inst.state_dir)).and_then(|f| f.set_modified(SystemTime::now()));
    }
}

fn off(inst: &Instance) -> Option<String> {
    crate::ax::device_off(inst).filter(|w| w.contains(crate::ax::OFF_MARK))
}

/// Refuses `what` (a tool or command, with its target) on a device a person has taken over, and shows it in the hub
pub fn check(inst: &Instance, what: &str) -> Result<()> {
    if FORCED.load(Ordering::Relaxed) || !held(&inst.state_dir) {
        return Ok(());
    }
    if off(inst).is_some() {
        return hand_back(inst);
    }
    crate::acts::blocked(inst, what);
    bail!("{what}: not done, the user has control of {}. It can still be looked at (snapshot, screenshot); use another device, or ask them to hand it back in the hub", inst.name)
}

/// Whether an x86sim command (its first word and arguments) acts on a device, rather than looks at it or needs none.
/// A flow's steps and dev's run ask for themselves.
pub fn command_acts(c: &str, a: &[String]) -> bool {
    let looks = matches!(a.first().map(String::as_str), Some("status" | "list" | "ls" | "show" | "log"));
    match c {
        "tap" | "swipe" | "key" | "text" | "type" | "long-press" | "scroll" | "scroll-to" | "press" | "fill" | "drag" | "set-value" | "ax-action" | "walk" => true,
        "pinch" | "pan2" | "home" | "lock" | "crown" | "openurl" | "app" | "dismiss" | "raw" | "button" | "shake" | "rotate" | "orientation" | "gamepad" | "memwarn" | "pointer" | "gesture" | "appswitcher" | "standby" | "trackpad" => true,
        "launch" | "terminate" | "install" | "uninstall" | "spawn" | "push" | "addmedia" | "install_app_data" | "icloud_sync" => true,
        "stop" | "restart" | "pause" | "resume" | "recover" | "erase" | "upgrade" | "test" | "xctest" | "debug" => true,
        "fold" => !a.is_empty(),
        "open" => a.first().is_some_and(|u| u.contains(':')),
        "location" | "privacy" | "ui" | "status_bar" | "statusbar" | "pbcopy" | "pbsync" | "keychain" | "locale" | "timezone" | "fidelity" | "env" => !looks,
        "audio" => a.first().map(String::as_str) == Some("inject"),
        "keyboard" | "biometric" | "motion" | "clock" | "bgtask" | "documents" | "docs" | "bluetooth" | "haptics" | "camera" | "arkit" | "nfc" => !looks,
        _ => false,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_hold_ends_after_its_last_input() {
        let d = std::env::temp_dir().join(format!("x86sim-taken-{}", std::process::id()));
        std::fs::create_dir_all(&d).unwrap();
        assert!(!held(&d));
        std::fs::write(marker(&d), "").unwrap();
        assert!(held(&d));
        let f = std::fs::File::options().write(true).open(marker(&d)).unwrap();
        f.set_modified(SystemTime::now() - TTL).unwrap();
        assert!(!held(&d));
        std::fs::remove_dir_all(&d).unwrap();
    }

    #[test]
    fn looking_is_not_acting() {
        let v = |s: &str| s.split_whitespace().map(String::from).collect::<Vec<_>>();
        for (c, a) in [("tap", "General"), ("stop", ""), ("ui", "appearance dark"), ("open", "https://example.com"), ("camera", "webcam"), ("audio", "inject speech.wav"), ("launch", "com.foo")] {
            assert!(command_acts(c, &v(a)), "{c} {a}");
        }
        for (c, a) in [("snapshot", ""), ("screenshot", "a.png"), ("wait-for", "General"), ("logs", "app"), ("open", "settings"), ("camera", "status"), ("audio", "record out.wav"), ("env", "show"), ("start", ""), ("listapps", "")] {
            assert!(!command_acts(c, &v(a)), "{c} {a}");
        }
    }
}
