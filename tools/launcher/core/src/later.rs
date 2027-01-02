//! Services on demand: the jobs of the features on auto that only some apps need (`Feature::auto` with `jobs`) stay out
//! of launchd at a simulator's boot, in `<device>/LaunchDaemons-later`, until an app asks for one of their services:
//! libsimshim in that app (host/simshim/compat/simshim_later.c) moves the feature's job files into `LaunchDaemons` and
//! has launchd load them. (Widgets, which no app asks for, start with an install instead: crate::widgets.)
use anyhow::{Context, Result};
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

/// feature id -> its jobs
pub type Demand = BTreeMap<String, Vec<String>>;

/// Takes a feature's jobs off the list, also where another feature has them too: they are there from the boot
pub fn at_once(demand: &mut Demand, feature: &str) {
    let jobs = demand.remove(feature).unwrap_or_default();
    demand.values_mut().for_each(|d| d.retain(|j| !jobs.contains(j)));
}

/// Where a boot leaves the job files launchd is not to load yet (it loads all of LaunchDaemons)
pub fn dir(dev: &Path) -> PathBuf {
    dev.join("LaunchDaemons-later")
}

/// Moves one written job file there
pub fn put(dev: &Path, job: &str) -> Result<()> {
    let (file, dir) = (format!("{job}.plist"), dir(dev));
    std::fs::create_dir_all(&dir)?;
    std::fs::rename(dev.join("LaunchDaemons").join(&file), dir.join(&file)).with_context(|| job.to_string())
}

/// Moves the jobs of `demand` there and writes libsimshim's list beside them: a line "S <service> <feature>" for each
/// Mach service, "J <feature> <label>" for each job. A job two features have is in the list for both; the first takes it
pub fn put_all(dev: &Path, demand: &Demand) -> Result<()> {
    let mut list = String::from("\n");
    for (feature, jobs) in demand {
        for j in jobs {
            if !dir(dev).join(format!("{j}.plist")).is_file() {
                put(dev, j)?;
            }
            list += &format!("J {feature} {j}\n");
            let job = crate::mksimdevice::read_dict(&dir(dev).join(format!("{j}.plist"))).with_context(|| format!("{j}: unreadable"))?;
            for s in job.get("MachServices").and_then(|m| m.as_dictionary()).into_iter().flat_map(|m| m.keys()) {
                list += &format!("S {s} {feature}\n");
            }
        }
    }
    if !demand.is_empty() {
        std::fs::write(dir(dev).join("services"), list)?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    /// A pair needs rapportd from the boot, which "homekit" has too
    #[test]
    fn at_once_wins_over_the_other_features() {
        let mut demand = Demand::from([("homekit".into(), vec!["a.homed".into(), "a.rapportd".into()]), ("sharing".into(), vec!["a.rapportd".into(), "a.wcd".into()])]);
        at_once(&mut demand, "sharing");
        assert_eq!(demand, Demand::from([("homekit".into(), vec!["a.homed".into()])]));
        at_once(&mut demand, "sharing");
        assert_eq!(demand.len(), 1);
    }

    #[test]
    fn a_shared_job_is_listed_for_both_features() {
        let dev = crate::dev::testutil::tmp("later");
        std::fs::create_dir_all(dev.join("LaunchDaemons")).unwrap();
        for (j, s) in [("a.homed", "a.homed.xpc"), ("a.rapportd", "a.rapport.link")] {
            plist::to_file_xml(dev.join(format!("LaunchDaemons/{j}.plist")), &serde_json::json!({"Label": j, "MachServices": {s: true}})).unwrap();
        }
        let demand = Demand::from([("homekit".into(), vec!["a.homed".into(), "a.rapportd".into()]), ("sharing".into(), vec!["a.rapportd".into()])]);
        put_all(&dev, &demand).unwrap();
        assert_eq!(
            std::fs::read_to_string(dir(&dev).join("services")).unwrap(),
            "\nJ homekit a.homed\nS a.homed.xpc homekit\nJ homekit a.rapportd\nS a.rapport.link homekit\nJ sharing a.rapportd\nS a.rapport.link sharing\n"
        );
        assert!(dir(&dev).join("a.rapportd.plist").is_file() && !dev.join("LaunchDaemons/a.rapportd.plist").exists());
        std::fs::remove_dir_all(dev).unwrap();
    }
}
