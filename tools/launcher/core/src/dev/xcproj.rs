//! project.xcproj: the JSON project file Xcode 27 keeps in a .xcodeproj instead of project.pbxproj. Swift Build's
//! project reader (sweetpad) reads only project.pbxproj, so the build gets one made from it as Xcode 27.2's own
//! `xcodebuild -convert-project` makes it (checked on a Mac, both ways): the same objects, settings and file memberships.
//! It lives in a generated <Name>.xcodeproj outside the project (readable()), with the project's folder as its
//! project directory and root group, and the bundle's other contents (schemes, the workspace's Package.resolved)
//! linked from the project's own.
//!
//! The format, as Xcode reads it: JSON that allows trailing commas. A node of `files` is a file (`path`), a `group`,
//! `variant-group`, `version-group` or a synchronized `folder`; a path is relative to its group unless it starts with
//! <PROJECT>/, <PRODUCTS>/, <SDK>/, <DEVELOPER>/ or /. A node's `target-membership` names build phases
//! ("App/compile-sources", "App/copy/Embed Frameworks", or an object with the build file's settings); a folder's names
//! targets. A build setting `KEY[config=Debug]` belongs to that configuration only.
use anyhow::{bail, Context, Result};
use plist::{Dictionary, Value};
use serde_json::Value as J;
use std::collections::HashMap;
use std::path::{Path, PathBuf};

pub const FILE: &str = "project.xcproj";

/// Whether a .xcodeproj keeps its project as project.xcproj rather than project.pbxproj
pub fn holds(xcodeproj: &Path) -> bool {
    xcodeproj.join(FILE).is_file() && !xcodeproj.join("project.pbxproj").is_file()
}

/// The .xcodeproj sweetpad reads for XCODEPROJ: itself, or for a project.xcproj one, a generated <Name>.xcodeproj
/// (in the cache, by the project's path) with its project.pbxproj, made again when the project changed
pub fn readable(xcodeproj: &Path) -> Result<PathBuf> {
    if !holds(xcodeproj) {
        return Ok(xcodeproj.to_path_buf());
    }
    let abs = std::path::absolute(xcodeproj)?;
    let (Some(root), Some(name)) = (abs.parent(), abs.file_name()) else { bail!("{}: no project folder", abs.display()) };
    let text = std::fs::read_to_string(abs.join(FILE)).with_context(|| abs.join(FILE).display().to_string())?;
    let doc = convert(&text, root).with_context(|| abs.join(FILE).display().to_string())?;
    let stem = Path::new(name).file_stem().unwrap_or_default().to_string_lossy();
    let out = super::xdg("XDG_CACHE_HOME", ".cache").join("omarchy-apple-dev/xcproj").join(format!("{stem}-{}", super::project::xcode_path_hash(&abs.to_string_lossy()))).join(name);
    std::fs::create_dir_all(&out)?;
    let pbx = super::pbxproj::write(&doc);
    // (written only when it changed: Swift Build plans again for a newer project file)
    if std::fs::read_to_string(out.join("project.pbxproj")).ok().as_deref() != Some(pbx.as_str()) {
        std::fs::write(out.join("project.pbxproj.tmp"), &pbx)?;
        std::fs::rename(out.join("project.pbxproj.tmp"), out.join("project.pbxproj"))?;
    }
    let own: Vec<_> = std::fs::read_dir(&abs)?.flatten().map(|e| e.file_name()).filter(|n| n != FILE).collect();
    for e in std::fs::read_dir(&out)?.flatten() {
        if e.file_name() != "project.pbxproj" && !own.contains(&e.file_name()) {
            std::fs::remove_file(e.path())?;
        }
    }
    for n in own {
        let link = out.join(&n);
        if std::fs::read_link(&link).ok().as_deref() != Some(abs.join(&n).as_path()) {
            let _ = std::fs::remove_file(&link);
            std::os::unix::fs::symlink(abs.join(&n), &link)?;
        }
    }
    Ok(out)
}

/// project.xcproj's JSON (trailing commas allowed)
fn json(text: &str) -> Result<J> {
    let (mut out, mut in_str, mut esc) = (String::with_capacity(text.len()), false, false);
    let mut chars = text.char_indices().peekable();
    while let Some((i, c)) = chars.next() {
        if in_str {
            (esc, in_str) = (c == '\\' && !esc, !(c == '"' && !esc));
        } else if c == '"' {
            in_str = true;
        } else if c == ',' && text[i + 1..].trim_start().starts_with([']', '}']) {
            continue;
        }
        out.push(c);
    }
    Ok(serde_json::from_str(&out)?)
}

/// A stable object id for a name: 24 hex digits of its MD5
fn id(seed: &str) -> String {
    use md5::Digest;
    md5::Md5::digest(seed.as_bytes())[..12].iter().map(|b| format!("{b:02X}")).collect()
}

fn s(v: &str) -> Value {
    Value::String(v.into())
}

fn strs(v: &J) -> Value {
    Value::Array(v.as_array().into_iter().flatten().map(|x| s(&text(x))).collect())
}

fn text(v: &J) -> String {
    v.as_str().map(String::from).unwrap_or_else(|| v.to_string())
}

fn dict<const N: usize>(pairs: [(&str, Value); N]) -> Dictionary {
    pairs.into_iter().map(|(k, v)| (k.to_string(), v)).collect()
}

/// "27.2" as Xcode's attribute (2720)
fn version_number(v: &str) -> String {
    let mut p = v.split('.').map(|x| x.parse::<u32>().unwrap_or(0));
    (p.next().unwrap_or(0) * 100 + p.next().unwrap_or(0) * 10).to_string()
}

/// A path's anchor: (sourceTree, path)
fn anchored(path: &str) -> (&'static str, &str) {
    for (a, tree) in [("<PROJECT>", "SOURCE_ROOT"), ("<PRODUCTS>", "BUILT_PRODUCTS_DIR"), ("<SDK>", "SDKROOT"), ("<DEVELOPER>", "DEVELOPER_DIR")] {
        if let Some(rest) = path.strip_prefix(a) {
            return (tree, rest.trim_start_matches('/'));
        }
    }
    (if path.starts_with('/') { "<absolute>" } else { "<group>" }, path)
}

/// Copy phases' destinations (bundle-base-path) as Xcode writes them (dstSubfolder)
const SUBFOLDERS: [(&str, &str); 15] = [
    ("frameworks-directory", "Frameworks"),
    ("plugins-directory", "PlugIns"),
    ("build-products-directory", "Product"),
    ("resources-directory", "Resources"),
    ("executables-directory", "Executables"),
    ("shared-frameworks-directory", "SharedFrameworks"),
    ("shared-support-directory", "SharedSupport"),
    ("java-directory", "Java"),
    ("contents-directory", "Contents"),
    ("headers-directory", "Headers"),
    ("private-headers-directory", "PrivateHeaders"),
    ("apple-scripts-directory", "AppleScripts"),
    ("main-executable-file", "MainExecutable"),
    ("shallow-main-executable-file", "MainExecutable_Shallow"),
    ("package-info-file", "PkgInfo"),
];

/// Phases named by a string, and their isa
const PHASES: [(&str, &str); 4] =
    [("compile-sources", "PBXSourcesBuildPhase"), ("frameworks", "PBXFrameworksBuildPhase"), ("resources", "PBXResourcesBuildPhase"), ("headers", "PBXHeadersBuildPhase")];

/// A build phase's key, as memberships name it after the target: "compile-sources", "copy/Embed Frameworks"
fn phase_key(p: &J) -> String {
    match p.as_str() {
        Some(k) => k.into(),
        None => format!("{}/{}", text(&p["kind"]), p["name"].as_str().unwrap_or_default()),
    }
}

struct Conv {
    objects: Dictionary,
    notes: Vec<String>,
    /// targets: name -> id
    targets: HashMap<String, String>,
    /// build phases: "Target/compile-sources" -> (id, its build files)
    phases: HashMap<String, (String, Vec<Value>)>,
    /// synchronized folders each target holds
    folders: HashMap<String, Vec<Value>>,
    /// file references: navigator path ("Products/App.app") and project-relative path -> id
    nav: HashMap<String, String>,
    paths: HashMap<String, String>,
    main: Vec<Value>,
}

/// The project.pbxproj document of a project.xcproj, for the project in folder ROOT
pub fn convert(src: &str, root: &Path) -> Result<Dictionary> {
    let x = json(src)?;
    let mut c = Conv { objects: Dictionary::new(), notes: vec![], targets: HashMap::new(), phases: HashMap::new(), folders: HashMap::new(), nav: HashMap::new(), paths: HashMap::new(), main: vec![] };
    let targets = x["targets"].as_array().cloned().unwrap_or_default();
    for t in &targets {
        let name = t["name"].as_str().context("a target has no name")?;
        c.targets.insert(name.into(), t["id"].as_str().map(String::from).unwrap_or_else(|| id(&format!("target/{name}"))));
        for p in t["build-phases"].as_array().into_iter().flatten() {
            let key = format!("{name}/{}", phase_key(p));
            c.phases.insert(key.clone(), (id(&format!("phase/{key}")), vec![]));
        }
    }
    let root_str = root.to_string_lossy().into_owned();
    for n in x["files"].as_array().into_iter().flatten() {
        let i = c.node(n, "", "", "")?;
        c.main.push(s(&i));
    }
    let configs: Vec<(String, Option<String>)> =
        x["configurations"].as_array().into_iter().flatten().map(|v| (v["name"].as_str().or(v.as_str()).unwrap_or_default().to_string(), v["file"].as_str().map(String::from))).collect();
    let default = x["default-configuration"].as_str().unwrap_or("Release").to_string();
    // packages: identity -> reference id
    let mut packages: HashMap<String, String> = HashMap::new();
    let mut package_refs = vec![];
    for p in x["packages"].as_array().into_iter().flatten() {
        let (o, key) = match p["kind"].as_str() {
            Some("remote") => {
                let url = p["repository"].as_str().unwrap_or_default();
                let v = &p["version"];
                let req = if let Some(m) = v["up-to-next-major-version"].as_str() {
                    dict([("kind", s("upToNextMajorVersion")), ("minimumVersion", s(m))])
                } else if let Some(m) = v["up-to-next-minor-version"].as_str() {
                    dict([("kind", s("upToNextMinorVersion")), ("minimumVersion", s(m))])
                } else if let Some(r) = v["version-range"].as_str() {
                    let (lo, hi) = r.split_once("..<").unwrap_or((r, ""));
                    dict([("kind", s("versionRange")), ("maximumVersion", s(hi)), ("minimumVersion", s(lo))])
                } else if let Some(e) = v["version"].as_str() {
                    dict([("kind", s("exactVersion")), ("version", s(e))])
                } else if let Some(b) = v["branch"].as_str() {
                    dict([("branch", s(b)), ("kind", s("branch"))])
                } else if let Some(r) = v["revision"].as_str() {
                    dict([("kind", s("revision")), ("revision", s(r))])
                } else {
                    bail!("package {url}: no version requirement Xcode knows ({v})")
                };
                (dict([("isa", s("XCRemoteSwiftPackageReference")), ("repositoryURL", s(url)), ("requirement", Value::Dictionary(req))]), url.to_string())
            }
            Some("local") => {
                let path = p["path"].as_str().unwrap_or_default();
                (dict([("isa", s("XCLocalSwiftPackageReference")), ("relativePath", s(path))]), path.to_string())
            }
            k => bail!("package kind {k:?} is not one Xcode writes"),
        };
        let identity = key.trim_end_matches('/').rsplit('/').next().unwrap_or_default().trim_end_matches(".git").to_lowercase();
        let i = id(&format!("package/{key}"));
        c.objects.insert(i.clone(), Value::Dictionary(o));
        packages.insert(identity, i.clone());
        package_refs.push(s(&i));
    }
    // a configuration's settings: KEY[config=NAME] as KEY, unless KEY itself is set (Xcode keeps that one)
    let settings = |owner: &J, conf: &str| -> Dictionary {
        let mut out = Dictionary::new();
        let all: Vec<(&String, &J)> = owner["build-settings"].as_object().into_iter().flatten().collect();
        for only_plain in [true, false] {
            for (k, v) in &all {
                let cond = k.find("[config=").and_then(|i| k[i..].find(']').map(|j| (i, i + j)));
                let key = match cond {
                    None if only_plain => k.to_string(),
                    Some((i, j)) if !only_plain && &k[i + 8..j] == conf => format!("{}{}", &k[..i], &k[j + 1..]),
                    _ => continue,
                };
                if !out.contains_key(&key) {
                    out.insert(key, if v.is_array() { strs(v) } else { s(&text(v)) });
                }
            }
        }
        out
    };
    // package products first: their build files join the targets' phases
    let mut products: HashMap<String, Vec<Value>> = HashMap::new();
    for t in &targets {
        let name = t["name"].as_str().unwrap_or_default();
        for m in t["package-product-members"].as_array().into_iter().flatten() {
            let product = m["product-name"].as_str().unwrap_or_default();
            let pid = id(&format!("product/{name}/{product}"));
            let mut o = dict([("isa", s("XCSwiftPackageProductDependency"))]);
            if let Some(p) = m["package"].as_str() {
                let r = packages.get(&p.to_lowercase()).with_context(|| format!("target {name}: product {product} of package {p:?}, not a package of the project"))?;
                o.insert("package".into(), s(r));
            }
            o.insert("productName".into(), s(product));
            c.objects.insert(pid.clone(), Value::Dictionary(o));
            products.entry(name.into()).or_default().push(s(&pid));
            if m["build-phase"].is_object() {
                let mut b = m["build-phase"].clone();
                b["build-phase"] = J::String(format!("{name}/{}", text(&b["build-phase"])));
                c.member(&b, &format!("{name}/{product}"), ("productRef", &pid))?;
            }
        }
    }
    let mut target_ids = vec![];
    let mut target_attrs = Dictionary::new();
    for t in &targets {
        let name = t["name"].as_str().unwrap_or_default();
        let tid = c.targets[name].clone();
        target_ids.push(s(&tid));
        let based: HashMap<&str, &str> = t["specialized-configurations"].as_array().into_iter().flatten().filter_map(|v| Some((v["name"].as_str()?, v["file"].as_str()?))).collect();
        let list = c.config_list(&format!("target/{name}"), &configs.iter().map(|(n, _)| (n.clone(), based.get(n.as_str()).map(|f| f.to_string()))).collect::<Vec<_>>(), &default, |n| settings(t, n));
        let mut phases = vec![];
        for p in t["build-phases"].as_array().into_iter().flatten() {
            let key = format!("{name}/{}", phase_key(p));
            let (pid, files) = c.phases[&key].clone();
            let mut o = Dictionary::new();
            let install = p["scope"].as_str() == Some("install");
            match (p.as_str(), p["kind"].as_str()) {
                (Some(k), _) => {
                    let isa = PHASES.iter().find(|(n, _)| *n == k).map(|(_, i)| *i).with_context(|| format!("target {name}: build phase {k:?}"))?;
                    o.insert("isa".into(), s(isa));
                }
                (_, Some("copy")) => {
                    o.insert("isa".into(), s("PBXCopyFilesBuildPhase"));
                    o.insert("dstPath".into(), s(p["relative-path"].as_str().unwrap_or_default()));
                    let sub = match p["bundle-base-path"].as_str() {
                        None => "None",
                        Some(b) => SUBFOLDERS.iter().find(|(k, _)| *k == b).map(|(_, v)| *v).with_context(|| format!("target {name}: copy destination {b:?}"))?,
                    };
                    o.insert("dstSubfolder".into(), s(sub));
                    o.insert("name".into(), s(p["name"].as_str().unwrap_or_default()));
                }
                (_, Some("script")) => {
                    o.insert("isa".into(), s("PBXShellScriptBuildPhase"));
                    if p["run-on-every-build"].as_bool() == Some(true) {
                        o.insert("alwaysOutOfDate".into(), s("1"));
                    }
                    for (k, pk) in [("input-paths", "inputPaths"), ("input-file-list-paths", "inputFileListPaths"), ("output-paths", "outputPaths"), ("output-file-list-paths", "outputFileListPaths")]
                    {
                        o.insert(pk.into(), strs(&p[k]));
                    }
                    for (k, pk) in [("name", "name"), ("dependency-file", "dependencyFile"), ("shell", "shellPath"), ("script", "shellScript")] {
                        if let Some(v) = p[k].as_str() {
                            o.insert(pk.into(), s(v));
                        }
                    }
                    if p["log-environment-variables"].as_bool() != Some(true) {
                        o.insert("showEnvVarsInLog".into(), s("0"));
                    }
                }
                (_, k) => bail!("target {name}: build phase kind {k:?}"),
            }
            o.insert("buildActionMask".into(), s("2147483647"));
            o.insert("files".into(), Value::Array(files));
            o.insert("runOnlyForDeploymentPostprocessing".into(), s(if install { "1" } else { "0" }));
            c.objects.insert(pid.clone(), Value::Dictionary(o));
            phases.push(s(&pid));
        }
        let mut deps = vec![];
        for d in t["dependencies"].as_array().into_iter().flatten() {
            let other = d.as_str().or(d["target"].as_str()).unwrap_or_default();
            let Some(oid) = c.targets.get(other).cloned() else { bail!("target {name}: dependency on {other:?}, not a target of the project") };
            let (did, pid) = (id(&format!("dependency/{name}/{other}")), id(&format!("proxy/{name}/{other}")));
            let proxy = dict([("isa", s("PBXContainerItemProxy")), ("containerPortal", s(&id("project"))), ("proxyType", s("1")), ("remoteGlobalIDString", s(&oid)), ("remoteInfo", s(other))]);
            let mut dep = dict([("isa", s("PBXTargetDependency")), ("target", s(&oid)), ("targetProxy", s(&pid))]);
            platforms(&mut dep, &d["platforms"]);
            c.objects.insert(pid, Value::Dictionary(proxy));
            c.objects.insert(did.clone(), Value::Dictionary(dep));
            deps.push(s(&did));
        }
        let mut o = Dictionary::new();
        let kind = t["kind"].as_str().unwrap_or("native");
        o.insert(
            "isa".into(),
            s(match kind {
                "native" => "PBXNativeTarget",
                "aggregate" => "PBXAggregateTarget",
                k => bail!("target {name}: kind {k:?} is not supported"),
            }),
        );
        o.insert("buildConfigurationList".into(), s(&list));
        o.insert("buildPhases".into(), Value::Array(phases));
        if kind == "native" {
            let rules = t["build-rules"].as_array().into_iter().flatten().enumerate().map(|(i, r)| c.rule(name, i, r)).collect();
            o.insert("buildRules".into(), Value::Array(rules));
        }
        o.insert("dependencies".into(), Value::Array(deps));
        if let Some(f) = c.folders.get(name).filter(|f| !f.is_empty()) {
            o.insert("fileSystemSynchronizedGroups".into(), Value::Array(f.clone()));
        }
        o.insert("name".into(), s(name));
        if let Some(p) = products.remove(name) {
            o.insert("packageProductDependencies".into(), Value::Array(p));
        }
        o.insert("productName".into(), s(name));
        if let Some(p) = t["product"].as_str() {
            o.insert("productReference".into(), s(c.nav.get(p).with_context(|| format!("target {name}: product {p:?} is no file of the project"))?));
        }
        if kind == "native" {
            let ty = t["full-product-type"].as_str().map(String::from).unwrap_or_else(|| format!("com.apple.product-type.{}", t["product-type"].as_str().unwrap_or_default()));
            o.insert("productType".into(), s(&ty));
        }
        c.objects.insert(tid.clone(), Value::Dictionary(o));
        let mut a = Dictionary::new();
        if let Some(v) = t["last-swift-migration"].as_str() {
            a.insert("LastSwiftMigration".into(), s(&version_number(v)));
        }
        if let Some(h) = t["test-host-target"].as_str() {
            a.insert("TestTargetID".into(), s(c.targets.get(h).with_context(|| format!("target {name}: test host {h:?} is no target"))?));
        }
        if !a.is_empty() {
            target_attrs.insert(tid, Value::Dictionary(a));
        }
    }
    let list = c.config_list("project", &configs, &default, |n| settings(&x, n));
    let mut attrs = Dictionary::new();
    let parallel = x["build-independent-targets-in-parallel"].as_bool() != Some(false);
    attrs.insert("BuildIndependentTargetsInParallel".into(), s(if parallel { "1" } else { "0" }));
    for (k, a) in [("last-swift-update", "LastSwiftUpdateCheck"), ("last-upgrade", "LastUpgradeCheck")] {
        if let Some(v) = x[k].as_str() {
            attrs.insert(a.into(), s(&version_number(v)));
        }
    }
    if let Some(o) = x["organization"].as_str().filter(|o| !o.is_empty()) {
        attrs.insert("ORGANIZATIONNAME".into(), s(o));
    }
    attrs.insert("TargetAttributes".into(), Value::Dictionary(target_attrs));
    let dev = x["localizations"]["development"].as_str().unwrap_or("en");
    let mut regions: Vec<String> = x["localizations"]["supported"].as_array().into_iter().flatten().map(text).collect();
    if !regions.iter().any(|r| r == dev) {
        regions.push(dev.into());
    }
    regions.sort();
    // the project's folder, also as the root group's: sweetpad finds a folder reference's package from the root group
    let main = id("group/");
    c.objects.insert(main.clone(), Value::Dictionary(dict([("isa", s("PBXGroup")), ("children", Value::Array(c.main.clone())), ("path", s(&root_str)), ("sourceTree", s("<absolute>"))])));
    let mut p = dict([("isa", s("PBXProject")), ("attributes", Value::Dictionary(attrs)), ("buildConfigurationList", s(&list)), ("developmentRegion", s(dev)), ("hasScannedForEncodings", s("0"))]);
    p.insert("knownRegions".into(), Value::Array(regions.iter().map(|r| s(r)).collect()));
    p.insert("mainGroup".into(), s(&main));
    p.insert("minimizedProjectReferenceProxies".into(), s("1"));
    if !package_refs.is_empty() {
        p.insert("packageReferences".into(), Value::Array(package_refs));
    }
    p.insert("preferredProjectObjectVersion".into(), s("110"));
    // the products group: named by products-group (null: none), else the top group named Products
    let products = match &x["products-group"] {
        J::Null if x.get("products-group").is_some() => None,
        v => c.nav.get(v.as_str().unwrap_or("Products")).cloned(),
    };
    if let Some(g) = products {
        p.insert("productRefGroup".into(), s(&g));
    }
    p.insert("projectDirPath".into(), s(&root_str));
    p.insert("projectRoot".into(), s(""));
    p.insert("targets".into(), Value::Array(target_ids));
    c.objects.insert(id("project"), Value::Dictionary(p));
    for n in &c.notes {
        super::xcodebuild::note(&format!("{FILE}: {n}"));
    }
    let mut objects: Vec<_> = std::mem::take(&mut c.objects).into_iter().collect();
    objects.sort_by(|a, b| a.0.cmp(&b.0));
    Ok(dict([
        ("archiveVersion", s("1")),
        ("classes", Value::Dictionary(Dictionary::new())),
        ("objectVersion", s("110")),
        ("objects", Value::Dictionary(objects.into_iter().collect())),
        ("rootObject", s(&id("project"))),
    ]))
}

/// One platform filter as Xcode writes it (platformFilter), more as a list (platformFilters)
fn platforms(o: &mut Dictionary, v: &J) {
    match v.as_array().map(Vec::as_slice) {
        Some([one]) => {
            o.insert("platformFilter".into(), s(&text(one)));
        }
        Some(more) if !more.is_empty() => {
            o.insert("platformFilters".into(), strs(v));
        }
        _ => {}
    }
}

/// A build file's ATTRIBUTES from its membership's settings, in Xcode's order
fn attributes(m: &J) -> Vec<Value> {
    let mut a = vec![];
    if m["code-sign-on-copy"].as_bool() == Some(true) {
        a.push(s("CodeSignOnCopy"));
    }
    if m["header-preservation"].as_str() == Some("remove-on-copy") {
        a.push(s("RemoveHeadersOnCopy"));
    }
    match m["header-role"].as_str() {
        Some("public") => a.push(s("Public")),
        Some("private") => a.push(s("Private")),
        _ => {}
    }
    if m["is-weak"].as_bool() == Some(true) {
        a.push(s("Weak"));
    }
    match m["code-generation"].as_str() {
        Some("skip") => a.push(s("no_codegen")),
        Some(v) => a.push(s(v)),
        None => {}
    }
    a
}

/// Keys of a membership object this reader turns into the build file
const MEMBER_KEYS: [&str; 8] = ["build-phase", "arguments", "platforms", "code-sign-on-copy", "header-preservation", "header-role", "is-weak", "code-generation"];

impl Conv {
    /// A navigator node, under the group whose navigator path is NAV and whose folder (project-relative) is DIR; its id
    fn node(&mut self, n: &J, nav: &str, dir: &str, seed: &str) -> Result<String> {
        let path = n["path"].as_str();
        let name = n["name"].as_str();
        let (tree, rel) = anchored(path.unwrap_or(""));
        let shown = name.or(path.map(|p| p.rsplit('/').next().unwrap_or(p))).unwrap_or_default();
        let nav = if nav.is_empty() { shown.to_string() } else { format!("{nav}/{shown}") };
        let at = match (path, tree) {
            (None, _) => dir.to_string(),
            (_, "<group>") if !dir.is_empty() => format!("{dir}/{rel}"),
            (_, "<group>" | "SOURCE_ROOT" | "<absolute>") => rel.to_string(),
            (_, t) => format!("{t}/{rel}"),
        };
        let seed = format!("{seed}/{nav}");
        let i = n["id"].as_str().map(String::from).unwrap_or_else(|| id(&format!("file{seed}")));
        let kind = n["kind"].as_str().unwrap_or("file");
        let mut o = Dictionary::new();
        let mut children = vec![];
        for (k, ch) in n["children"].as_array().into_iter().flatten().enumerate() {
            // (a variant's file is named by its region: Base.lproj/Main.storyboard is Base)
            let ch = match (kind, ch["name"].as_str(), ch["path"].as_str().and_then(|p| p.split('/').find_map(|c| c.strip_suffix(".lproj")))) {
                ("variant-group", None, Some(region)) => {
                    let mut c = ch.clone();
                    c["name"] = J::String(region.into());
                    c
                }
                _ => ch.clone(),
            };
            children.push(s(&self.node(&ch, &nav, &at, &format!("{seed}#{k}"))?));
        }
        match kind {
            "group" => o.insert("isa".into(), s("PBXGroup")),
            "variant-group" => o.insert("isa".into(), s("PBXVariantGroup")),
            "version-group" => o.insert("isa".into(), s("XCVersionGroup")),
            "folder" => o.insert("isa".into(), s("PBXFileSystemSynchronizedRootGroup")),
            "file" => o.insert("isa".into(), s("PBXFileReference")),
            k => bail!("{nav}: node kind {k:?}"),
        };
        if kind == "file" {
            if let Some(e) = n["encoding"].as_str() {
                let code = match e {
                    "utf8" => "4",
                    "ascii" => "1",
                    "iso-latin-1" => "5",
                    "utf16" => "10",
                    "macos-roman" => "30",
                    _ => "",
                };
                if !code.is_empty() {
                    o.insert("fileEncoding".into(), s(code));
                }
            }
            if let Some(t) = n["type"].as_str() {
                o.insert("explicitFileType".into(), s(t));
            }
            if n["index"].as_bool() == Some(false) {
                o.insert("includeInIndex".into(), s("0"));
            }
        }
        if matches!(kind, "group" | "variant-group" | "version-group") {
            o.insert("children".into(), Value::Array(children.clone()));
        }
        if kind == "version-group" {
            if let Some(cur) = n["current-version"].as_str() {
                let k = n["children"].as_array().into_iter().flatten().position(|ch| ch["path"].as_str() == Some(cur)).with_context(|| format!("{nav}: current version {cur:?} is no child"))?;
                o.insert("currentVersion".into(), children[k].clone());
            }
            if let Some(t) = n["type"].as_str() {
                o.insert("versionGroupType".into(), s(t));
            }
        }
        // (Xcode names a file anchored elsewhere by its file name: <SDK>/System/Library/Frameworks/X.framework)
        match name {
            Some(nm) => {
                o.insert("name".into(), s(nm));
            }
            None if kind == "file" && !matches!(tree, "<group>" | "BUILT_PRODUCTS_DIR") && rel.contains('/') => {
                o.insert("name".into(), s(&shown));
            }
            None => {}
        }
        if path.is_some() {
            o.insert("path".into(), s(rel));
        }
        o.insert("sourceTree".into(), s(tree));
        let mut exceptions = vec![];
        for (k, e) in n["membership-exceptions"].as_array().into_iter().flatten().enumerate() {
            exceptions.push(s(&self.exception(e, &format!("{seed}!{k}"), &nav)?));
        }
        if !exceptions.is_empty() {
            o.insert("exceptions".into(), Value::Array(exceptions));
        }
        for m in n["target-membership"].as_array().into_iter().flatten() {
            if kind == "folder" {
                let t = m.as_str().with_context(|| format!("{nav}: a folder's membership names a target"))?;
                self.targets.get(t).with_context(|| format!("{nav}: member of {t:?}, not a target"))?;
                self.folders.entry(t.into()).or_default().push(s(&i));
            } else {
                let m = if m.is_string() { serde_json::json!({ "build-phase": m }) } else { m.clone() };
                self.member(&m, &format!("{seed}@{}", text(&m["build-phase"])), ("fileRef", &i))?;
            }
        }
        if kind == "file" {
            self.paths.insert(at, i.clone());
        }
        self.nav.insert(nav, i.clone());
        self.objects.insert(i.clone(), Value::Dictionary(o));
        Ok(i)
    }

    /// A build file in the phase a membership names ("Target/compile-sources"), for (fileRef | productRef, id)
    fn member(&mut self, m: &J, seed: &str, what: (&str, &str)) -> Result<()> {
        let phase = text(&m["build-phase"]);
        let bid = id(&format!("buildfile{seed}"));
        let mut o = dict([("isa", s("PBXBuildFile")), (what.0, s(what.1))]);
        platforms(&mut o, &m["platforms"]);
        let mut settings = Dictionary::new();
        let a = attributes(m);
        if !a.is_empty() {
            settings.insert("ATTRIBUTES".into(), Value::Array(a));
        }
        if let Some(f) = m["arguments"].as_str() {
            settings.insert("COMPILER_FLAGS".into(), s(f));
        }
        if !settings.is_empty() {
            o.insert("settings".into(), Value::Dictionary(settings));
        }
        for k in m.as_object().into_iter().flatten().map(|(k, _)| k).filter(|k| !MEMBER_KEYS.contains(&k.as_str())) {
            self.notes.push(format!("{phase}: membership setting {k:?} not read"));
        }
        let Some((_, files)) = self.phases.get_mut(&phase) else { bail!("membership in {phase:?}, no build phase of a target") };
        files.push(s(&bid));
        self.objects.insert(bid, Value::Dictionary(o));
        Ok(())
    }

    /// A synchronized folder's exception set: a target's (`target`: also its headers' roles, per-file compiler flags
    /// and platforms) or one build phase's (`build-phase`)
    fn exception(&mut self, e: &J, seed: &str, nav: &str) -> Result<String> {
        let i = id(&format!("exception{seed}"));
        let list = |k: &str| -> Vec<String> { e[k].as_array().into_iter().flatten().map(text).collect() };
        let mut files = [list("inclusions"), list("exclusions")].concat();
        files.sort();
        let mut o = Dictionary::new();
        let by = |k: &str, f: fn(&J) -> Value| -> Option<Value> {
            let d: Dictionary = e[k].as_object()?.iter().map(|(p, v)| (p.clone(), f(v))).collect();
            (!d.is_empty()).then_some(Value::Dictionary(d))
        };
        let attrs = by("attributes", |m| Value::Array(attributes(m)));
        if let Some(t) = e["target"].as_str() {
            o.insert("isa".into(), s("PBXFileSystemSynchronizedBuildFileExceptionSet"));
            if let Some(f) = by("compiler-flags", |v| s(&text(v))) {
                o.insert("additionalCompilerFlagsByRelativePath".into(), f);
            }
            if let Some(a) = attrs {
                o.insert("attributesByRelativePath".into(), a);
            }
            o.insert("membershipExceptions".into(), Value::Array(files.iter().map(|f| s(f)).collect()));
            if let Some(p) = by("platforms", strs) {
                o.insert("platformFiltersByRelativePath".into(), p);
            }
            for (k, pk) in [("private-headers", "privateHeaders"), ("public-headers", "publicHeaders")] {
                if e[k].is_array() {
                    o.insert(pk.into(), strs(&e[k]));
                }
            }
            o.insert("target".into(), s(self.targets.get(t).with_context(|| format!("{nav}: exceptions for {t:?}, not a target"))?));
        } else if let Some(p) = e["build-phase"].as_str() {
            o.insert("isa".into(), s("PBXFileSystemSynchronizedGroupBuildPhaseMembershipExceptionSet"));
            if let Some(a) = attrs {
                o.insert("attributesByRelativePath".into(), a);
            }
            o.insert("buildPhase".into(), s(&self.phases.get(p).with_context(|| format!("{nav}: exceptions for {p:?}, no build phase of a target"))?.0));
            o.insert("membershipExceptions".into(), Value::Array(files.iter().map(|f| s(f)).collect()));
        } else {
            bail!("{nav}: an exception set names neither a target nor a build phase");
        }
        self.objects.insert(i.clone(), Value::Dictionary(o));
        Ok(i)
    }

    fn rule(&mut self, target: &str, k: usize, r: &J) -> Value {
        let i = id(&format!("rule/{target}/{k}"));
        let mut o = dict([("isa", s("PBXBuildRule"))]);
        for (key, pk) in [("name", "name"), ("processor", "compilerSpec"), ("file-patterns", "filePatterns"), ("file-type", "fileType")] {
            if let Some(v) = r[key].as_str() {
                o.insert(pk.into(), s(v));
            }
        }
        for (key, pk) in [("input-files", "inputFiles"), ("output-files", "outputFiles")] {
            if r[key].is_array() {
                o.insert(pk.into(), strs(&r[key]));
            }
        }
        if r["output-files-compiler-flags"].is_array() {
            o.insert("outputFilesCompilerFlags".into(), strs(&r["output-files-compiler-flags"]));
        }
        if r["run-once-per-architecture"].as_bool() == Some(true) {
            o.insert("runOncePerArchitecture".into(), s("1"));
        }
        if let Some(v) = r["script"].as_str() {
            o.insert("script".into(), s(v));
        }
        self.objects.insert(i.clone(), Value::Dictionary(o));
        s(&i)
    }

    /// A configuration list: (name, base .xcconfig) each, with the settings each gets; its id
    fn config_list(&mut self, owner: &str, configs: &[(String, Option<String>)], default: &str, settings: impl Fn(&str) -> Dictionary) -> String {
        let mut ids = vec![];
        for (name, file) in configs {
            let ci = id(&format!("config/{owner}/{name}"));
            let mut o = dict([("isa", s("XCBuildConfiguration"))]);
            if let Some(f) = file {
                // (the project's reference to that file, else one of its own)
                let (tree, rel) = anchored(f);
                let fid = match self.paths.get(rel) {
                    Some(i) => i.clone(),
                    None => {
                        let i = id(&format!("file/xcconfig/{f}"));
                        self.objects
                            .insert(i.clone(), Value::Dictionary(dict([("isa", s("PBXFileReference")), ("path", s(rel)), ("sourceTree", s(if tree == "<group>" { "SOURCE_ROOT" } else { tree }))])));
                        self.paths.insert(rel.to_string(), i.clone());
                        self.main.push(s(&i));
                        i
                    }
                };
                o.insert("baseConfigurationReference".into(), s(&fid));
            }
            o.insert("buildSettings".into(), Value::Dictionary(settings(name)));
            o.insert("name".into(), s(name));
            self.objects.insert(ci.clone(), Value::Dictionary(o));
            ids.push(s(&ci));
        }
        let li = id(&format!("configlist/{owner}"));
        self.objects.insert(
            li.clone(),
            Value::Dictionary(dict([
                ("isa", s("XCConfigurationList")),
                ("buildConfigurations", Value::Array(ids)),
                ("defaultConfigurationIsVisible", s("0")),
                ("defaultConfigurationName", s(default)),
            ])),
        );
        li
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /// tests/dev/fixtures/xcproj: a project written for this test (Xcode 27.2's `-convert-project` reads it, and the
    /// project.pbxproj it makes from it means what convert's does)
    #[test]
    fn lantern() {
        let fx = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../../tests/dev/fixtures/xcproj/Lantern.xcodeproj");
        assert!(holds(&fx));
        let doc = convert(&std::fs::read_to_string(fx.join(FILE)).unwrap(), Path::new("/src/lantern")).unwrap();
        // what it writes reads back the same
        let p = super::super::pbxproj::Pbxproj { doc: super::super::pbxproj::parse(&super::super::pbxproj::write(&doc)).unwrap().into_dictionary().unwrap() };
        assert_eq!(p.doc, doc);
        let st = |o: &Dictionary, k: &str| super::super::pbxproj::str(o, k).unwrap_or("").to_string();
        let list = |o: &Dictionary, k: &str| -> Vec<String> { o.get(k).and_then(Value::as_array).into_iter().flatten().filter_map(|v| v.as_string().map(String::from)).collect() };
        let root = p.root().unwrap();
        assert_eq!((st(root, "projectDirPath"), st(root, "developmentRegion"), list(root, "knownRegions")), ("/src/lantern".into(), "fr".into(), vec!["Base".to_string(), "en".into(), "fr".into()]));
        let main = p.get(root, "mainGroup").unwrap();
        assert_eq!((st(main, "path"), st(main, "sourceTree")), ("/src/lantern".into(), "<absolute>".into()));
        let attrs = root["attributes"].as_dictionary().unwrap();
        assert_eq!((st(attrs, "ORGANIZATIONNAME"), st(attrs, "LastUpgradeCheck"), st(attrs, "LastSwiftUpdateCheck")), ("Lantern Works".into(), "2700".into(), "2720".into()));
        let reqs: Vec<String> = p
            .refs(root, "packageReferences")
            .iter()
            .map(|(_, o)| format!("{} {}", st(o, "repositoryURL") + &st(o, "relativePath"), o.get("requirement").and_then(Value::as_dictionary).map_or(String::new(), |r| st(r, "kind"))))
            .collect();
        assert_eq!(reqs, ["https://example.com/acme/swift-glow.git upToNextMajorVersion", "https://example.com/acme/Wick versionRange", "Packages/Flame "]);

        let target = |n: &str| p.refs(root, "targets").into_iter().find(|(_, t)| st(t, "name") == n).unwrap().1;
        // a configuration's settings; its base .xcconfig
        fn config<'a>(p: &'a super::super::pbxproj::Pbxproj, o: &'a Dictionary, n: &str) -> &'a Dictionary {
            let list = p.get(o, "buildConfigurationList").unwrap();
            p.refs(list, "buildConfigurations").into_iter().find(|(_, c)| super::super::pbxproj::str(c, "name") == Some(n)).unwrap().1
        }
        let set = |o: &Dictionary, n: &str| config(&p, o, n)["buildSettings"].as_dictionary().unwrap().clone();
        let base = |o: &Dictionary, n: &str| p.get(config(&p, o, n), "baseConfigurationReference").map(|f| st(f, "path"));
        assert_eq!((base(root, "Debug"), base(root, "Release")), (Some("Shared.xcconfig".into()), None));
        assert_eq!(st(&set(root, "Debug"), "SWIFT_OPTIMIZATION_LEVEL"), "-Onone");
        assert!(!set(root, "Release").contains_key("SWIFT_OPTIMIZATION_LEVEL"));
        assert_eq!(list(&set(root, "Release"), "OTHER_LDFLAGS"), ["$(inherited)", "-ObjC"]);
        let (app, beacon, wicks) = (target("Lantern"), target("Beacon"), target("Wicks"));
        // KEY[config=Debug] gives way to KEY; other conditions stay on the key
        assert_eq!(st(&set(app, "Debug"), "PRODUCT_BUNDLE_IDENTIFIER"), "works.lantern.app");
        assert_eq!(st(&set(app, "Debug"), "SWIFT_ACTIVE_COMPILATION_CONDITIONS[sdk=iphonesimulator*]"), "SIM $(inherited)");
        assert!(!set(app, "Release").keys().any(|k| k.starts_with("SWIFT_ACTIVE")));
        assert_eq!((base(beacon, "Debug"), base(beacon, "Release")), (None, Some("Widget.xcconfig".into())));
        assert_eq!(
            (st(app, "isa"), st(app, "productType"), st(p.get(app, "productReference").unwrap(), "path")),
            ("PBXNativeTarget".into(), "com.apple.product-type.application".into(), "Lantern.app".into())
        );
        assert_eq!((st(wicks, "isa"), wicks.contains_key("productType")), ("PBXAggregateTarget".into(), false));
        let deps: Vec<(String, String)> = p.refs(app, "dependencies").iter().map(|(_, d)| (st(p.get(d, "target").unwrap(), "name"), st(d, "platformFilter"))).collect();
        assert_eq!(deps, [("Beacon".into(), "".into()), ("Wicks".into(), "ios".into())]);

        // phases: (isa, build files as "path [settings] filter" or "product (package)")
        let phases = |t: &Dictionary| -> Vec<(String, Vec<String>)> {
            p.refs(t, "buildPhases")
                .iter()
                .map(|(_, ph)| {
                    let files = p
                        .refs(ph, "files")
                        .iter()
                        .map(|(_, b)| {
                            let what = match p.get(b, "fileRef") {
                                Some(f) => format!("{}{}", st(f, "name").chars().next().map_or(String::new(), |_| st(f, "name") + "="), st(f, "path")),
                                None => {
                                    let r = p.get(b, "productRef").unwrap();
                                    format!("{} ({})", st(r, "productName"), p.get(r, "package").map_or(String::new(), |k| st(k, "repositoryURL")))
                                }
                            };
                            let value = |v: &Value| match v {
                                Value::Array(a) => a.iter().filter_map(Value::as_string).collect::<Vec<_>>().join(","),
                                v => v.as_string().unwrap_or("").to_string(),
                            };
                            let settings =
                                b.get("settings").and_then(Value::as_dictionary).map_or(String::new(), |d| format!(" {:?}", d.iter().map(|(k, v)| format!("{k}={}", value(v))).collect::<Vec<_>>()));
                            format!("{what}{settings}{}", st(b, "platformFilter"))
                        })
                        .collect();
                    (st(ph, "isa"), files)
                })
                .collect()
        };
        let got = phases(app);
        assert_eq!(
            got.iter().map(|(i, _)| i.as_str()).collect::<Vec<_>>(),
            ["PBXShellScriptBuildPhase", "PBXSourcesBuildPhase", "PBXFrameworksBuildPhase", "PBXResourcesBuildPhase", "PBXCopyFilesBuildPhase"]
        );
        assert_eq!(got[1].1, ["LanternApp.swift", "Legacy.m [\"COMPILER_FLAGS=-fno-objc-arc\"]ios", "Oil.xcdatamodeld"]);
        assert_eq!(got[2].1, ["Flame ()", "Glow (https://example.com/acme/swift-glow.git)"]);
        assert_eq!(got[3].1, ["Lamp.xcassets", "Launch.storyboard="]);
        assert_eq!(got[4].1.len(), 1);
        let phase = |t: &Dictionary, k: usize| p.refs(t, "buildPhases")[k].1.clone();
        let (script, copy) = (phase(app, 0), phase(app, 4));
        assert_eq!((st(&script, "shellPath"), st(&script, "showEnvVarsInLog"), script.contains_key("alwaysOutOfDate")), ("/bin/zsh".into(), "0".into(), false));
        assert_eq!(list(&script, "outputPaths"), ["$(DERIVED_FILE_DIR)/trimmed"]);
        assert_eq!((st(&copy, "dstSubfolder"), st(&copy, "dstPath"), st(&copy, "name")), ("PlugIns".into(), "".into(), "Embed Extensions".into()));
        let embedded = p.refs(&copy, "files")[0].1.clone();
        assert_eq!(list(embedded["settings"].as_dictionary().unwrap(), "ATTRIBUTES"), ["RemoveHeadersOnCopy"]);
        let count = phase(wicks, 0);
        assert_eq!((st(&count, "alwaysOutOfDate"), count.contains_key("showEnvVarsInLog")), ("1".into(), false));
        assert_eq!(phases(beacon)[1].1, ["WidgetKit.framework=System/Library/Frameworks/WidgetKit.framework [\"ATTRIBUTES=Weak\"]", "WickKit (https://example.com/acme/Wick)"]);
        let wk = p.refs(p.refs(beacon, "buildPhases")[1].1, "files")[0].1;
        assert_eq!(st(p.get(wk, "fileRef").unwrap(), "sourceTree"), "SDKROOT");

        // groups: a variant's files named by region, a version group's current version
        let variant = p.of_isa("PBXVariantGroup").next().unwrap().1;
        assert_eq!(
            p.refs(variant, "children").iter().map(|(_, f)| format!("{}:{}", st(f, "name"), st(f, "path"))).collect::<Vec<_>>(),
            ["Base:Base.lproj/Launch.storyboard", "en:en.lproj/Launch.strings"]
        );
        let model = p.of_isa("XCVersionGroup").next().unwrap().1;
        assert_eq!((st(p.get(model, "currentVersion").unwrap(), "path"), st(model, "versionGroupType")), ("Oil 2.xcdatamodel".into(), "wrapper.xcdatamodel".into()));
        // the synchronized folder: the target holding it, exceptions by target
        let folder = p.refs(beacon, "fileSystemSynchronizedGroups")[0].1;
        assert_eq!(st(folder, "path"), "Beacon");
        assert!(!app.contains_key("fileSystemSynchronizedGroups"));
        let ex: Vec<String> = p
            .refs(folder, "exceptions")
            .iter()
            .map(|(_, e)| {
                format!(
                    "{} {:?} {}",
                    st(p.get(e, "target").unwrap(), "name"),
                    list(e, "membershipExceptions"),
                    e.get("additionalCompilerFlagsByRelativePath").and_then(Value::as_dictionary).map_or(String::new(), |d| st(d, "Glow.swift"))
                )
            })
            .collect();
        assert_eq!(ex, ["Beacon [\"Beacon-Info.plist\", \"Notes.md\"] ", "Lantern [\"Glow.swift\"] -DSHARED"]);
        assert_eq!(st(p.get(root, "productRefGroup").unwrap(), "name"), "Products");
    }

    #[test]
    fn json_with_trailing_commas() {
        assert_eq!(json(r#"{ "a": [ "x,]", 1, ], "b": { "c": "}", }, }"#).unwrap(), serde_json::json!({"a": ["x,]", 1], "b": {"c": "}"}}));
        assert_eq!(json(r#"{ "q": "say \"hi\", ]" , }"#).unwrap(), serde_json::json!({"q": "say \"hi\", ]"}));
    }

    #[test]
    fn mistakes_are_named() {
        let err = |s: &str| convert(s, Path::new("/p")).unwrap_err().to_string();
        assert!(err(r#"{ "files": [ { "path": "a.swift", "target-membership": [ "App/compile-sources" ] } ], "targets": [] }"#).contains("\"App/compile-sources\""));
        assert!(err(r#"{ "targets": [ { "name": "A", "dependencies": [ "B" ] } ] }"#).contains("dependency on \"B\""));
        assert!(err(r#"{ "targets": [ { "name": "A", "build-phases": [ { "kind": "copy", "bundle-base-path": "moon" } ] } ] }"#).contains("\"moon\""));
    }
}
