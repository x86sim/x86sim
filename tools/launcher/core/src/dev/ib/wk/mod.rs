//! WatchKit storyboards (targetRuntime "watchKit", the watchOS 2-6 app + extension style): what Apple's ibtool 27.2
//! compiles them to. No nibs: a .storyboardc of binary property lists that WatchKit reads at launch,
//! `<name>.plist` (the reachable interface controllers, by identifier, and the root) and `<name>-notification.plist`
//! (the notification categories' static and dynamic interfaces). The `--link` re-reads and merges them into the
//! output .lproj (`link`).
//!
//! The rules come from Apple's compiles of the corpus's WatchKit storyboards and of probes (tests/dev/fixtures/
//! ibtool/wk) and from the plugin's code (IDEInterfaceBuilderWatchKitIntegration): an item's dictionary holds its
//! outlet property, action and segue, its type, then its attributes, then its content and items. A key with
//! per-device variations is written once per screen size (`height-394h`, ...) and not unqualified. Values equal to
//! the attribute's default are left out. Key order is the hash table's (plist.rs); the insertion order inside a
//! dictionary is the attribute key-path set's iteration order, which order.rs carries per item type.
mod order;
pub mod plist;

use super::{refuse, swift_class, Ctx, Fail, R};
use crate::dev::xmltree::El;
use plist::{Who, V};
use std::collections::HashMap;
use std::path::Path;

/// The device variation keys and their plist qualifiers (IBSPInterfaceObject ibQualifiedPlistKey:forConfiguration:)
const DEVICES: [(&str, &str); 10] = [
    ("watch38mm", "compact"),
    ("watch42mm", "regular"),
    ("watch40mm", "394h"),
    ("watch41mm", "430h"),
    ("watch42mm_446h", "446h"),
    ("watch44mm", "448h"),
    ("watch45mm", "484h"),
    ("watch46mm", "496h"),
    ("watch49mm", "502h"),
    ("watch49mm_514h", "514h"),
];

/// Attributes that change nothing in the compiled plists
const INERT: [&str; 6] = ["id", "userLabel", "customModule", "customModuleProvider", "key", "misplaced"];

/// NSColor's named colors as IBSPPlistStringValueForColor names them (equal color space and components)
const NAMED_GRAYS: [(f64, f64, &str); 6] = [(0.0, 1.0, "black"), (1.0 / 3.0, 1.0, "darkGray"), (2.0 / 3.0, 1.0, "lightGray"), (1.0, 1.0, "white"), (0.5, 1.0, "gray"), (0.0, 0.0, "clear")];
const NAMED_RGB: [(f64, f64, f64, &str); 10] = [
    (1.0, 0.0, 0.0, "red"),
    (0.0, 1.0, 0.0, "green"),
    (0.0, 0.0, 1.0, "blue"),
    (0.0, 1.0, 1.0, "cyan"),
    (1.0, 1.0, 0.0, "yellow"),
    (1.0, 0.0, 1.0, "magenta"),
    (1.0, 0.5, 0.0, "orange"),
    (0.5, 0.0, 0.5, "purple"),
    (0.6, 0.4, 0.2, "brown"),
    (0.0, 0.0, 0.0, "black"),
];

/// WKMenuItemIcon, in order (IBSPInterfaceMenuItemIcon)
const MENU_ICONS: [&str; 16] = ["accept", "add", "block", "decline", "info", "maybe", "more", "mute", "pause", "play", "repeat", "resume", "share", "shuffle", "speaker", "trash"];

/// UIViewContentMode
const CONTENT_MODES: [&str; 13] = ["scaleToFill", "scaleAspectFit", "scaleAspectFill", "redraw", "center", "top", "bottom", "left", "right", "topLeft", "topRight", "bottomLeft", "bottomRight"];

/// One dictionary under construction: (base key, size class index or None, value)
struct D {
    ctx: &'static str,
    entries: Vec<(String, Option<usize>, V)>,
}

impl D {
    fn new(ctx: &'static str) -> D {
        D { ctx, entries: vec![] }
    }

    fn put(&mut self, key: &str, v: V) {
        self.entries.push((key.into(), None, v));
    }

    /// The dictionary, entries in the order ibtool inserts them: by the kind's key order, a key's size classes in
    /// `sizes` order (segues are built in code order)
    fn done(mut self, sizes: &[usize; 10]) -> V {
        let rank = order::rank(self.ctx);
        let q = |c: Option<usize>| c.map_or(0, |i| 1 + sizes.iter().position(|&x| x == i).unwrap());
        if self.ctx != "segue" {
            self.entries.sort_by_key(|(k, c, _)| (rank(k), q(*c)));
        }
        V::dict(
            self.entries
                .into_iter()
                .map(|(k, c, v)| match c {
                    None => (V::c(&k), v),
                    Some(i) => (V::s(&format!("{k}-{}", DEVICES[i].1)), v),
                })
                .collect(),
        )
    }
}

fn num(s: &str, what: &str) -> R<f64> {
    crate::dev::py::float(s).map_or_else(|| Err(Fail::Refuse(format!("{what}: {s:?} is not a number"))), Ok)
}

/// `#RRGGBB(AA)` of an sRGB color (IBSPPlistStringValueForColor)
fn hex(c: &[f64]) -> String {
    let b = |v: f64| (v.clamp(0.0, 1.0) * 255.0).round() as u8;
    let (rgb, a) = (&c[..c.len() - 1], c[c.len() - 1]);
    let mut s: String = rgb.iter().map(|v| format!("{:02X}", b(*v))).collect();
    if a < 1.0 {
        s += &format!("{:02X}", b(a));
    }
    s
}

/// The sRGB transfer curve
fn srgb_encode(v: f64) -> f64 {
    if v <= 0.0031308 {
        v * 12.92
    } else {
        1.055 * v.powf(1.0 / 2.4) - 0.055
    }
}

struct W<'a> {
    ctx: &'a Ctx,
    /// the size classes in the order ibtoold enumerates its configurations: a set's order, fixed for the life of one
    /// ibtoold process and different in the next, so Apple's own compile of a document with variations differs
    /// between daemon runs; any one order is one Apple writes
    sizes: [usize; 10],
    doc: &'a El,
    path: &'a str,
    by_id: HashMap<&'a str, &'a El>,
    /// outlet destination id -> property name
    outlets: HashMap<&'a str, &'a str>,
    /// notification label flags by label id
    alert: HashMap<&'a str, &'static str>,
}

impl<'a> W<'a> {
    fn refuse<T>(&self, msg: String) -> R<T> {
        Err(Fail::Refuse(format!("{}: {msg}", self.path)))
    }

    /// Every attribute of `el` outside `known` (and the inert ones) is refused: its plist meaning is unknown
    fn check(&self, el: &El, known: &[&str]) -> R<()> {
        match el.attrs.iter().find(|(k, _)| !known.contains(&k.as_str()) && !INERT.contains(&k.as_str())) {
            Some((k, v)) => self.refuse(format!("<{} {k}=\"{v}\"> isn't something x86Sim's WatchKit compiler knows", el.tag)),
            None => Ok(()),
        }
    }

    fn resource(&self, kind: &str, name: &str) -> Option<&'a El> {
        self.doc.find("resources")?.kids.iter().find(|e| e.tag == kind && e.get("name") == Some(name)).and_then(|e| e.find("color"))
    }

    /// A <color> as the plist names it: one of NSColor's named colors (an inline color equal to it, a constant), a
    /// gray, or sRGB hex
    fn color(&self, el: &El) -> R<V> {
        let c = self.color_of(el, true)?;
        Ok(if c.bytes().all(|b| b.is_ascii_hexdigit()) && c.len() % 2 == 0 { V::s(&c) } else { V::c(&c) })
    }

    fn color_of(&self, el: &El, named: bool) -> R<String> {
        // a catalog or system color is never equal to NSColor's named ones
        for (attr, kind) in [("name", "namedColor"), ("systemColor", "systemColor")] {
            if let Some(name) = el.get(attr) {
                return match self.resource(kind, name) {
                    Some(c) => self.color_of(c, false),
                    None => self.refuse(format!("{kind} {name:?} has no value in <resources>")),
                };
            }
        }
        self.check(el, &["red", "green", "blue", "white", "alpha", "colorSpace", "customColorSpace"])?;
        let cs = el.get("colorSpace").unwrap_or("");
        let space = if cs == "custom" { el.get("customColorSpace").unwrap_or("") } else { cs };
        let n = |k: &str| match el.get(k) {
            Some(v) => num(v, k),
            None => self.refuse(format!("<color> without {k}")),
        };
        let a = n("alpha")?;
        if el.has("white") {
            let w = n("white")?;
            let w = match space {
                "genericGamma22GrayColorSpace" => {
                    if let Some((.., name)) = NAMED_GRAYS.iter().find(|(nw, na, _)| named && *nw == w && *na == a) {
                        return Ok(name.to_string());
                    }
                    w
                }
                "deviceWhite" => w,
                // Generic Gray (gamma 1.8) as gamma 2.2 gray: measured on Apple's compiles, the sRGB curve
                "calibratedWhite" => srgb_encode(w.max(0.0).powf(1.8)),
                _ => return self.refuse(format!("the gray color space {space:?} isn't something x86Sim's WatchKit compiler knows")),
            };
            return Ok(hex(&[w, a]));
        }
        let (r, g, b) = (n("red")?, n("green")?, n("blue")?);
        let rgb = match space {
            "sRGB" => {
                if let Some((.., name)) = NAMED_RGB.iter().find(|(nr, ng, nb, _)| named && (*nr, *ng, *nb) == (r, g, b) && a == 1.0) {
                    return Ok(name.to_string());
                }
                [r, g, b]
            }
            "deviceRGB" => [r, g, b],
            "calibratedRGB" | "displayP3" => match super::gen::to_srgb(space, [r, g, b]) {
                Some(c) => c,
                None => return self.refuse(format!("the color space {space:?} isn't something x86Sim's WatchKit compiler knows")),
            },
            _ => return self.refuse(format!("the color space {space:?} isn't something x86Sim's WatchKit compiler knows")),
        };
        if a >= 1.0 && rgb.iter().all(|v| *v == 0.0) {
            return Ok("black".into());
        }
        Ok(hex(&[rgb[0], rgb[1], rgb[2], a]))
    }

    /// The variations of `el`, by size class index
    fn variations(&self, el: &'a El) -> R<Vec<(usize, &'a El)>> {
        let mut out = vec![];
        for v in el.kids.iter().filter(|k| k.tag == "variation") {
            let key = v.get("key").unwrap_or("");
            match key.strip_prefix("device=").and_then(|d| DEVICES.iter().position(|(n, _)| *n == d)) {
                Some(i) => out.push((i, v)),
                None => return self.refuse(format!("variation {key:?} isn't something x86Sim's WatchKit compiler knows")),
            }
        }
        Ok(out)
    }

    /// The keyed child (`<color key="...">`, `<fontDescription key="font">`) of an element
    fn keyed(el: &'a El, key: &str) -> Option<&'a El> {
        el.kids.iter().find(|k| k.get("key") == Some(key))
    }

    /// One attribute: unqualified, or for every size class when a variation sets it. `f` maps the attribute text
    /// (and, for the size classes, its variation) to the value, None for the default
    /// (`f` also gets the element the text came from: the base element or the variation)
    fn attr(&self, d: &mut D, el: &'a El, vars: &[(usize, &'a El)], xml: &str, key: &str, f: &dyn Fn(&str, Option<usize>, &El) -> R<Option<V>>) -> R<()> {
        if !vars.iter().any(|(_, v)| v.has(xml)) {
            if let Some(raw) = el.get(xml) {
                if let Some(v) = f(raw, None, el)? {
                    d.put(key, v);
                }
            }
            return Ok(());
        }
        for c in 0..DEVICES.len() {
            let var = vars.iter().find(|(i, v)| *i == c && v.has(xml));
            let src = var.map_or(el, |(_, v)| *v);
            if let Some(raw) = src.get(xml) {
                if let Some(v) = f(raw, var.map(|_| c), src)? {
                    d.entries.push((key.into(), Some(c), v));
                }
            }
        }
        Ok(())
    }

    /// A keyed child element attribute (colors, fonts), qualified like `attr`
    fn child(&self, d: &mut D, el: &'a El, vars: &[(usize, &'a El)], xml: &str, f: &dyn Fn(&mut Vec<(String, V)>, &'a El) -> R<()>) -> R<()> {
        let varied = vars.iter().any(|(_, v)| Self::keyed(v, xml).is_some());
        let put = |d: &mut D, src: Option<&'a El>, c: Option<usize>| -> R<()> {
            if let Some(src) = src {
                let mut kv = vec![];
                f(&mut kv, src)?;
                d.entries.extend(kv.into_iter().map(|(k, v)| (k, c, v)));
            }
            Ok(())
        };
        if !varied {
            return put(d, Self::keyed(el, xml), None);
        }
        for c in 0..DEVICES.len() {
            let src = vars.iter().find_map(|(i, v)| (*i == c).then(|| Self::keyed(v, xml)).flatten()).or(Self::keyed(el, xml));
            put(d, src, Some(c))?;
        }
        Ok(())
    }

    fn color_child(&self, d: &mut D, el: &'a El, vars: &[(usize, &'a El)], xml: &str, key: &'static str) -> R<()> {
        self.child(d, el, vars, xml, &|kv, c| {
            kv.push((key.into(), self.color(c)?));
            Ok(())
        })
    }

    /// font / fontSize / fontSize2 / fontWeight of a <fontDescription> (IBSPInterfaceObject ibTransformPlistValue)
    fn font(&self, kv: &mut Vec<(String, V)>, fd: &El) -> R<()> {
        self.check(fd, &["type", "weight", "pointSize", "style", "name", "family"])?;
        if let Some(style) = fd.get("style") {
            let Some(rest) = style.strip_prefix("UICTFontTextStyle") else { return self.refuse(format!("font style {style:?}")) };
            let size2 = if rest == "Subhead" {
                "subheadline".to_string()
            } else {
                let mut c = rest.chars();
                c.next().map(|f| f.to_lowercase().collect::<String>() + c.as_str()).unwrap_or_default()
            };
            // "subheadline" and the titles' "headline" are constants, the rest the style name lowercased
            let v = |s: &str| if s == "subheadline" { V::c(s) } else { V::s(s) };
            kv.push(("fontSize".into(), if size2.starts_with("title") { V::c("headline") } else { v(&size2) }));
            kv.push(("fontSize2".into(), v(&size2)));
            return Ok(());
        }
        let size = match fd.get("pointSize") {
            Some(p) => num(p, "pointSize")?,
            None => return self.refuse("<fontDescription> without pointSize".into()),
        };
        let weight = match (fd.get("type"), fd.get("weight")) {
            (Some("boldSystem"), _) => 30.0,
            (Some("system"), Some(w)) => match w {
                "ultraLight" => -30.0,
                "thin" => -20.0,
                "light" => -10.0,
                "regular" => 0.0,
                "medium" => 10.0,
                "semibold" => 20.0,
                "bold" => 30.0,
                "heavy" => 40.0,
                "black" => 50.0,
                _ => return self.refuse(format!("font weight {w:?}")),
            },
            (Some("system" | "italicSystem"), None) => 0.0,
            (None, None) if fd.has("name") => 0.0,
            (t, w) => return self.refuse(format!("font type {t:?} weight {w:?}")),
        };
        match (fd.get("type"), fd.get("name")) {
            (Some("italicSystem"), _) => kv.push(("font".into(), V::c(".systemItalic"))),
            (None, Some(name)) => kv.push(("font".into(), V::s(name))),
            _ => {}
        }
        kv.push(("fontSize".into(), V::real(size)));
        kv.push(("fontSize2".into(), V::real(size)));
        if weight != 0.0 {
            kv.push(("fontWeight".into(), V::Real(weight, Who::Const)));
        }
        Ok(())
    }

    /// {localizationKey, fallbackString} of a document string (IBLocalizableStringTemplate: its key and text are
    /// one object each per element or variation)
    fn locstr(src: &El, id: &str, what: &str, text: &str, c: Option<usize>) -> V {
        let key = match c {
            Some(c) => format!("{id}.{what}[device={}]", DEVICES[c].0),
            None => format!("{id}.{what}"),
        };
        V::Dict(vec![(V::c("localizationKey"), V::Str(key, Self::who(src, what, 1))), (V::c("fallbackString"), V::Str(text.into(), Self::who(src, what, 2)))], true)
    }

    /// A number attribute: the object's NSNumber, one object wherever the value is used (every size class without
    /// a variation of its own shares the base value's)
    fn real_attr(&self, d: &mut D, el: &'a El, vars: &[(usize, &'a El)], xml: &str, key: &str, default: Option<f64>) -> R<()> {
        self.attr(d, el, vars, xml, key, &|raw, _, src| {
            let v = num(raw, xml)?;
            Ok((Some(v) != default).then_some(V::Real(v, Self::who(src, xml, 0))))
        })
    }

    fn bool_attr(&self, d: &mut D, el: &'a El, vars: &[(usize, &'a El)], xml: &str, key: &str, default: bool) -> R<()> {
        self.attr(d, el, vars, xml, key, &|raw, _, _| Ok(((raw == "YES") != default).then_some(V::Bool(raw == "YES"))))
    }

    /// An enumeration attribute: its value names are the plugin's constant strings
    fn str_attr(&self, d: &mut D, el: &'a El, vars: &[(usize, &'a El)], xml: &str, key: &str, default: &str) -> R<()> {
        self.attr(d, el, vars, xml, key, &|raw, _, _| Ok((raw != default).then(|| V::c(raw))))
    }

    fn enum_attr(&self, d: &mut D, el: &'a El, vars: &[(usize, &'a El)], xml: &str, key: &str, names: &[&str]) -> R<()> {
        self.attr(d, el, vars, xml, key, &|raw, _, _| match names.iter().position(|n| *n == raw) {
            Some(0) => Ok(None),
            Some(i) => Ok(Some(V::Int(i as i64))),
            None => self.refuse(format!("{xml}={raw:?}")),
        })
    }

    fn text_attr(&self, d: &mut D, el: &'a El, vars: &[(usize, &'a El)], xml: &str) -> R<()> {
        let id = el.get("id").unwrap_or("");
        self.attr(d, el, vars, xml, xml, &|raw, c, src| Ok(Some(Self::locstr(src, id, xml, raw, c))))
    }

    /// The attributes every interface object has (IBSPInterfaceView)
    fn view(&self, d: &mut D, el: &'a El, vars: &[(usize, &'a El)]) -> R<()> {
        self.real_attr(d, el, vars, "width", "width", None)?;
        self.real_attr(d, el, vars, "height", "height", None)?;
        if vars.iter().any(|(_, v)| v.has("widthAdjustment")) {
            self.real_attr(d, el, vars, "widthAdjustment", "widthAdjustment", Some(0.0))?;
        }
        if vars.iter().any(|(_, v)| v.has("heightAdjustment")) {
            self.real_attr(d, el, vars, "heightAdjustment", "heightAdjustment", Some(0.0))?;
        }
        self.str_attr(d, el, vars, "alignment", "alignment", "left")?;
        self.str_attr(d, el, vars, "verticalAlignment", "verticalAlignment", "top")?;
        self.bool_attr(d, el, vars, "hidden", "hidden", false)?;
        self.real_attr(d, el, vars, "alpha", "alpha", Some(1.0))
    }

    /// The object a value read from the document is: one per element (or variation) and attribute, shared by every
    /// size class that uses it
    fn who(src: &El, xml: &str, n: usize) -> Who {
        Who::Obj((src as *const El as usize).wrapping_mul(31).wrapping_add(crate::dev::ib::keyorder::cf_str_hash(xml) as usize).wrapping_add(n))
    }

    fn doc_str(src: &El, xml: &str, raw: &str) -> V {
        V::Str(raw.into(), Self::who(src, xml, 0))
    }

    /// An image's compiled name: one object per image in the document (ibCompiledValueForImage:document:)
    fn image(raw: &str) -> V {
        V::Str(raw.into(), Who::Obj(crate::dev::ib::keyorder::cf_str_hash(&format!("image:{raw}")) as usize))
    }

    /// An item's dictionary (IBSPInterfaceObject ibEncodeIntoPropertyList:, reason compile)
    fn item(&mut self, el: &'a El) -> R<V> {
        let vars = self.variations(el)?;
        let id = el.get("id").unwrap_or("");
        const VIEW: [&str; 8] = ["width", "height", "alignment", "verticalAlignment", "hidden", "alpha", "widthAdjustment", "heightAdjustment"];
        let (ty, known): (&'static str, &[&str]) = match el.tag.as_str() {
            "label" => ("label", &["text", "textAlignment", "numberOfLines", "minimumScaleFactor"]),
            "button" => ("button", &["title", "enabled", "backgroundImage"]),
            "group" => ("group", &["layout", "radius", "spacing", "backgroundImage", "contentMode"]),
            "imageView" => ("image", &["image", "contentMode", "animationDuration", "initiallyAnimated"]),
            "separator" => ("separator", &[]),
            "switch" => ("switch", &["title", "value", "enabled"]),
            "slider" => ("slider", &["value", "minimum", "maximum", "steps", "continuous", "enabled", "minimumImage", "maximumImage"]),
            "picker" => ("picker", &["style", "focusStyle", "indicatorMode", "enabled"]),
            "timer" => ("timer", &["textAlignment", "format", "previewedSeconds", "enabled"]),
            "dateLabel" => ("date", &["textAlignment", "format", "dateStyle", "timeStyle"]),
            "map" => ("map", &[]),
            "movie" => ("movie", &["videoGravity", "posterImage"]),
            "inlineMovie" => ("inlineMovie", &["videoGravity", "posterImage", "autoplays", "loops"]),
            "textField" => ("textfield", &["placeholder"]),
            "spriteKitScene" => ("spritekit", &["scene", "preferredFramesPerSecond"]),
            "sceneKitScene" => ("scenekit", &[]),
            "nowPlayingView" => ("nowplaying", &[]),
            "volumeControlView" => ("volumecontrol", &[]),
            "paymentButton" => ("payButton", &[]),
            "authorizationAppleIDButton" => ("authorizationAppleIDButton", &[]),
            "activity" => ("activity", &[]),
            "homekitCamera" => ("homekitCamera", &[]),
            "table" => ("table", &["spacing"]),
            t => return self.refuse(format!("<{t}> isn't something x86Sim's WatchKit compiler knows")),
        };
        self.check(el, &[known, &VIEW[..]].concat())?;
        for v in &vars {
            self.check(v.1, &[known, &VIEW[..], &["text", "title"][..]].concat())?;
        }
        let mut d = D::new(ty);
        self.connections(&mut d, el)?;
        // IBSPInterfaceView's type is its class name less "IBSPInterface" (a string made at run time); these classes
        // return a constant
        const CONST_TYPES: [&str; 11] = ["image", "map", "activity", "authorizationAppleIDButton", "homekitCamera", "nowplaying", "payButton", "scenekit", "spritekit", "textfield", "volumecontrol"];
        d.put("type", if CONST_TYPES.contains(&ty) { V::c(ty) } else { V::s(ty) });
        self.view(&mut d, el, &vars)?;
        let v = &vars[..];
        match ty {
            "label" => {
                self.text_attr(&mut d, el, v, "text")?;
                self.str_attr(&mut d, el, v, "textAlignment", "textAlignment", "natural")?;
                self.attr(&mut d, el, v, "numberOfLines", "numberOfLines", &|raw, _, _| Ok((raw != "1").then(|| V::Int(raw.parse().unwrap_or(1)))))?;
                self.color_child(&mut d, el, v, "textColor", "color")?;
                self.child(&mut d, el, v, "font", &|kv, fd| self.font(kv, fd))?;
                let scale = el.get("minimumScaleFactor").map(|s| num(s, "minimumScaleFactor")).transpose()?.unwrap_or(1.0);
                d.put("fontScale", V::real(scale));
                if let Some(flag) = self.alert.get(id) {
                    d.put(flag, V::Bool(true));
                }
            }
            "button" => {
                self.text_attr(&mut d, el, v, "title")?;
                self.bool_attr(&mut d, el, v, "enabled", "enabled", true)?;
                self.attr(&mut d, el, v, "backgroundImage", "image", &|raw, _, _| Ok(Some(Self::image(raw))))?;
                self.color_child(&mut d, el, v, "titleColor", "titleColor")?;
                self.color_child(&mut d, el, v, "backgroundColor", "color")?;
                self.child(&mut d, el, v, "font", &|kv, fd| self.font(kv, fd))?;
                if let Some(g) = Self::keyed(el, "contentGroup") {
                    let content = self.item(g)?;
                    d.put("content", content);
                }
            }
            "group" => self.group(&mut d, el, v)?,
            "image" => {
                self.attr(&mut d, el, v, "image", "image", &|raw, _, _| Ok(Some(Self::image(raw))))?;
                self.enum_attr(&mut d, el, v, "contentMode", "contentMode", &CONTENT_MODES)?;
                self.color_child(&mut d, el, v, "tintColor", "tintColor")?;
                // no animation: duration NO; animationDuration > 0 and initially animated (the default): the duration
                match el.get("animationDuration") {
                    Some(s) => d.put("duration", V::real(num(s, "animationDuration")?)),
                    None => d.put("duration", V::Bool(false)),
                }
                self.bool_attr(&mut d, el, v, "initiallyAnimated", "animated", true)?;
            }
            "separator" => self.color_child(&mut d, el, v, "color", "color")?,
            "switch" => {
                self.text_attr(&mut d, el, v, "title")?;
                self.bool_attr(&mut d, el, v, "value", "value", false)?;
                self.bool_attr(&mut d, el, v, "enabled", "enabled", true)?;
                // the switch's own color isn't in the plist
                self.color_child(&mut d, el, v, "titleColor", "titleColor")?;
                self.child(&mut d, el, v, "font", &|kv, fd| self.font(kv, fd))?;
            }
            "slider" => {
                for k in ["value", "minimum", "maximum"] {
                    self.real_attr(&mut d, el, v, k, k, None)?;
                }
                self.attr(&mut d, el, v, "steps", "steps", &|raw, _, _| Ok(Some(V::Int(num(raw, "steps")? as i64))))?;
                self.bool_attr(&mut d, el, v, "continuous", "continuous", false)?;
                self.bool_attr(&mut d, el, v, "enabled", "enabled", true)?;
                self.attr(&mut d, el, v, "minimumImage", "minimumImage", &|raw, _, _| Ok(Some(Self::image(raw))))?;
                self.attr(&mut d, el, v, "maximumImage", "maximumImage", &|raw, _, _| Ok(Some(Self::image(raw))))?;
                self.color_child(&mut d, el, v, "color", "color")?;
            }
            "picker" => {
                self.str_attr(&mut d, el, v, "style", "style", "list")?;
                self.str_attr(&mut d, el, v, "indicatorMode", "indicatorMode", "disabled")?;
                d.put("enabled", V::Bool(el.get("enabled") != Some("NO")));
            }
            "timer" => {
                self.str_attr(&mut d, el, v, "textAlignment", "textAlignment", "natural")?;
                self.enum_attr(&mut d, el, v, "format", "format", &["positional", "abbreviated", "short", "full", "spellOut", "brief"])?;
                self.bool_attr(&mut d, el, v, "enabled", "enabled", false)?;
                self.color_child(&mut d, el, v, "textColor", "color")?;
                self.child(&mut d, el, v, "font", &|kv, fd| self.font(kv, fd))?;
                if let Some(u) = Self::keyed(el, "units") {
                    const UNITS: [(&str, i64); 6] = [("year", 4), ("month", 8), ("day", 16), ("hour", 32), ("minute", 64), ("second", 128)];
                    self.check(u, &UNITS.map(|(n, _)| n))?;
                    let bits: i64 = UNITS.iter().filter(|(n, _)| u.get(n) == Some("YES")).map(|(_, b)| b).sum();
                    if bits != 224 {
                        d.put("units", V::Int(bits));
                    }
                }
                d.put("fontScale", V::real(1.0));
            }
            "date" => {
                self.str_attr(&mut d, el, v, "textAlignment", "textAlignment", "natural")?;
                self.text_attr(&mut d, el, v, "format")?;
                self.color_child(&mut d, el, v, "textColor", "color")?;
                self.child(&mut d, el, v, "font", &|kv, fd| self.font(kv, fd))?;
                d.put("fontScale", V::real(1.0));
            }
            "movie" | "inlineMovie" => {
                self.enum_attr(&mut d, el, v, "videoGravity", "videoGravity", &["resizeAspect", "resizeAspectFill", "resize"])?;
                self.attr(&mut d, el, v, "posterImage", "image", &|raw, _, _| Ok(Some(Self::image(raw))))?;
                if ty == "inlineMovie" {
                    d.put("autoplays", V::Bool(el.get("autoplays") != Some("NO")));
                    d.put("loops", V::Bool(el.get("loops") == Some("YES")));
                }
            }
            "textfield" => {
                self.attr(&mut d, el, v, "placeholder", "placeholder", &|raw, _, src| Ok(Some(Self::doc_str(src, "placeholder", raw))))?;
                d.put("secureTextEntry", V::Bool(false));
            }
            "spritekit" => {
                self.attr(&mut d, el, v, "scene", "scene", &|raw, _, src| Ok(Some(Self::doc_str(src, "scene", raw))))?;
                self.attr(&mut d, el, v, "preferredFramesPerSecond", "preferredFramesPerSecond", &|raw, _, _| Ok(Some(V::Int(num(raw, "preferredFramesPerSecond")? as i64))))?;
                d.put("paused", V::Bool(false));
            }
            "scenekit" => {
                d.put("antialiasingMode", V::Int(0));
                for k in ["autoenablesDefaultLighting", "jitteringEnabled", "loops", "playing"] {
                    d.put(k, V::Bool(false));
                }
            }
            "volumecontrol" => d.put("controlsLocalVolume", V::Bool(true)),
            "table" => {
                self.real_attr(&mut d, el, v, "spacing", "spacing", None)?;
                let mut rows = vec![];
                for r in el.find("items").map_or(&[][..], |i| &i.kids[..]) {
                    let Some(rid) = r.get("identifier") else { return self.refuse(format!("table row {} has no identifier", r.get("id").unwrap_or(""))) };
                    let row = self.row(r)?;
                    rows.push((V::s(rid), row));
                }
                d.put("rows", V::dict(rows));
            }
            _ => {}
        }
        if let Some(g) = el.find("gestureRecognizers") {
            let gs = g.kids.iter().map(|k| self.gesture(k)).collect::<R<Vec<_>>>()?;
            d.put("gestureRecognizers", V::Array(gs));
        }
        self.unknown_kids(el, &["items", "connections", "variation", "color", "fontDescription", "edgeInsets", "group", "gestureRecognizers", "calendarUnit", "accessibility"])?;
        Ok(d.done(&self.sizes))
    }

    fn unknown_kids(&self, el: &El, known: &[&str]) -> R<()> {
        match el.kids.iter().find(|k| !known.contains(&k.tag.as_str())) {
            Some(k) => self.refuse(format!("<{}> in <{}> isn't something x86Sim's WatchKit compiler knows", k.tag, el.tag)),
            None => Ok(()),
        }
    }

    /// A group's own attributes and items (IBSPInterfaceGroup / IBSPAbstractContainerView)
    fn group(&mut self, d: &mut D, el: &'a El, v: &[(usize, &'a El)]) -> R<()> {
        // overlap is a vertical layout with "overlap"
        self.attr(d, el, v, "layout", "layout", &|raw, _, _| match raw {
            "horizontal" => Ok(None),
            "vertical" | "overlap" => Ok(Some(V::c("vertical"))),
            _ => self.refuse(format!("group layout {raw:?}")),
        })?;
        if el.get("layout") == Some("overlap") {
            d.put("overlap", V::Bool(true));
        }
        self.real_attr(d, el, v, "radius", "radius", None)?;
        self.real_attr(d, el, v, "spacing", "spacing", None)?;
        self.attr(d, el, v, "backgroundImage", "image", &|raw, _, _| Ok(Some(Self::image(raw))))?;
        self.enum_attr(d, el, v, "contentMode", "contentMode", &CONTENT_MODES)?;
        self.color_child(d, el, v, "backgroundColor", "color")?;
        if let Some(m) = Self::keyed(el, "margins") {
            d.put("margins", self.margins(m)?);
        }
        let items = self.items(el)?;
        if !matches!(&items, V::Array(a) if a.is_empty()) {
            d.put("items", items);
        }
        Ok(())
    }

    fn margins(&self, m: &El) -> R<V> {
        self.check(m, &["top", "bottom", "left", "right"])?;
        let side = |k: &str| -> R<V> { Ok(V::real(m.get(k).map(|s| num(s, k)).transpose()?.unwrap_or(0.0))) };
        Ok(V::Dict(["top", "bottom", "left", "right"].iter().map(|k| Ok((V::c(k), side(k)?))).collect::<R<_>>()?, true))
    }

    fn items(&mut self, el: &'a El) -> R<V> {
        Ok(V::Array(el.find("items").map_or(&[][..], |i| &i.kids[..]).iter().map(|k| self.item(k)).collect::<R<_>>()?))
    }

    /// A table row (IBSPInterfaceTableRow): its class and selectability, then its root group ("rootItem", set and
    /// removed again) with the root group's entries added in that dictionary's order
    fn row(&mut self, r: &'a El) -> R<V> {
        self.check(r, &["identifier", "selectable", "customClass"])?;
        self.unknown_kids(r, &["group", "connections"])?;
        let Some(g) = Self::keyed(r, "rootItem") else { return self.refuse(format!("table row {} has no root group", r.get("id").unwrap_or(""))) };
        let mut d = D::new("row");
        if let Some(cls) = swift_class(self.ctx, r) {
            d.put("controllerClass", V::s(&cls));
        }
        if r.get("selectable") == Some("NO") {
            d.put("selectable", V::Bool(false));
        }
        let (V::Dict(mut e, _), V::Dict(root, full)) = (d.done(&self.sizes), self.item(g)?) else { unreachable!() };
        e.push((V::c("rootItem"), V::Gone));
        let keys: Vec<&str> = root.iter().map(|(k, _)| if let V::Str(s, _) = k { s.as_str() } else { "" }).collect();
        let order = plist::hash_order(&keys, full, &[]);
        e.extend(order.into_iter().map(|i| root[i].clone()));
        Ok(V::dict(e))
    }

    /// property (an outlet to it), action (its event's selector) and segue (its triggered segue)
    fn connections(&self, d: &mut D, el: &'a El) -> R<()> {
        let id = el.get("id").unwrap_or("");
        if let Some(p) = self.outlets.get(id) {
            d.put("property", V::s(p));
        }
        for c in el.find("connections").map_or(&[][..], |c| &c.kids[..]) {
            match c.tag.as_str() {
                "action" => d.put("action", V::s(c.get("selector").unwrap_or(""))),
                "segue" => d.put("segue", self.segue(c)?),
                "outlet" => {}
                t => return self.refuse(format!("<{t}> connection")),
            }
        }
        Ok(())
    }

    fn segue(&self, s: &El) -> R<V> {
        let ty = match s.get("kind") {
            Some("push") => "push",
            Some("modal") => "present",
            k => return self.refuse(format!("segue kind {k:?}")),
        };
        let dest = s.get("destination").unwrap_or("");
        let Some(target) = self.by_id.get(dest) else { return self.refuse(format!("segue to unknown {dest:?}")) };
        let ident = s.get("identifier").map_or_else(|| format!("segue-{}", s.get("id").unwrap_or("")), String::from);
        let mut d = D::new("segue");
        d.put("destination", controller_key_v(target));
        d.put("identifier", V::s(&ident));
        d.put("type", V::c(ty));
        Ok(d.done(&self.sizes))
    }

    fn gesture(&self, g: &'a El) -> R<V> {
        let ty = match g.tag.as_str() {
            "tapGestureRecognizer" => "tapGesture",
            "longPressGestureRecognizer" => "longPressGesture",
            "panGestureRecognizer" => "panGesture",
            "swipeGestureRecognizer" => "swipeGesture",
            t => return self.refuse(format!("<{t}>")),
        };
        self.check(g, &["enabled", "cancelsTouchesInView", "delaysTouchesBegan", "delaysTouchesEnded", "numberOfTapsRequired", "minimumPressDuration", "allowableMovement", "direction"])?;
        let mut d = D::new(ty);
        self.connections(&mut d, g)?;
        d.put("type", V::c(ty));
        // a recognizer's object id: one string, also where other recognizers list it as preceding them
        let gid = |id: &str| V::Str(id.into(), Who::Obj(crate::dev::ib::keyorder::cf_str_hash(&format!("gesture:{id}")) as usize));
        d.put("identifier", gid(g.get("id").unwrap_or("")));
        let b = |k: &str, def: bool| V::Bool(g.get(k).map_or(def, |v| v == "YES"));
        d.put("enabled", b("enabled", true));
        d.put("cancelsTouchesInView", b("cancelsTouchesInView", true));
        d.put("delaysTouchesBegan", b("delaysTouchesBegan", false));
        d.put("delaysTouchesEnded", b("delaysTouchesEnded", true));
        let preceding = g.find("precedingGestureRecognizers").map_or(&[][..], |p| &p.kids[..]).iter().map(|p| gid(p.get("reference").unwrap_or(""))).collect();
        d.put("precedingGestureRecognizers", V::Array(preceding));
        let int = |k: &str, def: i64| -> R<V> { Ok(V::Int(g.get(k).map(|s| num(s, k)).transpose()?.map_or(def, |v| v as i64))) };
        match ty {
            "tapGesture" => d.put("numberOfTapsRequired", int("numberOfTapsRequired", 1)?),
            "longPressGesture" => {
                d.put("numberOfTapsRequired", int("numberOfTapsRequired", 0)?);
                d.put("minimumPressDuration", V::real(g.get("minimumPressDuration").map(|s| num(s, "minimumPressDuration")).transpose()?.unwrap_or(0.5)));
                d.put("allowableMovement", V::real(g.get("allowableMovement").map(|s| num(s, "allowableMovement")).transpose()?.unwrap_or(10.0)));
            }
            "swipeGesture" => d.put("direction", int("direction", 1)?),
            _ => {}
        }
        Ok(d.done(&self.sizes))
    }

    /// An interface controller's dictionary
    fn controller(&mut self, el: &'a El, ctx: &'static str) -> R<V> {
        let vars = self.variations(el)?;
        let v = &vars[..];
        let mut d = D::new(ctx);
        match el.tag.as_str() {
            "hostingController" => self.check(el, &["identifier", "customClass"])?,
            _ => self.check(el, &["identifier", "title", "contentMode", "backgroundImage", "spacing", "hidesWhenLoading", "alwaysBounce", "fullBounds", "fullScreen", "customClass"])?,
        }
        if let Some(cls) = swift_class(self.ctx, el) {
            d.put("controllerClass", V::s(&cls));
        }
        self.text_attr(&mut d, el, v, "title")?;
        self.real_attr(&mut d, el, v, "spacing", "spacing", None)?;
        self.enum_attr(&mut d, el, v, "contentMode", "contentMode", &CONTENT_MODES)?;
        self.attr(&mut d, el, v, "backgroundImage", "image", &|raw, _, _| Ok(Some(Self::image(raw))))?;
        self.bool_attr(&mut d, el, v, "hidesWhenLoading", "hidesWhenLoading", true)?;
        for k in ["alwaysBounce", "fullBounds", "fullScreen"] {
            self.bool_attr(&mut d, el, v, k, k, false)?;
        }
        self.color_child(&mut d, el, v, "backgroundColor", "color")?;
        if let Some(m) = Self::keyed(el, "margins") {
            d.put("margins", self.margins(m)?);
        }
        if let Some(m) = Self::keyed(el, "menu") {
            let mut menu = D::new("menu");
            let items = m.find("items").map_or(&[][..], |i| &i.kids[..]).iter().map(|i| self.menu_item(i)).collect::<R<_>>()?;
            menu.put("items", V::Array(items));
            d.put("menu", menu.done(&self.sizes));
        }
        let items = self.items(el)?;
        if !matches!(&items, V::Array(a) if a.is_empty()) {
            d.put("items", items);
        }
        self.unknown_kids(el, &["items", "connections", "variation", "color", "edgeInsets", "menu", "notificationCategory"])?;
        Ok(d.done(&self.sizes))
    }

    fn menu_item(&self, m: &'a El) -> R<V> {
        self.check(m, &["title", "icon", "image"])?;
        let mut d = D::new("menuitem");
        self.connections(&mut d, m)?;
        if let Some(t) = m.get("title") {
            d.put("title", Self::locstr(m, m.get("id").unwrap_or(""), "title", t, None));
        }
        match (m.get("icon"), m.get("image")) {
            (Some(icon), _) => match MENU_ICONS.iter().position(|i| *i == icon) {
                Some(i) => d.put("image", V::Int(i as i64)),
                None => return self.refuse(format!("menu item icon {icon:?}")),
            },
            (None, Some(img)) => d.put("image", Self::image(img)),
            _ => {}
        }
        Ok(d.done(&self.sizes))
    }
}

fn segue_dests(c: &El) -> Vec<&str> {
    c.iter_tag("segue").into_iter().filter_map(|s| s.get("destination")).collect()
}

/// A controller's key in "controllers", "root" and segues (ibPlistIdentifierInDocument:)
fn controller_key(el: &El) -> String {
    match el.get("identifier") {
        Some(i) if !i.is_empty() => i.into(),
        _ => format!("controller-{}", el.get("id").unwrap_or("")),
    }
}

/// The key as a value: an identifier is the controller's own string (one object wherever it goes), the
/// controller-<id> fallback a new string each time
fn controller_key_v(el: &El) -> V {
    match el.get("identifier") {
        Some(i) if !i.is_empty() => V::Str(i.into(), Who::Obj(el as *const El as usize)),
        _ => V::s(&controller_key(el)),
    }
}

const CONTROLLERS: [&str; 3] = ["controller", "hostingController", "notificationController"];

/// Compiles a WatchKit storyboard into `dir`/<name>.storyboardc
pub fn compile(ctx: &Ctx, doc: &El, path: &str, dir: &str) -> R<String> {
    compile_sized(ctx, doc, path, dir, order::SIZES, &[])
}

/// `compile` with the size classes in `sizes` order and the controllers inserted in `controllers` order first (both
/// differ between Apple's runs; tests take each golden's)
fn compile_sized(ctx: &Ctx, doc: &El, path: &str, dir: &str, sizes: [usize; 10], order_hint: &[String]) -> R<String> {
    let controllers_order = |c: &El| order_hint.iter().position(|k| *k == controller_key(c)).unwrap_or(usize::MAX);
    let mut w = W { ctx, sizes, doc, path, by_id: HashMap::new(), outlets: HashMap::new(), alert: HashMap::new() };
    let scenes = doc.findall("scenes/scene");
    let mut controllers = vec![];
    for s in &scenes {
        for o in s.find("objects").map_or(&[][..], |o| &o.kids[..]) {
            match o.tag.as_str() {
                t if CONTROLLERS.contains(&t) => controllers.push(o),
                "glanceController" => refuse!("{path}: glance controllers (watchOS 2) aren't something x86Sim's WatchKit compiler knows"),
                "placeholder" | "customObject" => {}
                t => refuse!("{path}: <{t}> scene object isn't something x86Sim's WatchKit compiler knows"),
            }
        }
    }
    for e in doc.iter() {
        if let Some(id) = e.get("id") {
            w.by_id.insert(id, e);
        }
    }
    // outlets from controllers and rows to their items; notification label outlets become flags
    for c in doc.iter().into_iter().filter(|e| CONTROLLERS.contains(&e.tag.as_str()) || e.tag == "tableRow") {
        for o in c.find("connections").map_or(&[][..], |x| &x.kids[..]).iter().filter(|o| o.tag == "outlet") {
            let (p, dest) = (o.get("property").unwrap_or(""), o.get("destination").unwrap_or(""));
            match (c.tag.as_str(), p) {
                ("notificationController", "notificationAlertLabel") => w.alert.insert(dest, "alert"),
                ("notificationController", "notificationTitleLabel") => w.alert.insert(dest, "notificationTitle"),
                ("notificationController", "notificationSubtitleLabel") => w.alert.insert(dest, "notificationSubtitle"),
                _ => w.outlets.insert(dest, p).map(|_| ""),
            };
        }
    }
    // the main interface: the entry point, identified controllers, and what their segues reach
    let mut reach: Vec<&El> = vec![];
    let mut todo: Vec<&El> = vec![];
    if let Some(e) = doc.get("initialViewController").and_then(|i| w.by_id.get(i)) {
        todo.push(e);
    }
    todo.extend(controllers.iter().filter(|c| c.get("identifier").is_some_and(|i| !i.is_empty())));
    while let Some(c) = todo.pop() {
        if c.tag == "notificationController" || reach.iter().any(|r| std::ptr::eq(*r, c)) {
            continue;
        }
        reach.push(c);
        todo.extend(segue_dests(c).iter().filter_map(|d| w.by_id.get(d)).filter(|d| CONTROLLERS.contains(&d.tag.as_str())));
    }
    // the controllers are a set of objects (pointer order, a new one each compile): document order
    reach.sort_by_key(|c| (controllers_order(c), controllers.iter().position(|x| std::ptr::eq(*x, *c))));
    let mut ctrls = vec![];
    for c in &reach {
        let v = w.controller(c, "controller")?;
        ctrls.push((controller_key_v(c), v));
    }
    let mut top = D::new("top");
    top.put("controllers", V::dict(ctrls));
    if let Some(e) = doc.get("initialViewController").and_then(|i| w.by_id.get(i)) {
        // a page-based root: the entry point and the controllers its nextPage relationships chain to
        let mut pages = vec![controller_key_v(e)];
        let mut cur = *e;
        while let Some(next) = cur.find("connections").and_then(|c| c.kids.iter().find(|s| s.tag == "segue" && s.get("relationship") == Some("nextPage"))).and_then(|s| w.by_id.get(s.get("destination").unwrap_or(""))) {
            pages.push(controller_key_v(next));
            cur = next;
        }
        top.put("root", if pages.len() == 1 { pages.pop().unwrap() } else { V::Array(pages) });
    }
    if let Some(t) = W::keyed(doc, "tintColor") {
        top.put("color", w.color(t)?);
    }
    let mut files = vec![("", plist::binary(&top.done(&w.sizes)))];
    // notifications: one category each, by identifier ("default" without one)
    let mut notes: Vec<&El> = controllers.iter().copied().filter(|c| c.tag == "notificationController").collect();
    let cat_id = |n: &El| W::keyed(n, "notificationCategory").and_then(|c| c.get("identifier")).filter(|i| !i.is_empty()).unwrap_or("default").to_string();
    // a set of controllers (pointer order) grouped into a dictionary by category, whose order the categories go in
    notes.sort_by_key(|n| order_hint.iter().position(|k| *k == cat_id(n)).unwrap_or(usize::MAX));
    let ids: Vec<String> = notes.iter().map(|n| cat_id(n)).collect();
    let by_cat = plist::hash_order(&ids.iter().map(|s| s.as_str()).collect::<Vec<_>>(), false, &[]);
    let notes: Vec<&El> = by_cat.into_iter().map(|i| notes[i]).collect();
    if !notes.is_empty() {
        let mut cats = vec![];
        for n in notes {
            let cat_el = W::keyed(n, "notificationCategory");
            let mut cat = D::new("category");
            let mut st = w.controller(n, "ncontroller")?;
            // the static interface's outlets are its labels' flags, not properties
            if let V::Dict(e, _) = &mut st {
                e.retain(|(k, _)| !matches!(k, V::Str(s, _) if s == "property"));
            }
            cat.put("static", st);
            for s in n.find("connections").map_or(&[][..], |c| &c.kids[..]).iter().filter(|s| s.tag == "segue") {
                let key = match s.get("relationship") {
                    Some("dynamicNotificationInterface") => "dynamic",
                    Some("dynamicInteractiveNotificationInterface") => "dynamic-interactive",
                    r => refuse!("{path}: notification segue {r:?} isn't something x86Sim's WatchKit compiler knows"),
                };
                let Some(dest) = s.get("destination").and_then(|d| w.by_id.get(d)) else { refuse!("{path}: notification segue to an unknown controller") };
                let v = w.controller(dest, "controller")?;
                cat.put(key, v);
            }
            let ident = match cat_el {
                Some(c) => {
                    w.check(c, &["identifier", "handlesGrouping", "wantsSashBlur"])?;
                    if c.get("wantsSashBlur") == Some("YES") {
                        cat.put("SPNotificationWantsSashBlur", V::Bool(true));
                    }
                    if c.get("handlesGrouping") == Some("YES") {
                        cat.put("handlesGrouping", V::Bool(true));
                    }
                    if let Some(col) = W::keyed(c, "titleColor") {
                        cat.put("SPNotificationCustomTitleColor", w.color(col)?);
                    }
                    if let Some(col) = W::keyed(c, "sashColor") {
                        cat.put("SPNotificationCustomSashColor", w.color(col)?);
                    }
                    c.get("identifier").filter(|i| !i.is_empty())
                }
                None => None,
            };
            cats.push((ident.map_or(V::c("default"), V::s), cat.done(&w.sizes)));
        }
        files.push(("-notification", plist::binary(&V::Dict(vec![(V::c("categories"), V::dict(cats))], true))));
    }
    let name = Path::new(path).file_stem().map(|s| s.to_string_lossy().into_owned()).unwrap_or_default();
    let sbc = Path::new(dir).join(format!("{name}.storyboardc"));
    let io = |e: std::io::Error| Fail::Crash(super::oserror(&e, &sbc.to_string_lossy()));
    // a new directory each compile: the link that reads it goes by the directory's time
    if sbc.is_dir() {
        std::fs::remove_dir_all(&sbc).map_err(io)?;
    }
    std::fs::create_dir_all(&sbc).map_err(io)?;
    for (suffix, data) in files {
        std::fs::write(sbc.join(format!("{name}{suffix}.plist")), data).map_err(io)?;
    }
    Ok(sbc.to_string_lossy().into_owned())
}

/// Whether a .storyboardc is a WatchKit one (property lists, no nibs or Info.plist)
pub fn is_watch(sbc: &Path) -> bool {
    !sbc.join("Info.plist").exists() && std::fs::read_dir(sbc).is_ok_and(|d| d.flatten().all(|e| e.path().extension().is_some_and(|x| x == "plist")))
}

/// The link of WatchKit .storyboardcs (IBPepperDocumentLinker): each kind of plist re-read and merged into one,
/// written to `out`/<the .storyboardc's .lproj, else Base.lproj>/
pub fn link(out: &Path, sources: &[&Path]) -> std::io::Result<()> {
    let bad = |m: String| std::io::Error::new(std::io::ErrorKind::InvalidData, m);
    // (lproj, file name) -> merged top-level entries
    let mut merged: Vec<((String, String), Vec<(V, V)>)> = vec![];
    let mut files = 0;
    for src in sources {
        let parent = src.parent().and_then(|p| p.file_name()).map(|n| n.to_string_lossy().into_owned()).filter(|n| n.ends_with(".lproj")).unwrap_or("Base.lproj".into());
        let mut names: Vec<_> = std::fs::read_dir(src)?.flatten().map(|e| e.file_name().to_string_lossy().into_owned()).collect();
        names.sort();
        for name in names {
            let data = std::fs::read(src.join(&name))?;
            files += 1;
            let Some(V::Dict(top, _)) = plist::read(&data, files << 32) else { return Err(bad(format!("{}: not a binary property list", src.join(&name).display()))) };
            // entries as the re-read (full-size) dictionaries enumerate them
            let iterate = |d: Vec<(V, V)>| -> Vec<(V, V)> {
                let keys: Vec<&str> = d.iter().map(|(k, _)| if let V::Str(s, _) = k { s.as_str() } else { "" }).collect();
                plist::hash_order(&keys, true, &[]).into_iter().map(|i| d[i].clone()).collect()
            };
            let top = iterate(top);
            let slot = match merged.iter().position(|(k, _)| *k == (parent.clone(), name.clone())) {
                Some(i) => i,
                None => {
                    merged.push(((parent.clone(), name.clone()), vec![]));
                    merged.len() - 1
                }
            };
            let entries = &mut merged[slot].1;
            let table = if name.ends_with("-notification.plist") { "categories" } else { "controllers" };
            // the table first (merged entry by entry), then the other keys as they come
            let pos = entries.iter().position(|(k, _)| matches!(k, V::Str(s, _) if s == table));
            let mut add: Vec<(V, V)> = match top.iter().find(|(k, _)| matches!(k, V::Str(s, _) if s == table)) {
                Some((_, V::Dict(d, _))) => iterate(d.clone()),
                _ => vec![],
            };
            match pos {
                Some(i) => {
                    if let V::Dict(d, _) = &mut entries[i].1 {
                        if let Some((k, _)) = add.iter().find(|(k, _)| d.iter().any(|(x, _)| matches!((x, k), (V::Str(a, _), V::Str(b, _)) if a == b))) {
                            return Err(bad(format!("Multiple interface controllers have the identifier {k:?}")));
                        }
                        d.append(&mut add);
                    }
                }
                None => entries.insert(0, (V::c(table), V::Dict(add, false))),
            }
            for (k, v) in top.into_iter().filter(|(k, _)| !matches!(k, V::Str(s, _) if s == table)) {
                match entries.iter_mut().find(|(x, _)| matches!((x, &k), (V::Str(a, _), V::Str(b, _)) if a == b)) {
                    Some(e) => e.1 = v,
                    None => entries.push((k, v)),
                }
            }
        }
    }
    for ((lproj, name), entries) in merged {
        let dir = out.join(lproj);
        std::fs::create_dir_all(&dir)?;
        std::fs::write(dir.join(name), plist::binary(&V::Dict(entries, false)))?;
    }
    Ok(())
}

#[cfg(test)]
mod tests;
