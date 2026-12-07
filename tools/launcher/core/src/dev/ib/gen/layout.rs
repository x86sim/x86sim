//! Auto Layout: constraints, layout guides, and size-class variations
use super::{gen_refuse, Val, G, NO, R, YES};
use crate::dev::ib::xib::{layout_attr, num, ATTRIBUTES};
use crate::dev::xmltree::El;

const RELATIONS: [(&str, i64); 3] = [("lessThanOrEqual", -1), ("equal", 0), ("greaterThanOrEqual", 1)];

/// The layout guide stand-in an object list holds for a view's safe area guide
pub fn guide_stand_in(g: &mut G) -> usize {
    let ph = g.obj("UILayoutGuide");
    g.nil(ph, "UILayoutGuideOwningView");
    g.s(ph, "UILayoutGuideIdentifier", "");
    g.set(ph, "UILayoutGuideOwningViewIsLocked", NO);
    g.set(ph, "UILayoutGuideShouldBeArchived", NO);
    g.set(ph, "UILayoutGuideAllowsNegativeDimensions", NO);
    ph
}

/// A view's <constraints> and <viewLayoutGuide>s: (constraint objects, guide objects for the object list)
pub fn view_constraints<'a>(g: &mut G<'a>, el: &'a El, o: usize, first: &[usize]) -> R<(Vec<usize>, Vec<usize>)> {
    let mut list_guides = vec![];
    let mut guides = vec![];
    for lg in el.kids.iter().filter(|k| k.tag == "viewLayoutGuide") {
        g.take(lg);
        let key = g.a(lg, "key").unwrap_or("");
        // a view archives the guides constraints use (a scroll view's own guides belong to it)
        let used = lg.get("id").is_some_and(|id| g.doc.iter().iter().any(|c| c.tag == "constraint" && (c.get("firstItem") == Some(id) || c.get("secondItem") == Some(id))));
        if used || g.keep_guides {
            let gd = match key {
                "safeArea" => safe_area(g, o),
                "contentLayoutGuide" | "frameLayoutGuide" => scroll_guide(g, o, key),
                "layoutMarginsGuide" => margins_guide(g, o),
                _ => gen_refuse!("{}: <viewLayoutGuide key={key:?}> isn't something x86Sim's ibtool compiles yet", g.path),
            };
            if let Some(id) = lg.get("id") {
                g.ids.insert(id.into(), gd);
            }
            if key != "contentLayoutGuide" && key != "frameLayoutGuide" {
                guides.push(gd);
            }
        } else if !matches!(key, "safeArea" | "contentLayoutGuide" | "frameLayoutGuide" | "layoutMarginsGuide") {
            gen_refuse!("{}: <viewLayoutGuide key={key:?}> isn't something x86Sim's ibtool compiles yet", g.path);
        }
        // the object list holds a stand-in for the safe area guide, not the guide itself
        list_guides.push(guide_stand_in(g));
    }
    // a collection's header or footer view in a document with safe areas has a safe area guide Interface Builder
    // does not write
    if el.tag == "collectionReusableView" && g.doc.get("useSafeAreas") == Some("YES") && !el.kids.iter().any(|k| k.tag == "viewLayoutGuide" && k.get("key") == Some("safeArea")) {
        list_guides.insert(0, guide_stand_in(g));
    }
    if !guides.is_empty() {
        let a = g.array("NSMutableArray", &guides);
        g.r(o, "UIViewLayoutGuides", a);
    }
    let mut cons = vec![];
    let has = el.kids.iter().any(|k| k.tag == "constraints") || !first.is_empty();
    if let Some(cs) = g.kid(el, "constraints") {
        // Apple's order where the byte-identical compiler knows it, else the document's
        let els: Vec<&El> = cs.kids.iter().collect();
        if let Some(c) = els.iter().find(|c| c.tag != "constraint") {
            gen_refuse!("{}: <{}> in <constraints> isn't something x86Sim's ibtool compiles yet", g.path, c.tag);
        }
        // (an old-form cell's subviews are its unnamed content view's: ordered as the cell's own)
        let ordered = match el.kids.iter().find(|k| k.get("key") == Some("contentView") && !k.has("id")).and_then(|cv| cv.find("subviews")) {
            Some(subs) => {
                let mut tmp = el.clone();
                tmp.kids.push(subs.clone());
                let at = |c: &El| els.iter().position(|e| std::ptr::eq(*e, c));
                let idx: Option<Vec<usize>> = crate::dev::ib::xib::constraint_order(&tmp, els.clone(), &g.path).ok().map(|o| o.into_iter().filter_map(at).collect());
                idx.map(|ix| ix.into_iter().map(|i| els[i]).collect()).unwrap_or(els)
            }
            None => crate::dev::ib::xib::constraint_order(el, els.clone(), &g.path).unwrap_or(els),
        };
        for c in ordered {
            // placeholder constraints are Interface Builder's alone: not archived
            if c.get("placeholder") == Some("YES") {
                for e in c.iter() {
                    g.take(e);
                    g.skip(e, &e.attrs.iter().map(|(k, _)| k.as_str()).collect::<Vec<_>>());
                }
                continue;
            }
            // (an old-form cell's) constraint on one subview alone belongs to that subview
            let solo = g.keep_guides && c.get("firstItem").is_some_and(|f| c.get("secondItem").is_none_or(|s| s == f) && g.ids.contains_key(f));
            if solo {
                let v = g.ids[c.get("firstItem").unwrap()];
                let k = constraint(g, c, v)?;
                g.rehomed.push((v, k));
                continue;
            }
            cons.push(constraint(g, c, o)?);
        }
        for (v, k) in std::mem::take(&mut g.rehomed) {
            if let Some(t) = g.tree.iter_mut().find(|(o, _)| *o == v) {
                t.1.insert(0, k);
            }
            let existing = g.b.objs[v].values.iter().find(|(kk, _)| kk == "UIViewAutolayoutConstraints").map(|(_, x)| x.clone());
            match existing {
                Some(Val::Ref(arr)) => g.b.push(arr, k),
                _ => {
                    let a = g.array("NSMutableArray", &[k]);
                    g.r(v, "UIViewAutolayoutConstraints", a);
                }
            }
        }
    }
    let excluded = constraint_masks(g, el, o, &cons)?;
    if has {
        let all: Vec<usize> = first.iter().copied().chain(cons.iter().copied()).filter(|c| !excluded.contains(c)).collect();
        let a = g.array("NSMutableArray", &all);
        g.r(o, "UIViewAutolayoutConstraints", a);
    }
    Ok((cons, list_guides))
}

fn system_constraint(g: &mut G, first: usize, second: usize, attr: i64, ident: &str) -> usize {
    let c = g.obj("NSLayoutConstraint");
    g.r(c, "NSFirstItem", first);
    g.i(c, "NSFirstAttributeV2", attr);
    g.i(c, "NSFirstAttribute", attr);
    g.r(c, "NSSecondItem", second);
    g.i(c, "NSSecondAttributeV2", attr);
    g.i(c, "NSSecondAttribute", attr);
    g.set(c, "NSShouldBeArchived", NO);
    g.s(c, "NSLayoutIdentifier", ident);
    c
}

fn guide(g: &mut G, owner: usize, ident: &str) -> usize {
    let gd = g.obj("UILayoutGuide");
    g.r(gd, "UILayoutGuideOwningView", owner);
    g.s(gd, "UILayoutGuideIdentifier", ident);
    g.set(gd, "UILayoutGuideOwningViewIsLocked", YES);
    g.set(gd, "UILayoutGuideShouldBeArchived", YES);
    g.set(gd, "UILayoutGuideAllowsNegativeDimensions", YES);
    gd
}

/// The safe area guide: four system constraints (top / left / bottom / right)
fn safe_area(g: &mut G, owner: usize) -> usize {
    let gd = guide(g, owner, "UIViewSafeAreaLayoutGuide");
    let mut cs = vec![];
    for (ident, flip) in [("top", false), ("left", false), ("bottom", true), ("right", true)] {
        let n = num(ATTRIBUTES, ident).unwrap();
        let (f, s) = if flip { (owner, gd) } else { (gd, owner) };
        cs.push(system_constraint(g, f, s, n, &format!("UIViewSafeAreaLayoutGuide-{ident}")));
    }
    let a = g.array("NSArray", &cs);
    g.r(gd, "UILayoutGuideSystemConstraints", a);
    gd
}

fn margins_guide(g: &mut G, owner: usize) -> usize {
    let gd = guide(g, owner, "UIViewLayoutMarginsGuide");
    let a = g.array("NSArray", &[]);
    g.r(gd, "UILayoutGuideSystemConstraints", a);
    gd
}

/// A scroll view's content or frame guide; the content guide's origin is pinned to the scroll view's by two system
/// constraints (minX, minY)
fn scroll_guide(g: &mut G, owner: usize, key: &str) -> usize {
    let content = key == "contentLayoutGuide";
    let ident = if content { "UIScrollView-contentLayoutGuide" } else { "UIScrollView-frameLayoutGuide" };
    let gd = g.obj("_UIScrollViewLayoutGuide");
    g.r(gd, "UILayoutGuideOwningView", owner);
    g.s(gd, "UILayoutGuideIdentifier", ident);
    g.set(gd, "UILayoutGuideOwningViewIsLocked", YES);
    g.set(gd, "UILayoutGuideShouldBeArchived", NO);
    g.set(gd, "UILayoutGuideAllowsNegativeDimensions", NO);
    let cs: Vec<usize> = if content { [(1, "minX"), (3, "minY")].iter().map(|&(a, n)| system_constraint(g, gd, owner, a, &format!("{ident}-{n}"))).collect() } else { vec![] };
    let a = g.array("NSArray", &cs);
    g.r(gd, "UILayoutGuideSystemConstraints", a);
    gd
}

/// The document id of an object this nib made
fn owner_id<'b>(g: &'b G, o: usize) -> &'b str {
    g.ids.iter().find(|(_, &v)| v == o).map(|(k, _)| k.as_str()).unwrap_or("")
}

/// One <constraint> owned by `owner`; its items are resolved when the nib's objects all exist
fn constraint<'a>(g: &mut G<'a>, el: &'a El, owner: usize) -> R<usize> {
    g.take(el);
    let c = g.obj("NSLayoutConstraint");
    if let Some(id) = el.get("id") {
        g.ids.insert(id.into(), c);
    }
    let Some(fa) = g.a(el, "firstAttribute") else { gen_refuse!("{}: <constraint> without firstAttribute", g.path) };
    let first = g.a(el, "firstItem").map(String::from);
    g.pending.push((c, first, owner, true));
    let Some((v2, v1)) = layout_attr(fa) else { gen_refuse!("{}: <constraint> attribute {fa}", g.path) };
    g.i(c, "NSFirstAttributeV2", v2);
    g.i(c, "NSFirstAttribute", v1);
    if let Some(r) = g.enum_attr(el, "relation", &RELATIONS)? {
        if r != 0 {
            g.i(c, "NSRelation", r);
        }
    }
    let sa = g.a(el, "secondAttribute");
    if let Some(m) = g.a(el, "multiplier") {
        let v = match m.split_once(':').or_else(|| m.split_once('/')) {
            Some((a, b)) => crate::dev::py::float(a).unwrap_or(1.0) / crate::dev::py::float(b).unwrap_or(1.0),
            None => crate::dev::py::float(m).unwrap_or(1.0),
        };
        if crate::dev::py::f32_of(v) != 1.0 {
            g.f64(c, "NSMultiplier", crate::dev::py::f32_of(v));
        }
    }
    if let Some(second) = g.a(el, "secondItem") {
        g.pending.push((c, Some(second.to_string()), owner, false));
        let Some(sa) = sa else { gen_refuse!("{}: <constraint> secondItem without secondAttribute", g.path) };
        let Some((v2, v1)) = layout_attr(sa) else { gen_refuse!("{}: <constraint> attribute {sa}", g.path) };
        g.i(c, "NSSecondAttributeV2", v2);
        g.i(c, "NSSecondAttribute", v1);
    } else if sa.is_some() {
        // a second attribute with the owner as its item
        g.pending.push((c, None, owner, false));
        let sa = sa.unwrap();
        let Some((v2, v1)) = layout_attr(sa) else { gen_refuse!("{}: <constraint> attribute {sa}", g.path) };
        g.i(c, "NSSecondAttributeV2", v2);
        g.i(c, "NSSecondAttribute", v1);
    }
    // the margin's size at design time: the content view of a prototype cell in a table view that is a controller's
    // root view has 16 pt margins (the root view's), other views (a xib's top-level cell's, a cell in a table inside
    // another view, a static table's cell) 8
    let top_cells: Vec<&str> = g.doc.find("objects").map_or(vec![], |o| o.kids.iter().filter_map(|k| k.get("id")).collect());
    let margin_of = |id: Option<&str>| {
        let item = id.and_then(|i| g.els.get(i).copied());
        let item = match id {
            None | Some("") => g.els.get(owner_id(g, owner)).copied(),
            _ => item,
        };
        let root_table = |cell: &str| g.doc.iter().into_iter().any(|t| t.tag == "tableView" && t.get("key") == Some("view") && t.get("dataMode") != Some("static") && t.iter().iter().any(|e| e.get("id") == Some(cell)));
        if item.is_some_and(|e| e.tag == "tableViewCellContentView" && e.get("tableViewCell").is_some_and(|c| !top_cells.contains(&c) && root_table(c))) {
            16.0
        } else {
            8.0
        }
    };
    let (m1, m2) = (margin_of(el.get("firstItem")), margin_of(el.get("secondItem")));
    let off = |a: Option<&str>, m: f64| match a {
        Some("leadingMargin" | "leftMargin" | "topMargin") => m,
        Some("bottomMargin" | "trailingMargin" | "rightMargin") => -m,
        _ => 0.0,
    };
    let (fo, so) = (off(Some(fa), m1), off(sa, m2));
    let margin = fo != 0.0 || so != 0.0;
    let legacy = so - fo;
    // size-class constants: the one of the canvas device's size classes is the constraint's
    let mut vars = vec![];
    for v in el.kids.iter().filter(|k| k.tag == "variation") {
        g.take(v);
        vars.push((g.a(v, "key").unwrap_or(""), g.num(v, "constant")?.unwrap_or(0.0)));
    }
    let active = device_classes(g.doc).and_then(|(w, h)| {
        let fits = |key: &str| key.split('-').all(|p| p == format!("widthClass={w}") || p == format!("heightClass={h}"));
        vars.iter().filter(|(k, _)| fits(k)).max_by_key(|(k, _)| k.split('-').count()).map(|(_, v)| *v)
    });
    if g.yes(el, "symbolic") {
        g.s(c, "NSSymbolicConstant", "NSSpace");
        g.a(el, "constant");
    } else if let Some(k) = active.or(g.num(el, "constant")?) {
        g.f64(c, "NSConstantV2", k);
        g.f64(c, "NSConstant", if margin { k + legacy } else { k });
    } else if margin && legacy != 0.0 {
        g.f64(c, "NSConstant", legacy);
    }
    g.set(c, "NSShouldBeArchived", YES);
    if let Some(p) = g.num(el, "priority")? {
        if p != 1000.0 {
            g.i(c, "NSPriority", p as i64);
        }
    }
    if let Some(ident) = g.a(el, "identifier") {
        g.s(c, "NSLayoutIdentifier", ident);
    }
    // and an attribute trait storage on encodedConstant, the document's constant last (Apple writes it more than once)
    if !vars.is_empty() {
        let base = g.num(el, "constant")?.unwrap_or(0.0);
        for _ in 0..g.constant_copies {
            let mut recs = vec![];
            for &(key, k) in &vars {
                let tc = trait_collection(g, key)?;
                recs.push((tc, constant_value(g, k)));
            }
            let tc = trait_collection(g, "default")?;
            recs.push((tc, constant_value(g, base)));
            g.storages.push(Storage::Attr { obj: c, key: "encodedConstant", recs });
        }
    }
    let _ = Val::Nil;
    Ok(c)
}

impl<'a> G<'a> {
    /// Fills prototype cells' external-object dictionaries, now that every object of this nib exists
    pub fn fill_proto_ext(&mut self) -> R<()> {
        for (d, ups) in std::mem::take(&mut self.proto_ext) {
            for (name, id) in ups {
                let Some(&t) = self.ids.get(&id) else { gen_refuse!("{}: a prototype cell connects to {id:?}, which is not in its scene", self.path) };
                let k = self.string(&name);
                self.b.push(d, k);
                self.b.push(d, t);
            }
        }
        Ok(())
    }

    /// Fills the items of every constraint, now that every object exists
    pub fn resolve_items(&mut self) -> R<()> {
        self.fill_proto_ext()?;
        for (c, item, owner, first) in std::mem::take(&mut self.pending) {
            let o = match item.as_deref() {
                None | Some("") => owner,
                Some(id) => match self.alias.get(id).or_else(|| self.ids.get(id)) {
                    Some(&o) => o,
                    None => gen_refuse!("{}: constraint item {id:?} is not in this nib", self.path),
                },
            };
            self.r(c, if first { "NSFirstItem" } else { "NSSecondItem" }, o);
        }
        Ok(())
    }
}

/// A size-class trait storage: an attribute's value per trait collection, or the constraints a view installs per trait
/// collection
pub enum Storage {
    Attr { obj: usize, key: &'static str, recs: Vec<(usize, usize)> },
    Rel { obj: usize, candidates: Vec<usize>, recs: Vec<(usize, Vec<usize>, Vec<usize>)> },
}

fn constant_value(g: &mut G, k: f64) -> usize {
    let v = g.obj("_NSLayoutConstraintConstant");
    g.nil(v, "UISymbolicConstant");
    g.f64(v, "UINumericConstant", k);
    v
}

/// The canvas device's size classes (width, height), where they are plain: an iPad's, an iPhone's in portrait
fn device_classes(doc: &El) -> Option<(&'static str, &'static str)> {
    let d = doc.find("device")?;
    let id = d.get("id")?;
    if id.starts_with("ipad") {
        Some(("regular", "regular"))
    } else if id.starts_with("retina") && d.get("orientation") != Some("landscape") {
        Some(("compact", "regular"))
    } else {
        None
    }
}

/// A variation key ("default", "widthClass=compact", "heightClass=regular-widthClass=regular") as a trait collection;
/// the default one is shared
pub fn trait_collection(g: &mut G, key: &str) -> R<usize> {
    if key == "default" {
        if let Some(t) = g.default_traits {
            return Ok(t);
        }
    }
    let t = g.obj("UITraitCollection");
    if key != "default" {
        for part in key.split('-') {
            let (k, v) = part.split_once('=').unwrap_or((part, ""));
            let n = match v {
                "compact" => 1,
                "regular" => 2,
                _ => gen_refuse!("{}: the size-class variation {key:?} isn't something x86Sim's ibtool compiles yet", g.path),
            };
            match k {
                "widthClass" => g.i(t, "UITraitCollectionBuiltinTrait-_UITraitNameHorizontalSizeClass", n),
                "heightClass" => g.i(t, "UITraitCollectionBuiltinTrait-_UITraitNameVerticalSizeClass", n),
                _ => gen_refuse!("{}: the size-class variation {key:?} isn't something x86Sim's ibtool compiles yet", g.path),
            }
        }
    } else {
        g.default_traits = Some(t);
    }
    Ok(t)
}

/// A view's <variation>s that include or exclude its constraints: (constraints excluded by default, the storage)
pub fn constraint_masks<'a>(g: &mut G<'a>, el: &'a El, o: usize, cons: &[usize]) -> R<Vec<usize>> {
    let vars: Vec<&El> = el.kids.iter().filter(|k| k.tag == "variation" && k.kids.iter().any(|m| m.tag == "mask")).collect();
    if vars.is_empty() {
        return Ok(vec![]);
    }
    let mut recs = vec![];
    let mut excluded = vec![];
    for v in vars {
        g.take(v);
        let key = g.a(v, "key").unwrap_or("").to_string();
        let tc = trait_collection(g, &key)?;
        let (mut add, mut rm) = (vec![], vec![]);
        for m in v.kids.iter() {
            g.take(m);
            if m.tag != "mask" || g.a(m, "key") != Some("constraints") {
                gen_refuse!("{}: <variation> <{}> isn't something x86Sim's ibtool compiles yet", g.path, m.tag);
            }
            for r in &m.kids {
                g.take(r);
                let id = g.a(r, "reference").unwrap_or("");
                let Some(&c) = g.ids.get(id) else { gen_refuse!("{}: a variation names {id:?}, which is not in this view", g.path) };
                match r.tag.as_str() {
                    "include" => add.push(c),
                    "exclude" => rm.push(c),
                    t => gen_refuse!("{}: <{t}> in a variation mask isn't something x86Sim's ibtool compiles yet", g.path),
                }
            }
        }
        if key == "default" {
            excluded.extend(rm.iter().copied());
        }
        recs.push((tc, add, rm));
    }
    g.storages.push(Storage::Rel { obj: o, candidates: cons.to_vec(), recs });
    Ok(excluded)
}

/// UINibTraitStorageListsKey: one list per top-level object holding storages
pub fn trait_storage(g: &mut G) -> R<Vec<usize>> {
    let storages = std::mem::take(&mut g.storages);
    if storages.is_empty() {
        return Ok(vec![]);
    }
    // each storage's top-level object, through the object tree
    let mut parent = std::collections::HashMap::new();
    for (o, kids) in &g.tree {
        for k in kids {
            parent.entry(*k).or_insert(*o);
        }
    }
    let top_of = |mut o: usize| {
        while let Some(&p) = parent.get(&o) {
            o = p;
        }
        o
    };
    let mut lists: Vec<(usize, Vec<usize>, Vec<usize>)> = vec![];
    let item_of = |g: &G, c: usize, k: &str| g.b.objs[c].values.iter().find(|(kk, _)| kk == k).and_then(|(_, v)| if let Val::Ref(r) = v { Some(*r) } else { None });
    for st in storages {
        // the objects a storage touches: its owner, and a constraint's items
        let mut touched = vec![];
        match &st {
            Storage::Attr { obj, key, .. } => {
                touched.push(*obj);
                if *key == "encodedConstant" {
                    // the constraint's items, but not the view that holds it
                    let owner = parent.get(obj).copied();
                    touched.extend(["NSFirstItem", "NSSecondItem"].iter().filter_map(|k| item_of(g, *obj, k)).filter(|i| Some(*i) != owner));
                }
            }
            Storage::Rel { candidates, .. } => {
                for &c in candidates {
                    touched.extend(["NSFirstItem", "NSSecondItem"].iter().filter_map(|k| item_of(g, c, k)));
                }
            }
        }
        let (obj, so) = match st {
            Storage::Attr { obj, key, recs } => {
                let s = g.obj("_UIAttributeTraitStorage");
                g.r(s, "UIObject", obj);
                g.s(s, "UIKeyPath", key);
                let mut rs = vec![];
                for (tc, v) in recs {
                    let r = g.obj("_UIAttributeTraitStorageRecord");
                    g.r(r, "UITraitCollection", tc);
                    g.r(r, "UIValue", v);
                    rs.push(r);
                }
                let a = g.array("NSMutableArray", &rs);
                g.r(s, "UIRecords", a);
                (obj, s)
            }
            Storage::Rel { obj, candidates, recs } => {
                let s = g.obj("_UIRelationshipTraitStorage");
                g.r(s, "UIObject", obj);
                g.s(s, "UIKeyPath", "traitStorageConstraints");
                let mut rs = vec![];
                for (tc, add, rm) in recs {
                    let r = g.obj("_UIRelationshipTraitStorageRecord");
                    g.r(r, "UITraitCollection", tc);
                    let a = set(g, "NSSet", &add);
                    g.r(r, "UIAddedObjects", a);
                    let m = set(g, "NSSet", &rm);
                    g.r(r, "UIRemovedObjects", m);
                    rs.push(r);
                }
                let a = g.array("NSMutableArray", &rs);
                g.r(s, "UIRecords", a);
                let c = set(g, "NSOrderedSet", &candidates);
                g.r(s, "UIRelationshipCandidates", c);
                (obj, s)
            }
        };
        let t = top_of(obj);
        let i = match lists.iter().position(|l| l.0 == t) {
            Some(i) => i,
            None => {
                lists.push((t, vec![], vec![]));
                lists.len() - 1
            }
        };
        lists[i].1.push(so);
        for x in touched {
            if x != t && !lists[i].2.contains(&x) {
                lists[i].2.push(x);
            }
        }
    }
    let mut out = vec![];
    for (t, sts, desc) in lists {
        let l = g.obj("_UITraitStorageList");
        g.r(l, "UITopLevelObject", t);
        let a = g.array("NSArray", &sts);
        g.r(l, "UITraitStorages", a);
        let d = set(g, "NSSet", &desc);
        g.r(l, "UIDescendants", d);
        out.push(l);
    }
    Ok(out)
}

/// An NSSet / NSOrderedSet: NS.object.N keys
fn set(g: &mut G, cls: &'static str, items: &[usize]) -> usize {
    let s = g.obj(cls);
    for (i, &o) in items.iter().enumerate() {
        g.r(s, &format!("NS.object.{i}"), o);
    }
    s
}

/// One <viewControllerLayoutGuide> (pre-safe-area top / bottom guides): a hidden subview of the scene view with one
/// support constraint; the view carries three constraints per guide, which the guide lists as the ones to remove
pub fn legacy_guide<'a>(g: &mut G<'a>, el: &'a El, view: usize) -> R<(usize, Vec<usize>)> {
    g.take(el);
    let kind = g.a(el, "type").unwrap_or("");
    let ident = match kind {
        "top" => "_UIViewControllerTop",
        "bottom" => "_UIViewControllerBottom",
        _ => gen_refuse!("{}: <viewControllerLayoutGuide type={kind:?}> isn't something x86Sim's ibtool compiles yet", g.path),
    };
    let gd = g.obj("_UILayoutGuide");
    if let Some(id) = el.get("id") {
        g.ids.insert(id.into(), gd);
    }
    let a = |n: &str| num(ATTRIBUTES, n).unwrap();
    let mk = |g: &mut G, first: usize, fa: &str, second: Option<(usize, &str)>| {
        let c = g.obj("NSLayoutConstraint");
        g.r(c, "NSFirstItem", first);
        g.i(c, "NSFirstAttributeV2", a(fa));
        g.i(c, "NSFirstAttribute", a(fa));
        if let Some((s, sa)) = second {
            g.r(c, "NSSecondItem", s);
            g.i(c, "NSSecondAttributeV2", a(sa));
            g.i(c, "NSSecondAttribute", a(sa));
        }
        g.set(c, "NSShouldBeArchived", YES);
        c
    };
    let cons = if kind == "top" {
        vec![mk(g, gd, "leading", Some((view, "leading"))), mk(g, gd, "top", Some((view, "top"))), mk(g, gd, "height", None)]
    } else {
        vec![mk(g, gd, "leading", Some((view, "leading"))), mk(g, gd, "height", None), mk(g, view, "bottom", Some((gd, "bottom")))]
    };
    let support = g.obj("_UILayoutSupportConstraint");
    g.r(support, "NSFirstItem", gd);
    g.i(support, "NSFirstAttributeV2", a("width"));
    g.i(support, "NSFirstAttribute", a("width"));
    g.set(support, "NSShouldBeArchived", YES);
    g.set(support, "NSPriority", Val::I16(999));
    g.flag(gd, "UIDeepDrawRect", true);
    g.flag(gd, "UIOpaque", true);
    g.flag(gd, "UIHidden", true);
    g.flag(gd, "UIAutoresizeSubviews", true);
    g.flag(gd, "UIViewDoesNotTranslateAutoresizingMaskIntoConstraints", true);
    let own = g.array("NSMutableArray", &[support]);
    g.r(gd, "UIViewAutolayoutConstraints", own);
    g.set(gd, "UIViewSemanticContentAttribute", Val::I8(0));
    g.nil(gd, "UIViewLargeContentStoredProperties");
    g.s(gd, "_UILayoutGuideIdentifier", ident);
    let rm = g.array("NSArray", &cons);
    g.r(gd, "_UILayoutGuideConstraintsToRemove", rm);
    Ok((gd, cons))
}
