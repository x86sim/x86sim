//! A retail device's life as files (erase, clone, saved, the pool's clones): its folder is the whole device. What
//! the device wrote over its firmware is the overlay's upper folder (`volume/upper`), its Data volume's disk is
//! `disks/`, its hardware identity (serial, MLB, platform UUID, ECID, MAC addresses) ikernel keeps in the Data volume
//! (`/private/var/db/idroid/device-identity`), its UDID for x86Sim in `sim.env`.
//!
//! - **A copy** (clone, saved save / restore, a pool's member) is the folder copied with reflinks where the file
//!   system has them, in a user namespace of its own: the upper folder's whiteouts are character devices 0/0, which
//!   only there an unprivileged copy can make, and the overlay's work folder (the kernel's, mode 0) can be read. The
//!   copy is a new device ([`renew`]): a UDID of its own, and at its first boot a hardware identity of its own
//!   (crate::retail::run makes one where `.identity` is not there; ikernel drops MobileGestalt's cache of the old).
//! - **Erase** empties the overlay and makes the Data volume's disk the firmware's again, as a new device's, but
//!   keeps the device's identity, as erasing a phone does: its UDID and its hardware identity.
use super::Firmware;
use anyhow::{Context, Result};
use std::path::Path;
use std::process::{Command, Stdio};

/// The device's hardware identity in its overlay (ikernel's; kept through an erase)
const IDENTITY: &str = "volume/upper/private/var/db/idroid/device-identity";

/// What a copy leaves behind: the overlay's work folder and the mount point (both emptied, the kernel fills them),
/// the run state of the last boot (ikernel's shared memory, its sockets and FIFOs, locks)
const RUN_STATE: [&str; 8] = ["volume/work", "root", ".ikernel-shm", "data", "volume.sock", "quick-actions.fifo", ".lifecycle.lock", "launcher.json.lock"];

/// Copies the retail device folder `src` (off) into `dst` (not there yet) and makes the copy a device of its own:
/// [`renew`]. Reflinks where the file system has them (cp --reflink=auto; the disk image stays sparse).
pub fn copy(src: &Path, dst: &Path) -> Result<()> {
    anyhow::ensure!(!dst.exists(), "{} exists", dst.display());
    let out = Command::new("unshare")
        .args(["--user", "--map-root-user", "cp", "-a", "--reflink=auto", "--sparse=always"])
        .arg(src)
        .arg(dst)
        .stdin(Stdio::null())
        .output()
        .context("unshare cp")?;
    if !out.status.success() {
        let _ = remove(dst);
        anyhow::bail!("copying {}: {}", src.display(), String::from_utf8_lossy(&out.stderr).trim());
    }
    clean(dst)?;
    // (without the marker its first boot makes a hardware identity of its own: crate::retail::run)
    let _ = std::fs::remove_file(dst.join(".identity"));
    renew(dst)
}

/// A copy's run state gone and its empty folders made again ([`RUN_STATE`])
pub fn clean(d: &Path) -> Result<()> {
    for x in RUN_STATE {
        let p = d.join(x);
        if p.is_dir() {
            remove(&p)?;
        } else {
            let _ = std::fs::remove_file(&p);
        }
    }
    for x in ["volume/work", "root", "data"] {
        std::fs::create_dir_all(d.join(x))?;
    }
    Ok(())
}

/// A copy made a device of its own: a new UDID and its frame ring by its own folder name in `sim.env` (its first boot
/// makes its hardware identity: [`copy`] took `.identity` away)
pub fn renew(dev: &Path) -> Result<()> {
    let fw = super::of_dir(dev).with_context(|| format!("{}: no retail.json", dev.display()))?;
    write_env(dev, fw, &super::new_udid())
}

/// `sim.env`: the screen and model as the hub and screenshots read them, the device's UDID, its frame ring
pub(super) fn write_env(dev: &Path, fw: &Firmware, udid: &str) -> Result<()> {
    let env = [
        ("SIMULATOR_MODEL_IDENTIFIER", fw.model_id.to_string()),
        ("SIMULATOR_MAINSCREEN_WIDTH", fw.screen.0.to_string()),
        ("SIMULATOR_MAINSCREEN_HEIGHT", fw.screen.1.to_string()),
        ("SIMULATOR_MAINSCREEN_SCALE", fw.scale.to_string()),
        ("SIMULATOR_UDID", udid.to_string()),
        ("SIMFB_RING", ring_value(dev)),
    ];
    std::fs::write(dev.join("sim.env"), env.iter().map(|(k, v)| format!("{k}={v}\n")).collect::<String>())?;
    Ok(())
}

fn ring_value(dev: &Path) -> String {
    format!("{}{}", crate::rundir::DARLING_VIEW, crate::instance::ring_for(dev).display())
}

/// The ring of a start from here, as a simulator's boot writes it at every start: `sim.env` may be from an older version,
/// which named it without the data folder, or from a login with another run dir
pub(super) fn renew_ring(dev: &Path) -> Result<()> {
    let p = dev.join("sim.env");
    let was = std::fs::read_to_string(&p).with_context(|| p.display().to_string())?;
    let now: String = was.lines().map(|l| if l.starts_with("SIMFB_RING=") { format!("SIMFB_RING={}\n", ring_value(dev)) } else { format!("{l}\n") }).collect();
    if now != was {
        std::fs::write(p, now)?;
    }
    Ok(())
}

/// An empty overlay and the Data volume's disk as the firmware's (fwprep's makeDisk formatted it with the firmware's
/// own newfs_apfs; sparse, 128 GB): a new device's, and an erased one's
pub(super) fn new_volume(dev: &Path, fw: &Firmware) -> Result<()> {
    for d in ["root", "volume/upper", "volume/work", "disks"] {
        std::fs::create_dir_all(dev.join(d))?;
    }
    let disk = fw.dir().join("disks/disk0s1");
    if disk.is_file() {
        let to = dev.join("disks/disk0s1");
        let _ = std::fs::remove_file(&to);
        let ok = Command::new("cp").args(["--reflink=auto", "--sparse=always"]).arg(&disk).arg(&to).status()?.success();
        anyhow::ensure!(ok, "copying {} failed", disk.display());
    }
    Ok(())
}

/// Erases the retail device `dev` (off): what it wrote over its firmware goes, its Data volume's disk is the
/// firmware's again, as a new device's; its UDID and its hardware identity stay, as a phone's do through an erase.
/// Its keybag key goes with its data (ikernel makes a new one).
pub fn erase(dev: &Path) -> Result<()> {
    let fw = super::of_dir(dev).with_context(|| format!("{}: no retail.json", dev.display()))?;
    let identity = std::fs::read(dev.join(IDENTITY)).ok();
    remove(&dev.join("volume"))?;
    for f in [".home-reached", "aks.key", ".aks.key.lock", "device-identity.applied"] {
        let _ = std::fs::remove_file(dev.join(f));
    }
    clean(dev)?;
    new_volume(dev, fw)?;
    if let Some(id) = identity {
        let p = dev.join(IDENTITY);
        std::fs::create_dir_all(p.parent().unwrap_or(dev))?;
        std::fs::write(&p, id)?;
    }
    Ok(())
}

/// Removes a device's folder or part of it, the overlay's too: its work folder is the kernel's, mode 0 (made
/// readable first); its whiteouts are files like any other to unlink
pub fn remove(p: &Path) -> Result<()> {
    if std::fs::remove_dir_all(p).is_ok() || !p.exists() {
        return Ok(());
    }
    let _ = Command::new("chmod").args(["-R", "u+rwx"]).arg(p).status();
    std::fs::remove_dir_all(p).with_context(|| p.display().to_string())
}

#[cfg(test)]
mod tests {
    #[test]
    fn a_start_names_the_ring_anew() {
        let dev = std::env::temp_dir().join(format!("x86sim-retail-ring-{}/var/device-a64-r", std::process::id()));
        std::fs::create_dir_all(&dev).unwrap();
        let env = dev.join("sim.env");
        std::fs::write(&env, "SIMULATOR_UDID=U\nSIMFB_RING=/Volumes/SystemRoot/run/user/1/x86sim-a64-r-simfb.ring\nX86SIM_NFC_DIR=/n\n").unwrap();
        super::renew_ring(&dev).unwrap();
        assert_eq!(std::fs::read_to_string(&env).unwrap(), format!("SIMULATOR_UDID=U\nSIMFB_RING={}\nX86SIM_NFC_DIR=/n\n", super::ring_value(&dev)));
        assert!(!super::ring_value(&dev).ends_with("/x86sim-a64-r-simfb.ring"));
        std::fs::remove_dir_all(dev.ancestors().nth(2).unwrap()).unwrap();
    }
}
