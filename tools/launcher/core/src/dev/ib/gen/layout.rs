//! Auto Layout: constraints, layout guides, and size-class variations
use super::{gen_refuse, Val, G, NO, R, YES};
use crate::dev::ib::xib::{attr_num, margin_base, num, ATTRIBUTES};
use crate::dev::xmltree::El;

const RELATIONS: [(&str, i64); 3] = [("lessThanOrEqual", -1), ("equal", 0), ("greaterThanOrEqual", 1)];

/// A view's <constraints> and <viewLayoutGuide>s: (constraint objects, guide objects for the object list)
pub fn view_constraints<'a>(g: &mut G<'a>, el: &'a El, o: usize, first: &[usize]) -> R<(Vec<usize>, Vec<usize>)> {
    let mut list_guides = vec![];
    let mut guides = vec![];
    for lg in el.kids.iter().filter(|k| k.tag == "viewLayoutGuide") {
        g.take(lg);
        let key = g.a(lg, "key").unwrap_or("");
        let gd = match key {
            "safeArea" => safe_area(g, o),
            "contentLayoutGuide" | "frameLayoutGuide" => scroll_guide(g, o, key),
            "layoutMarginsGuide" => margins_guide(g, o),
            _ => gen_refuse!("{}: <viewLayoutGuide key={key:?}> isn't something x86Sim's ibtool compiles yet", g.path),
        };
        if let Some(id) = lg.get("id") {
            g.ids.insert(id.into(), gd);
        }
        // a view archives its guides that constraints use (a scroll view's own guides belong to it)
        let used = lg.get("id").is_some_and(|id| g.doc.iter().iter().any(|c| c.tag == "constraint" && (c.get("firstItem") == Some(id) || c.get("secondItem") == Some(id))));
        if used && key != "contentLayoutGuide" && key != "frameLayoutGuide" {
            guides.push(gd);
        }
        // the object list holds a stand-in for the safe area guide, not the guide itself
        let ph = g.obj("UILayoutGuide");
        g.nil(ph, "UILayoutGuideOwningView");
        g.s(ph, "UILayoutGuideIdentifier", "");
        g.set(ph, "UILayoutGuideOwningViewIsLocked", NO);
        g.set(ph, "UILayoutGuideShouldBeArchived", NO);
        g.set(ph, "UILayoutGuideAllowsNegativeDimensions", NO);
        list_guides.push(ph);
    }
    if !guides.is_empty() {
        let a = g.array("NSMutableArray", &guides);
        g.r(o, "UIViewLayoutGuides", a);
    }
    let mut cons = vec![];
    let has = el.kids.iter().any(|k| k.tag == "constraints") || !first.is_empty();
    if let Some(cs) = g.kid(el, "constraints") {
        for c in &cs.kids {
            if c.tag != "constraint" {
                gen_refuse!("{}: <{}> in <constraints> isn't something x86Sim's ibtool compiles yet", g.path, c.tag);
            }
            cons.push(constraint(g, c, o)?);
        }
    }
    if has {
        let all: Vec<usize> = first.iter().copied().chain(cons.iter().copied()).collect();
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

fn scroll_guide(g: &mut G, owner: usize, key: &str) -> usize {
    let gd = g.obj("_UIScrollViewLayoutGuide");
    g.r(gd, "UILayoutGuideOwningView", owner);
    g.s(gd, "UILayoutGuideIdentifier", if key == "contentLayoutGuide" { "UIScrollView-contentLayoutGuide" } else { "UIScrollView-frameLayoutGuide" });
    g.set(gd, "UILayoutGuideOwningViewIsLocked", NO);
    g.set(gd, "UILayoutGuideShouldBeArchived", YES);
    g.set(gd, "UILayoutGuideAllowsNegativeDimensions", YES);
    let a = g.array("NSArray", &[]);
    g.r(gd, "UILayoutGuideSystemConstraints", a);
    gd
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
    g.i(c, "NSFirstAttributeV2", attr_num(fa));
    g.i(c, "NSFirstAttribute", num(ATTRIBUTES, margin_base(fa)).unwrap_or(0));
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
        g.i(c, "NSSecondAttributeV2", attr_num(sa));
        g.i(c, "NSSecondAttribute", num(ATTRIBUTES, margin_base(sa)).unwrap_or(0));
    } else if sa.is_some() {
        // a second attribute with the owner as its item
        g.pending.push((c, None, owner, false));
        let sa = sa.unwrap();
        g.i(c, "NSSecondAttributeV2", attr_num(sa));
        g.i(c, "NSSecondAttribute", num(ATTRIBUTES, margin_base(sa)).unwrap_or(0));
    }
    let off = |a: Option<&str>| match a {
        Some("leadingMargin" | "topMargin") => 8.0,
        Some("bottomMargin" | "trailingMargin") => -8.0,
        _ => 0.0,
    };
    let (fo, so) = (off(Some(fa)), off(sa));
    let margin = fo != 0.0 || so != 0.0;
    let legacy = so - fo;
    if g.yes(el, "symbolic") {
        g.s(c, "NSSymbolicConstant", "NSSpace");
        g.a(el, "constant");
    } else if let Some(k) = g.num(el, "constant")? {
        g.f64(c, "NSConstantV2", k);
        g.f64(c, "NSConstant", if margin { k + legacy } else { k });
    } else if margin {
        g.f64(c, "NSConstant", legacy);
    }
    g.set(c, "NSShouldBeArchived", if g.yes(el, "placeholder") { NO } else { YES });
    if let Some(p) = g.num(el, "priority")? {
        if p != 1000.0 {
            g.i(c, "NSPriority", p as i64);
        }
    }
    if let Some(ident) = g.a(el, "identifier") {
        g.s(c, "NSLayoutIdentifier", ident);
    }
    if el.kids.iter().any(|k| k.tag == "variation") {
        g.variations.push((c, el));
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

/// UINibTraitStorageListsKey: size-class variations of values (none yet: refused by check())
pub fn trait_storage(g: &mut G) -> R<Vec<usize>> {
    if let Some((_, el)) = g.variations.first() {
        gen_refuse!("{}: size-class <variation> on <{}> isn't something x86Sim's ibtool compiles yet", g.path, el.tag);
    }
    Ok(vec![])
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
