//! The app extensions a Flutter app's Runner embeds (productType app-extension among its dependencies), as a SwiftPM
//! package: one executable per extension, linked as Xcode links one (entry point _NSExtensionMain, rpaths to the app's
//! Frameworks), its sources linked in from its Sources phase and synchronized folders (convert's plan), and the
//! Info.plist GENERATE_INFOPLIST_FILE = YES makes merged with the target's own. Versions are the target's
//! MARKETING_VERSION / CURRENT_PROJECT_VERSION, as Xcode writes them (ship's stamp aligns them with the app's). An
//! extension whose bundle id does not resolve, or whose INFOPLIST_FILE is missing, stops the build: a made-up bundle id
//! would ship a widget the app cannot talk to. One with no Swift sources is skipped with a warning.
use super::package::Linked;
use super::settings::{expand, expand_value, generator, Settings};
use crate::dev::convert::{c99_identifier, relpath, sw_sy};
use crate::dev::pbxproj;
use crate::exit::Exit;
use anyhow::{bail, Result};
use plist::{Dictionary, Value};
use std::collections::BTreeMap;
use std::path::{Path, PathBuf};

/// One extension to build into PlugIns/<name>.appex
#[derive(Debug)]
pub struct Ext {
    pub name: String,
    pub assets: Vec<PathBuf>,
    pub strings: Vec<PathBuf>,
    /// (source, path in the .appex)
    pub resources: Vec<(PathBuf, String)>,
    pub info_plist: PathBuf,
}

/// The extensions and the package's platform (the lowest minimum iOS)
pub struct Plan {
    pub platform: String,
    pub exts: Vec<Ext>,
    pub warnings: Vec<String>,
}

// fill-team-prefix fills these in every Info.plist of the bundle once the team is known (ship)
const TEAM_PREFIXES: [&str; 2] = ["$(AppIdentifierPrefix)", "$(TeamIdentifierPrefix)"];

fn fail(msg: String) -> anyhow::Error {
    Exit(1, msg).into()
}

/// The $(VAR)s of a static Info.plist's string, from the target's settings, else Xcode's defaults; a name nothing
/// defines becomes empty, as in Xcode, and goes to UNDEFINED; a form expand leaves (`$(NAME:modifier)`) stops the
/// build. The team prefixes stay for ship.
fn expand_plist(s: &str, settings: &Settings, name: &str, defaults: &[(&str, String)], undefined: &mut Vec<String>) -> Result<String> {
    let mut v = s.to_string();
    for (i, p) in TEAM_PREFIXES.iter().enumerate() {
        v = v.replace(p, &format!("\0{i}\0"));
    }
    v = expand(&v, &mut |r| {
        Ok(settings.raw(r).or_else(|| defaults.iter().find(|(k, _)| *k == r).map(|(_, v)| v.clone())).unwrap_or_else(|| {
            undefined.push(r.to_string());
            String::new()
        }))
    })?;
    for (i, p) in TEAM_PREFIXES.iter().enumerate() {
        v = v.replace(&format!("\0{i}\0"), p);
    }
    if TEAM_PREFIXES.iter().fold(v.clone(), |a, p| a.replace(p, "")).contains("$(") {
        bail!(fail(format!("error: extension {name}: Info.plist value '{v}' still has a $(...) after expansion")));
    }
    Ok(v)
}

/// The plist GENERATE_INFOPLIST_FILE = YES writes, over the target's own (whose $(VAR)s are expanded)
fn info_plist(settings: &Settings, region: &str, name: &str, bundle_id: &str, min_ios: &str, undefined: &mut Vec<String>) -> Result<Dictionary> {
    let or = |k: &str, d: &str| Some(settings.value(k)).filter(|v| !v.is_empty()).unwrap_or_else(|| d.into());
    let s = |v: &str| Value::from(v);
    let mut generated: Vec<(&str, Value)> = vec![
        ("CFBundleDevelopmentRegion", s(region)),
        ("CFBundleExecutable", s(&or("EXECUTABLE_NAME", name))),
        ("CFBundleIdentifier", s(bundle_id)),
        ("CFBundleInfoDictionaryVersion", s("6.0")),
        ("CFBundleName", s(&or("PRODUCT_NAME", name))),
        // Xcode's value for an app extension: the installer refuses an .appex whose package type says anything else
        ("CFBundlePackageType", s("XPC!")),
        ("CFBundleShortVersionString", s(&or("MARKETING_VERSION", "1.0"))),
        ("CFBundleVersion", s(&or("CURRENT_PROJECT_VERSION", "1"))),
        ("CFBundleSupportedPlatforms", Value::Array(vec![s("iPhoneOS")])),
        ("MinimumOSVersion", s(min_ios)),
    ];
    let display = settings.value("INFOPLIST_KEY_CFBundleDisplayName");
    if !display.is_empty() {
        generated.push(("CFBundleDisplayName", s(&display)));
    }
    let families = settings.value("TARGETED_DEVICE_FAMILY");
    if !families.is_empty() {
        generated.push(("UIDeviceFamily", Value::Array(families.split(',').filter_map(|f| f.trim().parse::<i64>().ok()).map(Value::from).collect())));
    }
    let mut info = Dictionary::new();
    let source = settings.value("INFOPLIST_FILE");
    if !source.is_empty() {
        let path = Path::new(&settings.builtin["PROJECT_DIR"]).join(&source);
        if !path.is_file() {
            bail!(fail(format!("error: extension {name}: INFOPLIST_FILE {source} does not exist")));
        }
        let defaults = [
            ("PRODUCT_NAME", name.into()),
            ("EXECUTABLE_NAME", name.into()),
            ("PRODUCT_MODULE_NAME", c99_identifier(name)),
            ("DEVELOPMENT_LANGUAGE", region.into()),
            ("PRODUCT_BUNDLE_PACKAGE_TYPE", "XPC!".into()),
        ];
        info = expand_value(Value::from_file(&path)?, &mut |v| expand_plist(v, settings, name, &defaults, undefined))?.into_dictionary().unwrap_or_default();
    }
    let generate = settings.value("GENERATE_INFOPLIST_FILE").eq_ignore_ascii_case("YES");
    // a static plist: Xcode still stamps these from the build, whatever the plist says or omits
    let stamped = ["CFBundleExecutable", "CFBundleIdentifier", "CFBundleName", "CFBundleShortVersionString", "CFBundleVersion", "CFBundleSupportedPlatforms", "MinimumOSVersion"];
    for (k, v) in generated {
        if generate || (stamped.contains(&k) && !info.contains_key(k)) {
            info.insert(k.into(), v);
        }
    }
    Ok(info)
}

pub(crate) fn version_key(v: &str) -> Vec<u64> {
    let n: Vec<u64> = v.split(|c: char| !c.is_ascii_digit()).filter(|p| !p.is_empty()).filter_map(|p| p.parse().ok()).collect();
    if n.is_empty() {
        vec![0]
    } else {
        n
    }
}

/// Writes the extensions' sources (links) and <name>-Info.plist into OUT; the plan to assemble them
pub fn plan(app: &Path, out: &Path, configuration: &str) -> Result<Plan> {
    let ios = app.join("ios");
    let mut gen = generator(&ios, Some("Runner"))?;
    gen.out_dir = out.to_string_lossy().into_owned();
    let (app_id, _) = gen.pick_target()?;
    let app_min = Some(Settings::new(&ios, configuration, "Runner")?.value("IPHONEOS_DEPLOYMENT_TARGET")).filter(|v| !v.is_empty()).unwrap_or_else(|| "13.0".into());
    let region = pbxproj::str(gen.project(), "developmentRegion").filter(|r| !r.is_empty()).unwrap_or("en").to_string();
    let (mut platform, mut exts) = (app_min.clone(), vec![]);
    for (ext_id, ext) in gen.extension_targets(app_id) {
        let name = pbxproj::str(ext, "name").unwrap_or_default().to_string();
        let settings = Settings::new(&ios, configuration, &name)?;
        let files = gen.plan_target_files(ext_id, ext)?;
        if files.swift.is_empty() {
            gen.warn(format!("extension {name} has no Swift sources; skipped"));
            continue;
        }
        for (link, dest) in &files.symlinks {
            let l = out.join(link);
            if let Some(d) = l.parent() {
                std::fs::create_dir_all(d)?;
            }
            if l.symlink_metadata().is_err() {
                std::os::unix::fs::symlink(relpath(&Path::new(&gen.proj_dir).join(dest).to_string_lossy(), &l.parent().unwrap().to_string_lossy()), &l)?;
            }
        }
        let bundle_id = settings.value("PRODUCT_BUNDLE_IDENTIFIER");
        if bundle_id.is_empty() || bundle_id.contains("$(") {
            bail!(fail(format!(
                "error: extension {name}: PRODUCT_BUNDLE_IDENTIFIER does not resolve ({}); a made-up value would ship a broken extension",
                if bundle_id.is_empty() { "unset" } else { &bundle_id }
            )));
        }
        let min_ios = Some(settings.value("IPHONEOS_DEPLOYMENT_TARGET")).filter(|v| !v.is_empty()).unwrap_or_else(|| app_min.clone());
        if version_key(&min_ios) < version_key(&platform) {
            platform = min_ios.clone();
        }
        let root = out.join("Sources").join(&name);
        let mut e = Ext { name: name.clone(), assets: vec![], strings: vec![], resources: vec![], info_plist: out.join(format!("{name}-Info.plist")) };
        for (_, rel) in &files.resources {
            if rel.split('/').any(|p| p.starts_with('.')) {
                continue; // .DS_Store and friends: junk Xcode never ships
            }
            let path = root.join(rel);
            if !path.exists() {
                gen.warn(format!("extension {name}: resource {rel} is not on disk; skipped"));
            } else if rel.ends_with(".xcassets") {
                e.assets.push(path);
            } else if rel.ends_with(".xcstrings") {
                e.strings.push(path);
            } else {
                e.resources.push((path, rel.clone()));
            }
        }
        let mut undefined = vec![];
        let info = info_plist(&settings, &region, &name, &bundle_id, &min_ios, &mut undefined)?;
        undefined.sort();
        undefined.dedup();
        if !undefined.is_empty() {
            gen.warn(format!("extension {name}: Info.plist uses $({}), which no build setting of the target defines: empty, as in Xcode", undefined.join("), $(")));
        }
        std::fs::write(&e.info_plist, crate::dev::ship::xml(Value::Dictionary(info))?)?;
        exts.push(e);
    }
    Ok(Plan { platform, exts, warnings: gen.warnings() })
}

/// Writes OUT's Package.swift for PLAN; PODS: by extension, what its pods add to the compile and the link
pub fn manifest(out: &Path, plan: &Plan, pods: &BTreeMap<String, Linked>) -> Result<()> {
    let flags = |v: &[String]| v.iter().map(|f| format!("{f:?}, ")).collect::<String>();
    let targets: String = plan
        .exts
        .iter()
        .map(|e| {
            let p = pods.get(&e.name).cloned().unwrap_or_default();
            // the build copies (and compiles) the resources itself: SwiftPM would want a defaultLocalization for an
            // X.lproj
            let exclude: Vec<String> = e.resources.iter().map(|(_, rel)| rel.clone()).collect();
            format!(
                r#"    .executableTarget(
      name: {},
      exclude: [{}],
      swiftSettings: [.unsafeFlags([{}"-parse-as-library"])],
      linkerSettings: [
        .linkedFramework("Foundation"),
        .unsafeFlags([
          // The entry point of every app extension: Foundation implements
          // _NSExtensionMain, which bootstraps the extension runtime.
          "-Xlinker", "-e", "-Xlinker", "_NSExtensionMain",
          "-Xlinker", "-rpath", "-Xlinker", "@executable_path/../../Frameworks",
          "-Xlinker", "-rpath", "-Xlinker", "@executable_path/Frameworks",{}
        ]),
      ]
    ),
"#,
                sw_sy(&e.name),
                flags(&exclude).trim_end_matches(", "),
                flags(&p.compile),
                if p.link.is_empty() { String::new() } else { format!("\n          {}", flags(&p.link).trim_end_matches(", ")) + "," },
            )
        })
        .collect();
    let manifest = format!(
        "// swift-tools-version: 5.9\n// Generated by x86sim dev flutter from ios/Runner.xcodeproj.\n// Regenerate (rebuild) after changing the Xcode project.\nimport PackageDescription\n\nlet package = Package(\n  name: \"RunnerExtensions\",\n  platforms: [.iOS({})],\n  targets: [\n{targets}  ]\n)\n",
        sw_sy(&plan.platform)
    );
    std::fs::write(out.join("Package.swift"), manifest)?;
    Ok(())
}
