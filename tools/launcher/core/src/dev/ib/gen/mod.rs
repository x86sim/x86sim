//! The general compiler: any iOS / tvOS xib or storyboard whose every element and attribute it knows, compiled to the
//! objects and values Apple's ibtool 27 archives for them (learned from Apple's compiles of an app corpus).
//!
//! The byte-identical compiler (xib.rs / storyboard.rs) refuses documents outside its golden-pinned shapes; this one
//! takes over then. Values are built in any order, then each object's keys are sorted into Apple's order for its class
//! (keyorder.txt, learned from Apple's nibs) and the objects renumbered in Apple's first-reference order, so simple
//! documents still come out as Apple's bytes; what is not pinned byte for byte (constraint order inside a view,
//! ColorSync's float32 rounding of converted colors) still loads and lays out as Apple's nib does in UIKit.
//! Every attribute and element of the document must be one this compiler handles or knowingly skips (Interface
//! Builder-only state): anything else is refused, as the strict compiler does.
mod color;
pub(crate) use color::to_srgb;
mod controller;
mod layout;
mod storyboard;
mod view;

use super::nib::{Obj, Val};
use super::{Ctx, Fail, B, R};
use crate::dev::xmltree::El;
use std::cell::RefCell;
use std::collections::{HashMap, HashSet};

pub use storyboard::compile as compile_storyboard;

/// NIBArchive booleans: Apple's archives tag YES as 5 and NO as 4 (Val::False / Val::True in nib.rs's naming)
pub const YES: Val = Val::False;
pub const NO: Val = Val::True;

macro_rules! gen_refuse {
    ($($t:tt)*) => { return Err($crate::dev::ib::Fail::Refuse(format!($($t)*))) };
}
pub(crate) use gen_refuse;

/// Attributes Interface Builder keeps for its canvas only: never archived
const IB_ONLY: [&str; 13] = [
    "id",
    "userLabel",
    "misplaced",
    "ambiguous",
    "fixedFrame",
    "placeholderIntrinsicWidth",
    "placeholderIntrinsicHeight",
    "colorLabel",
    "verifyAmbiguity",
    "horizontalPositionAdjustmentForBarMetrics",
    "sceneMemberID",
    "customModuleProvider",
    "customModule",
];

/// Elements that only describe Interface Builder's canvas
const IB_ONLY_ELS: [&str; 9] = [
    "point",
    "simulatedNavigationBarMetrics",
    "simulatedStatusBarMetrics",
    "simulatedTabBarMetrics",
    "simulatedToolbarMetrics",
    "freeformSimulatedSizeMetrics",
    "simulatedScreenMetrics",
    "simulatedOrientationMetrics",
    "nil",
];

/// <document> attributes: the format, the tools, and editor settings that do not change the archive
pub const DOC_ATTRS: [&str; 12] = [
    "type",
    "version",
    "toolsVersion",
    "targetRuntime",
    "propertyAccessControl",
    "useAutolayout",
    "useTraitCollections",
    "useSafeAreas",
    "colorMatched",
    "launchScreen",
    "initialViewController",
    "systemVersion",
];

/// A connection waiting for every object to exist
pub enum Conn<'a> {
    /// a connection object made already
    Made(usize),
    /// a segue template's viewController outlet (archived after the scene's sceneViewController)
    Template(usize),
    Outlet { src: usize, el: &'a El },
    /// a segue a control triggers: a perform: action to the template's upstream placeholder
    Segue { src: usize, el: &'a El },
    Action { src: usize, el: &'a El },
    Collection { src: usize, el: &'a El },
}

/// One nib under construction
pub struct G<'a> {
    pub b: B<'a>,
    pub ctx: Ctx,
    pub path: String,
    pub doc: &'a El,
    used: RefCell<HashSet<(usize, String)>>,
    taken: RefCell<HashSet<usize>>,
    /// document id -> object
    pub ids: HashMap<String, usize>,
    /// document id -> element (for destinations outside this nib)
    pub els: HashMap<String, &'a El>,
    pub conns: Vec<Conn<'a>>,
    /// objects with accessibility, runtime attributes, trait variations: (object, element)
    pub access: Vec<(usize, &'a El)>,
    pub kv: Vec<(usize, &'a El)>,
    /// switches' document frames, archived as key-value pairs
    pub frames: Vec<(usize, [f64; 4])>,
    /// key-value pairs made already (a tvOS card's layer settings)
    pub made_kv: Vec<usize>,
    /// a storyboard controller nib's extra top-level objects
    pub extra_top: Vec<usize>,
    /// an old-form cell's constraints: keep its guides, re-home single-view constraints
    pub keep_guides: bool,
    pub rehomed: Vec<(usize, usize)>,
    /// storyboard placeholders of contained controllers (each controller has its own)
    pub child_sb: Vec<usize>,
    /// bar button items (swapped ones included)
    pub bar_items: Vec<usize>,
    /// tab bar appearances' object-list copies: (bar, copy)
    pub appearance_copies: Vec<(usize, usize)>,
    /// the IB object tree as (object, children), for UINibObjectsKey
    pub tree: Vec<(usize, Vec<usize>)>,
    pub colors: HashMap<String, usize>,
    pub fonts: HashMap<String, usize>,
    pub images: HashMap<String, usize>,
    pub empty: Option<usize>,
    pub numbers: HashMap<i64, usize>,
    pub fnumbers: HashMap<u64, usize>,
    /// constraint items to fill: (constraint, item id or the owner, owner, first item)
    pub pending: Vec<(usize, Option<String>, usize, bool)>,
    /// collection cells with an old-form content view: (cell element, content view), pinned when the cell is done
    pub old_cells: Vec<(&'a El, usize)>,
    /// constraint items that stand for another object (an old-form cell -> its content view)
    pub alias: HashMap<String, usize>,
    /// a storyboard controller's external-objects dictionaries to finish once its segue templates exist
    pub pending_ext: Vec<(usize, Vec<(String, storyboard::Up)>, &'a El)>,
    /// the empty external objects table the nib's controllers share
    pub empty_ext: Option<usize>,
    /// prototype cells' external-object dictionaries: (dictionary, [(placeholder name, destination id)])
    pub proto_ext: Vec<(usize, Vec<(String, String)>)>,
    /// the scene root view's legacy top / bottom layout guides (element, guide object once made)
    pub legacy: Vec<(&'a El, usize)>,
    /// size-class trait storages, and the shared default trait collection
    pub storages: Vec<layout::Storage>,
    pub default_traits: Option<usize>,
    /// how many times Apple's ibtool writes a constraint's size-class constants: twice, four times in a prototype
    /// cell's nib (each copy with records of its own)
    pub constant_copies: usize,
    /// a storyboard reference's navigation and tab bar items (its container's bars list them; the placeholder
    /// itself does not hold them)
    pub ref_items: HashMap<usize, Vec<(&'static str, usize)>>,
    /// a static table's data source (a top-level object of the view nib, the controller's staticDataSource)
    pub static_ds: Option<usize>,
    /// a contained controller's scene objects: top-level objects after the container
    pub extra_late: Vec<usize>,
    /// table and collection view cells (their segues are selection segues)
    pub cells: Vec<usize>,
}

impl<'a> G<'a> {
    pub fn new(ctx: &Ctx, path: &str, doc: &'a El) -> Self {
        let mut els = HashMap::new();
        for e in doc.iter() {
            if let Some(id) = e.get("id") {
                els.insert(id.to_string(), e);
            }
        }
        G {
            b: B::new(ctx),
            ctx: ctx.clone(),
            path: path.into(),
            doc,
            used: Default::default(),
            taken: Default::default(),
            ids: HashMap::new(),
            els,
            conns: vec![],
            access: vec![],
            kv: vec![],
            frames: vec![],
            made_kv: vec![],
            extra_top: vec![],
            keep_guides: false,
            rehomed: vec![],
            child_sb: vec![],
            bar_items: vec![],
            appearance_copies: vec![],
            tree: vec![],
            colors: HashMap::new(),
            fonts: HashMap::new(),
            images: HashMap::new(),
            empty: None,
            numbers: HashMap::new(),
            fnumbers: HashMap::new(),
            pending: vec![],
            pending_ext: vec![],
            empty_ext: None,
            legacy: vec![],
            proto_ext: vec![],
            old_cells: vec![],
            alias: HashMap::new(),
            storages: vec![],
            default_traits: None,
            constant_copies: 2,
            ref_items: HashMap::new(),
            static_ds: None,
            extra_late: vec![],
            cells: vec![],
        }
    }

    // ------------------------------------------------------------ the document walk's bookkeeping

    /// Marks an element as compiled
    pub fn take(&self, el: &El) {
        self.taken.borrow_mut().insert(el as *const El as usize);
    }

    /// An attribute's value, marking it as compiled
    pub fn a(&self, el: &'a El, k: &str) -> Option<&'a str> {
        let v = el.get(k);
        if v.is_some() {
            self.used.borrow_mut().insert((el as *const El as usize, k.to_string()));
        }
        v
    }

    /// Marks attributes as compiled without reading them (values that change nothing in the nib)
    pub fn skip(&self, el: &El, ks: &[&str]) {
        for k in ks {
            self.used.borrow_mut().insert((el as *const El as usize, k.to_string()));
        }
    }

    pub fn yes(&self, el: &'a El, k: &str) -> bool {
        self.a(el, k) == Some("YES")
    }

    pub fn no(&self, el: &'a El, k: &str) -> bool {
        self.a(el, k) == Some("NO")
    }

    pub fn num(&self, el: &'a El, k: &str) -> R<Option<f64>> {
        match self.a(el, k) {
            None => Ok(None),
            Some(s) => match crate::dev::py::float(s) {
                Some(v) => Ok(Some(v)),
                None => gen_refuse!("{}: <{}> {k}={s:?} is not a number", self.path, el.tag),
            },
        }
    }

    pub fn int(&self, el: &'a El, k: &str) -> R<Option<i64>> {
        Ok(self.num(el, k)?.map(|v| v as i64))
    }

    /// The child element with key=`key` (taken)
    pub fn keyed(&self, el: &'a El, tag: &str, key: &str) -> Option<&'a El> {
        let e = el.kids.iter().find(|k| k.tag == tag && k.get("key") == Some(key));
        if let Some(e) = e {
            self.take(e);
            self.a(e, "key");
        }
        e
    }

    /// Children with this tag (taken)
    pub fn kids(&self, el: &'a El, tag: &str) -> Vec<&'a El> {
        let v: Vec<&El> = el.kids.iter().filter(|k| k.tag == tag).collect();
        v.iter().for_each(|e| self.take(e));
        v
    }

    pub fn kid(&self, el: &'a El, tag: &str) -> Option<&'a El> {
        self.kids(el, tag).into_iter().next()
    }

    /// Refuses anything in `root`'s subtree no handler took
    pub fn check(&self, root: &El, skip: &dyn Fn(&El) -> bool) -> R<()> {
        let (used, taken) = (self.used.borrow(), self.taken.borrow());
        fn walk(g: &G, e: &El, used: &HashSet<(usize, String)>, taken: &HashSet<usize>, skip: &dyn Fn(&El) -> bool) -> R<()> {
            // canvas-only state: a cell's design size and frame inset, empty animation lists
            let canvas = matches!((e.tag.as_str(), e.get("key")), ("size", Some("customSize")) | ("frame", Some("frameInset"))) || e.tag == "animations" && e.kids.is_empty();
            if skip(e) || canvas || IB_ONLY_ELS.contains(&e.tag.as_str()) {
                return Ok(());
            }
            let p = e as *const El as usize;
            if !taken.contains(&p) {
                gen_refuse!("{}: <{}> {}isn't something x86Sim's ibtool compiles yet", g.path, e.tag, e.get("key").map(|k| format!("key={k:?} ")).unwrap_or_default());
            }
            for (k, v) in &e.attrs {
                if !IB_ONLY.contains(&k.as_str()) && !used.contains(&(p, k.clone())) {
                    gen_refuse!("{}: <{}> {k}={v:?} isn't something x86Sim's ibtool compiles yet", g.path, e.tag);
                }
            }
            for k in &e.kids {
                walk(g, k, used, taken, skip)?;
            }
            Ok(())
        }
        walk(self, root, &used, &taken, skip)
    }

    // ------------------------------------------------------------ objects

    pub fn obj(&mut self, cls: &'static str) -> usize {
        self.b.new_obj(cls)
    }

    pub fn set(&mut self, o: usize, k: &str, v: Val) {
        self.b.add(o, k, v);
    }

    pub fn flag(&mut self, o: usize, k: &str, v: bool) {
        self.b.add(o, k, if v { YES } else { NO });
    }

    pub fn r(&mut self, o: usize, k: &str, t: usize) {
        self.b.add_ref(o, k, t);
    }

    pub fn nil(&mut self, o: usize, k: &str) {
        // tvOS archives have no large content viewer state
        if k == "UIViewLargeContentStoredProperties" && self.tv() {
            return;
        }
        self.b.add_nil(o, k);
    }

    pub fn tv(&self) -> bool {
        self.doc.get("targetRuntime") == Some("AppleTV")
    }

    /// The smallest integer tag that holds `v` (Apple's encoder does the same)
    pub fn int_val(v: i64) -> Val {
        // negative numbers take eight bytes
        if v < 0 {
            Val::I64(v)
        } else if (-128..128).contains(&v) {
            Val::I8(v)
        } else if (-32768..32768).contains(&v) {
            Val::I16(v)
        } else if (i32::MIN as i64..=i32::MAX as i64).contains(&v) {
            Val::I32(v)
        } else {
            Val::I64(v)
        }
    }

    pub fn i(&mut self, o: usize, k: &str, v: i64) {
        self.b.add(o, k, Self::int_val(v));
    }

    pub fn f32(&mut self, o: usize, k: &str, v: f64) {
        self.b.add_f32(o, k, v);
    }

    pub fn f64(&mut self, o: usize, k: &str, v: f64) {
        self.b.add_f64(o, k, v);
    }

    pub fn geom(&mut self, o: usize, k: &str, v: &[f64]) {
        self.b.add_geom(o, k, v);
    }

    pub fn s(&mut self, o: usize, k: &str, text: &str) {
        self.b.add_str(o, k, text);
    }

    pub fn string(&mut self, text: &str) -> usize {
        self.b.string(text)
    }

    pub fn array(&mut self, cls: &'static str, items: &[usize]) -> usize {
        self.b.array(cls, items)
    }

    /// A dictionary: NSInlinedValue, then key, value, key, value
    pub fn dict(&mut self, cls: &'static str, pairs: &[(usize, usize)]) -> usize {
        let d = self.obj(cls);
        self.b.add_bool(d, "NSInlinedValue", false);
        for &(k, v) in pairs {
            self.r(d, "UINibEncoderEmptyKey", k);
            self.r(d, "UINibEncoderEmptyKey", v);
        }
        d
    }

    /// An integer NSNumber, pooled (Apple shares equal numbers across a nib, by value: 0 and 0.0 are one)
    pub fn number_i(&mut self, v: i64) -> usize {
        if let Some(&n) = self.numbers.get(&v).or_else(|| self.fnumbers.get(&(v as f64).to_bits())) {
            return n;
        }
        let n = self.obj("NSNumber");
        self.i(n, "NS.intval", v);
        self.numbers.insert(v, n);
        n
    }

    pub fn number_f(&mut self, v: f64) -> usize {
        let int = (v.fract() == 0.0 && v.abs() < 9.0e15).then(|| self.numbers.get(&(v as i64))).flatten();
        if let Some(&n) = self.fnumbers.get(&v.to_bits()).or(int) {
            return n;
        }
        let n = self.obj("NSNumber");
        self.f64(n, "NS.dblval", v);
        self.fnumbers.insert(v.to_bits(), n);
        n
    }

    /// The nib's shared empty NSArray
    pub fn empty(&mut self) -> usize {
        if let Some(e) = self.empty {
            return e;
        }
        let e = self.array("NSArray", &[]);
        self.empty = Some(e);
        e
    }

    pub fn proxy(&mut self, ident: &str) -> usize {
        self.b.proxy(ident)
    }

    /// A placeholder's or a custom class's swapper: the runtime class (module-mangled) and the class it stands in for
    pub fn class_of(&self, el: &'a El, base: &'static str) -> Option<String> {
        self.a(el, "customClass");
        super::swift_class(&self.ctx, el).filter(|c| c != base)
    }

    // ------------------------------------------------------------ the nib's root

    /// The root keys: top-level objects, the object list, connections, and the trailing lists
    pub fn root(&mut self, top: &[usize], objects: Vec<usize>, conns: Vec<usize>, access: Vec<usize>, traits: Vec<usize>, kv: Vec<usize>) -> R<usize> {
        let root = 0;
        let t = self.array("NSArray", top);
        self.r(root, "UINibTopLevelObjectsKey", t);
        let o = self.array("NSArray", &objects);
        self.r(root, "UINibObjectsKey", o);
        // no connections: the empty list the trailing keys share
        let c = if conns.is_empty() { self.empty() } else { self.array("NSArray", &conns) };
        self.r(root, "UINibConnectionsKey", c);
        let e = self.empty();
        self.r(root, "UINibVisibleWindowsKey", e);
        let a = if access.is_empty() { e } else { self.array("NSArray", &access) };
        self.r(root, "UINibAccessibilityConfigurationsKey", a);
        let tr = if traits.is_empty() { e } else { self.array("NSArray", &traits) };
        self.r(root, "UINibTraitStorageListsKey", tr);
        let k = if kv.is_empty() { e } else { self.array("NSArray", &kv) };
        self.r(root, "UINibKeyValuePairsKey", k);
        self.i(root, "IBUINibLNEVersionKey", 1);
        Ok(root)
    }

    /// The objects in Interface Builder's tree order: each level of the hierarchy after the one above it
    pub fn object_list(&self, top: &[usize]) -> Vec<usize> {
        let kids: HashMap<usize, &Vec<usize>> = self.tree.iter().map(|(o, k)| (*o, k)).collect();
        let mut out: Vec<usize> = vec![];
        let mut level: Vec<usize> = top.to_vec();
        let mut seen = HashSet::new();
        while !level.is_empty() {
            let mut next = vec![];
            for o in level {
                if seen.insert(o) {
                    out.push(o);
                    if let Some(k) = kids.get(&o) {
                        next.extend(k.iter().copied());
                    }
                }
            }
            level = next;
        }
        out
    }

    /// Marks what another nib's compile of the same document used
    pub fn absorb(&mut self, o: &G) {
        self.used.borrow_mut().extend(o.used.borrow().iter().cloned());
        self.taken.borrow_mut().extend(o.taken.borrow().iter().copied());
    }

    /// A user-visible string: an NSLocalizableString (keyed for .strings) when the storyboard compiles into an .lproj
    pub fn text(&mut self, text: &str, key: &str) -> usize {
        if self.ctx.localize && !text.is_empty() {
            let o = self.obj("NSLocalizableString");
            self.set(o, "NS.bytes", Val::Data(text.as_bytes().to_vec()));
            self.s(o, "NSKey", key);
            self.s(o, "NSDev", text);
            return o;
        }
        self.string(text)
    }

    /// The archive, keeping this builder for the document check
    pub fn finish_keep(&mut self) -> R<Vec<u8>> {
        let objs = std::mem::take(&mut self.b.objs);
        let (objs, _) = order(objs);
        super::nib::finalize(&objs, b"LNE\0").map_err(Fail::Crash)
    }

    /// The archive: keys sorted into Apple's order per class, objects renumbered in first-reference order
    pub fn finish(self) -> R<Vec<u8>> {
        let (objs, new_of) = order(self.b.objs);
        // a debugging aid: which document element each archived object came from
        if let Some(p) = std::env::var_os("X86SIM_IBTOOL_IDMAP") {
            let mut lines: Vec<String> = self.ids.iter().map(|(id, &o)| format!("{} {id}", new_of[o])).collect();
            lines.sort();
            let _ = std::fs::write(p, lines.join("\n"));
        }
        super::nib::finalize(&objs, b"LNE\0").map_err(Fail::Crash)
    }
}

// ---------------------------------------------------------------- Apple's key and object order

/// Per-class key order learned from Apple's archives (a class swapper sorts as the class it stands in for)
const KEY_ORDER: &str = include_str!("keyorder.txt");

fn key_tables() -> &'static (HashMap<&'static str, HashMap<&'static str, usize>>, HashMap<&'static str, usize>) {
    static T: std::sync::OnceLock<(HashMap<&str, HashMap<&str, usize>>, HashMap<&str, usize>)> = std::sync::OnceLock::new();
    T.get_or_init(|| {
        let mut per = HashMap::new();
        let mut global: HashMap<&str, usize> = HashMap::new();
        for line in KEY_ORDER.lines().filter(|l| !l.is_empty() && !l.starts_with('#')) {
            let (cls, keys) = line.split_once(' ').unwrap_or((line, ""));
            let m: HashMap<&str, usize> = keys.split(',').enumerate().map(|(i, k)| (k, i)).collect();
            if cls == "*" {
                global = m;
            } else {
                per.insert(cls, m);
            }
        }
        (per, global)
    })
}

/// Sorts each object's keys (array items keep their order) and renumbers the objects depth-first from the root
pub fn order(mut objs: Vec<Obj>) -> (Vec<Obj>, Vec<usize>) {
    let (per, global) = key_tables();
    let name_of = |objs: &Vec<Obj>, v: &Val| -> Option<String> {
        if let Val::Ref(r) = v {
            if let Some((_, Val::Data(d))) = objs[*r].values.first() {
                return Some(String::from_utf8_lossy(d).into_owned());
            }
        }
        None
    };
    for i in 0..objs.len() {
        let mut cls = objs[i].cls.to_string();
        if cls == "UIClassSwapper" {
            if let Some((_, v)) = objs[i].values.iter().find(|(k, _)| k == "UIOriginalClassName") {
                cls = name_of(&objs, v).unwrap_or(cls);
            }
        }
        let table = per.get(cls.as_str());
        let o = &mut objs[i];
        if o.values.iter().any(|(k, _)| k == "UINibEncoderEmptyKey" || k.starts_with("NS.object.")) {
            continue;
        }
        let tail = |k: &str| match k {
            "UIClassName" => Some(1_000_000),
            "UIOriginalClassName" => Some(1_000_001),
            _ => None,
        };
        let rank = |k: &str| -> (usize, usize) {
            if let Some(t) = tail(k) {
                return (t, 0);
            }
            match table.and_then(|t| t.get(k)) {
                Some(&p) => (p * 1000, 0),
                None => {
                    // a key this class was never seen with: after the class key that precedes it globally
                    let g = global.get(k).copied().unwrap_or(usize::MAX / 4);
                    let before = table.and_then(|t| t.iter().filter(|(kk, _)| global.get(*kk).is_some_and(|&x| x < g)).map(|(_, &p)| p).max());
                    (before.map_or(0, |p| p * 1000 + 500), g)
                }
            }
        };
        // UIKit encodes a cell's blue or gray selection style before its accessory type, none after it
        let before_accessory = |k: &str, v: &Val| k == "UISelectionStyle" && !matches!(v, Val::I8(0));
        let accessory = table.and_then(|t| t.get("UIAccessoryType")).copied();
        o.values.sort_by_key(|(k, v)| match accessory {
            Some(p) if before_accessory(k, v) => (p * 1000 - 1, 0),
            _ => rank(k),
        });
    }
    // renumber: depth-first from the root, each object at its first reference (a navigation item's bar where its
    // controller encodes it, as keyorder.rs's first-use walk)
    let mut new_of = vec![usize::MAX; objs.len()];
    let mut order = vec![];
    fn visit(o: usize, objs: &[Obj], new_of: &mut Vec<usize>, order: &mut Vec<usize>) {
        if new_of[o] != usize::MAX {
            return;
        }
        new_of[o] = order.len();
        order.push(o);
        for (_, v) in &objs[o].values {
            if let Val::Ref(r) = v {
                if objs[o].cls == "UINavigationItem" && objs[*r].cls == "UINavigationBar" {
                    continue;
                }
                visit(*r, objs, new_of, order);
            }
        }
    }
    visit(0, &objs, &mut new_of, &mut order);
    for o in 0..objs.len() {
        visit(o, &objs, &mut new_of, &mut order);
    }
    let out = order
        .iter()
        .map(|&o| {
            let mut ob = objs[o].clone();
            for (_, v) in &mut ob.values {
                if let Val::Ref(r) = v {
                    *r = new_of[*r];
                }
            }
            ob
        })
        .collect();
    (out, new_of)
}

// ---------------------------------------------------------------- xibs

/// One xib's nib
pub fn compile_xib(ctx: &Ctx, doc: &El, path: &str) -> R<Vec<u8>> {
    if !matches!(doc.get("targetRuntime"), Some("iOS.CocoaTouch" | "iOS.CocoaTouch.iPad" | "AppleTV")) {
        gen_refuse!("{path}: targetRuntime {:?} is not iOS or tvOS", doc.get("targetRuntime").unwrap_or(""));
    }
    let Some(objects) = doc.find("objects") else { gen_refuse!("{path}: no <objects>") };
    let mut g = G::new(ctx, path, doc);
    g.take(doc);
    g.skip(doc, &DOC_ATTRS);
    g.take(objects);
    let root = g.obj("NSObject");
    debug_assert_eq!(root, 0);
    let mut top = vec![];
    for el in &objects.kids {
        let o = if el.tag == "placeholder" {
            g.take(el);
            let Some(ident) = g.a(el, "placeholderIdentifier") else { gen_refuse!("{path}: placeholder without an identifier") };
            g.a(el, "customClass");
            let p = g.proxy(ident);
            if let Some(id) = el.get("id") {
                g.ids.insert(id.into(), p);
            }
            g.connections(el, p);
            p
        } else if el.tag == "view" && !el.kids.iter().any(|k| k.tag == "freeformSimulatedSizeMetrics") {
            // a plain top-level view without a free-form size takes the device's
            view::view(&mut g, el, storyboard::device_size(doc))?
        } else {
            view::object(&mut g, el)?
        };
        top.push(o);
    }
    g.resolve_items()?;
    let objects_list = g.object_list(&top);
    let conns = g.resolve_connections()?;
    let access = view::accessibility(&mut g)?;
    let kv = view::runtime_attributes(&mut g)?;
    let traits = layout::trait_storage(&mut g)?;
    g.root(&top, objects_list, conns, access, traits, kv)?;
    g.check(doc, &|e| matches!(e.tag.as_str(), "device" | "dependencies" | "resources" | "accessibilityOverrides"))?;
    g.finish()
}

// ---------------------------------------------------------------- connections

const EVENTS: [(&str, i64); 17] = [
    ("touchDown", 1),
    ("touchDownRepeat", 2),
    ("touchDragInside", 4),
    ("touchDragOutside", 8),
    ("touchDragEnter", 16),
    ("touchDragExit", 32),
    ("touchUpInside", 64),
    ("touchUpOutside", 128),
    ("touchCancel", 256),
    ("valueChanged", 4096),
    ("primaryActionTriggered", 8192),
    ("menuActionTriggered", 16384),
    ("editingDidBegin", 65536),
    ("editingChanged", 131072),
    ("editingDidEnd", 262144),
    ("editingDidEndOnExit", 524288),
    ("allTouchEvents", 4095),
];

impl<'a> G<'a> {
    /// Queues an element's <connections> (outlets, actions, outlet collections; segues belong to storyboards)
    pub fn connections(&mut self, el: &'a El, src: usize) {
        let Some(c) = self.kid(el, "connections") else { return };
        let start = self.conns.len();
        for k in &c.kids {
            match k.tag.as_str() {
                "outlet" => self.conns.push(Conn::Outlet { src, el: k }),
                "action" => self.conns.push(Conn::Action { src, el: k }),
                "outletCollection" => self.conns.push(Conn::Collection { src, el: k }),
                // a relationship belongs to its controller; other segues a control triggers
                "segue" if k.get("kind") != Some("relationship") => self.conns.push(Conn::Segue { src, el: k }),
                _ => continue,
            }
            self.take(k);
        }
        // a control's actions in event order (touch down before touch up inside before value changed)
        let mask = |c: &Conn| match c {
            Conn::Action { el, .. } => el.get("eventType").and_then(|e| EVENTS.iter().find(|(n, _)| *n == e)).map_or(0, |(_, m)| *m),
            _ => 0,
        };
        let slots: Vec<usize> = (start..self.conns.len()).filter(|&i| matches!(self.conns[i], Conn::Action { .. })).collect();
        let mut acts: Vec<Conn<'a>> = slots.iter().map(|&i| std::mem::replace(&mut self.conns[i], Conn::Made(0))).collect();
        acts.sort_by_key(|c| mask(c));
        for (i, a) in slots.into_iter().zip(acts) {
            self.conns[i] = a;
        }
    }

    fn dest(&self, el: &'a El) -> R<usize> {
        let Some(d) = self.a(el, "destination") else { gen_refuse!("{}: <{}> without a destination", self.path, el.tag) };
        match self.ids.get(d) {
            Some(&o) => Ok(o),
            None => gen_refuse!("{}: <{}> destination {d:?} is not in this nib", self.path, el.tag),
        }
    }

    /// The connection objects, in document order; an outlet collection is one connection to all its destinations
    pub fn resolve_connections(&mut self) -> R<Vec<usize>> {
        let mut out = vec![];
        let mut groups: Vec<((usize, String), usize)> = vec![];
        for c in std::mem::take(&mut self.conns) {
            if let Conn::Collection { src, el } = c {
                let label = self.a(el, "property").unwrap_or("").to_string();
                let dst = self.dest(el)?;
                self.a(el, "collectionClass");
                self.a(el, "appends");
                if let Some((_, arr)) = groups.iter().find(|(k, _)| *k == (src, label.clone())) {
                    let arr = *arr;
                    self.b.push(arr, dst);
                    continue;
                }
                let o = self.obj("UIRuntimeOutletCollectionConnection");
                self.s(o, "UILabel", &label);
                self.r(o, "UISource", src);
                let arr = self.array("NSMutableArray", &[dst]);
                self.r(o, "UIDestination", arr);
                let cc = self.a(el, "collectionClass").unwrap_or("NSArray").to_string();
                self.s(o, "runtimeCollectionClassName", &cc);
                // appends="YES": the outlet's own collection (a view's gestureRecognizers) gets these added
                let appends = self.yes(el, "appends");
                self.flag(o, "addsContentToExistingCollection", appends);
                groups.push(((src, label), arr));
                out.push(o);
                continue;
            }
            out.push(self.connection(&c)?);
        }
        Ok(out)
    }

    pub fn connection(&mut self, c: &Conn<'a>) -> R<usize> {
        Ok(match *c {
            Conn::Made(o) | Conn::Template(o) => o,
            Conn::Segue { src, el } => {
                let id = el.get("id").unwrap_or("");
                let Some(&dst) = self.ids.get(id) else { gen_refuse!("{}: a segue outside a storyboard isn't something x86Sim's ibtool compiles yet", self.path) };
                self.skip(el, &["destination", "kind", "identifier", "id", "customClass", "modalPresentationStyle", "animates"]);
                // an embed segue: its template learns the container view
                if el.get("kind") == Some("embed") {
                    return Ok(self.outlet("containerView", dst, src));
                }
                // a cell's segue: performed when the cell is selected
                if self.cells.contains(&src) {
                    return Ok(self.outlet("selectionSegueTemplate", src, dst));
                }
                let o = self.obj("UIRuntimeEventConnection");
                self.s(o, "UILabel", "perform:");
                self.r(o, "UISource", src);
                self.r(o, "UIDestination", dst);
                // controls trigger on touch up inside; cells and bar items have no event mask
                if !matches!(self.b.cls(src), "UITableViewCell" | "UICollectionViewCell" | "UIBarButtonItem") && !self.bar_items.contains(&src) {
                    self.i(o, "UIEventMask", 64);
                }
                o
            }
            Conn::Outlet { src, el } => {
                let dst = self.dest(el)?;
                let label = self.a(el, "property").unwrap_or("");
                self.outlet(label, src, dst)
            }
            Conn::Collection { src, el } => {
                let dst = self.dest(el)?;
                let o = self.obj("UIRuntimeOutletCollectionConnection");
                let label = self.a(el, "property").unwrap_or("");
                self.s(o, "UILabel", label);
                self.r(o, "UISource", src);
                self.r(o, "UIDestination", dst);
                let cc = self.a(el, "collectionClass").unwrap_or("NSArray");
                let cc = if cc == "NSMutableArray" { "NSArray" } else { cc };
                self.a(el, "appends");
                self.s(o, "runtimeCollectionClassName", cc);
                self.flag(o, "addsContentToExistingCollection", true);
                o
            }
            Conn::Action { src, el } => {
                let dst = self.dest(el)?;
                let o = self.obj("UIRuntimeEventConnection");
                let sel = self.a(el, "selector").unwrap_or("");
                self.s(o, "UILabel", sel);
                self.r(o, "UISource", src);
                self.r(o, "UIDestination", dst);
                if let Some(ev) = self.a(el, "eventType") {
                    let Some(&(_, m)) = EVENTS.iter().find(|(n, _)| *n == ev) else { gen_refuse!("{}: action eventType {ev:?} isn't something x86Sim's ibtool compiles yet", self.path) };
                    self.i(o, "UIEventMask", m);
                }
                o
            }
        })
    }

    pub fn outlet(&mut self, label: &str, src: usize, dst: usize) -> usize {
        let o = self.obj("UIRuntimeOutletConnection");
        self.s(o, "UILabel", label);
        self.r(o, "UISource", src);
        self.r(o, "UIDestination", dst);
        o
    }
}
