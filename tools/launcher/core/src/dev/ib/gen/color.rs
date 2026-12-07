//! Colors, fonts and images as Apple's ibtool archives them
use super::{gen_refuse, G, R};
use crate::dev::py::{f32_of, fmt_g};
use crate::dev::xmltree::El;

/// A color's sRGB (or gray) components
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum C {
    White(f64, f64),
    Rgba(f64, f64, f64, f64),
    /// converted by ColorSync: float32 components, no document doubles
    Conv(f64, f64, f64, f64),
    /// a gray converted to the sRGB gray curve: float32 white, no document double
    WhiteConv(f64, f64),
}

/// UIKit's system colors in the light appearance, as Apple's ibtool 27.2 archives them when the document lists no
/// value for them (read from its compile of a probe document naming each)
const SYSTEM: &[(&str, C)] = &[
    ("clearColor", C::White(0.0, 0.0)),
    ("whiteColor", C::White(1.0, 1.0)),
    ("blackColor", C::White(0.0, 1.0)),
    ("darkTextColor", C::White(0.0, 1.0)),
    ("lightTextColor", C::White(1.0, 0.6)),
    ("groupTableViewBackgroundColor", C::Rgba(0.9490196078, 0.9490196078, 0.968627451, 1.0)),
    ("tableCellGroupedBackgroundColor", C::White(1.0, 1.0)),
    ("tableCellPlainBackgroundColor", C::White(1.0, 1.0)),
    ("systemBackgroundColor", C::White(1.0, 1.0)),
    ("secondarySystemBackgroundColor", C::Rgba(0.9490196078, 0.9490196078, 0.968627451, 1.0)),
    ("tertiarySystemBackgroundColor", C::White(1.0, 1.0)),
    ("systemGroupedBackgroundColor", C::Rgba(0.9490196078, 0.9490196078, 0.968627451, 1.0)),
    ("secondarySystemGroupedBackgroundColor", C::White(1.0, 1.0)),
    ("tertiarySystemGroupedBackgroundColor", C::Rgba(0.9490196078, 0.9490196078, 0.968627451, 1.0)),
    ("labelColor", C::White(0.0, 1.0)),
    ("secondaryLabelColor", C::Rgba(0.2352941176, 0.2352941176, 0.262745098, 0.6)),
    ("tertiaryLabelColor", C::Rgba(0.2352941176, 0.2352941176, 0.262745098, 0.2980392157)),
    ("quaternaryLabelColor", C::Rgba(0.2352941176, 0.2352941176, 0.262745098, 0.1764705882)),
    ("placeholderTextColor", C::Rgba(0.2352941176, 0.2352941176, 0.262745098, 0.2980392157)),
    ("separatorColor", C::Rgba(0.2352941176, 0.2352941176, 0.262745098, 0.12)),
    ("opaqueSeparatorColor", C::Rgba(0.7764705882, 0.7764705882, 0.7843137255, 1.0)),
    ("linkColor", C::Rgba(0.0, 0.4784313725, 1.0, 1.0)),
    ("systemFillColor", C::Rgba(0.4705882353, 0.4705882353, 0.5019607843, 0.2)),
    ("secondarySystemFillColor", C::Rgba(0.4705882353, 0.4705882353, 0.5019607843, 0.16)),
    ("tertiarySystemFillColor", C::Rgba(0.462745098, 0.462745098, 0.5019607843, 0.12)),
    ("quaternarySystemFillColor", C::Rgba(0.4549019608, 0.4549019608, 0.5019607843, 0.08)),
    ("systemRedColor", C::Rgba(1.0, 0.2196078431, 0.2352941176, 1.0)),
    ("systemGreenColor", C::Rgba(0.2039215686, 0.7803921569, 0.3490196078, 1.0)),
    ("systemBlueColor", C::Rgba(0.0, 0.5333333333, 1.0, 1.0)),
    ("systemOrangeColor", C::Rgba(1.0, 0.5529411765, 0.1568627451, 1.0)),
    ("systemYellowColor", C::Rgba(1.0, 0.8, 0.0, 1.0)),
    ("systemPinkColor", C::Rgba(1.0, 0.1764705882, 0.3333333333, 1.0)),
    ("systemPurpleColor", C::Rgba(0.7960784314, 0.1882352941, 0.8784313725, 1.0)),
    ("systemTealColor", C::Rgba(0.0, 0.7647058824, 0.8156862745, 1.0)),
    ("systemIndigoColor", C::Rgba(0.3803921569, 0.3333333333, 0.9607843137, 1.0)),
    ("systemBrownColor", C::Rgba(0.6745098039, 0.4980392157, 0.368627451, 1.0)),
    ("systemMintColor", C::Rgba(0.0, 0.7843137255, 0.7019607843, 1.0)),
    ("systemCyanColor", C::Rgba(0.0, 0.7529411765, 0.9098039216, 1.0)),
    ("systemGrayColor", C::Rgba(0.5568627451, 0.5568627451, 0.5764705882, 1.0)),
    ("systemGray2Color", C::Rgba(0.6823529412, 0.6823529412, 0.6980392157, 1.0)),
    ("systemGray3Color", C::Rgba(0.7803921569, 0.7803921569, 0.8, 1.0)),
    ("systemGray4Color", C::Rgba(0.8196078431, 0.8196078431, 0.8392156863, 1.0)),
    ("systemGray5Color", C::Rgba(0.8980392157, 0.8980392157, 0.9176470588, 1.0)),
    ("systemGray6Color", C::Rgba(0.9490196078, 0.9490196078, 0.968627451, 1.0)),
    ("tintColor", C::Rgba(0.0, 0.5333333333, 1.0, 1.0)),
    ("viewFlipsideBackgroundColor", C::Rgba(0.1215686275, 0.1294117647, 0.1411764706, 1.0)),
    ("scrollViewTexturedBackgroundColor", C::Rgba(0.4352941176, 0.4431372549, 0.4745098039, 1.0)),
    ("underPageBackgroundColor", C::Rgba(0.7098039216, 0.7176470588, 0.7411764706, 1.0)),
    ("tableBackgroundColor", C::White(1.0, 1.0)),
];

/// Primaries -> XYZ (D50-adapted, as ColorSync's profiles carry them) for the RGB spaces documents use
fn to_xyz(space: &str) -> Option<([[f64; 3]; 3], fn(f64) -> f64)> {
    fn srgb(v: f64) -> f64 {
        if v <= 0.04045 {
            v / 12.92
        } else {
            ((v + 0.055) / 1.055).powf(2.4)
        }
    }
    fn g18(v: f64) -> f64 {
        v.max(0.0).powf(1.8)
    }
    // sRGB / Display P3 share the sRGB transfer curve and D65; Generic RGB (calibratedRGB) is gamma 1.8, D65
    const D65: (f64, f64) = (0.3127, 0.3290);
    match space {
        "sRGB" | "deviceRGB" => Some((rgb_xyz([(0.64, 0.33), (0.30, 0.60), (0.15, 0.06)], D65), srgb)),
        "displayP3" => Some((rgb_xyz([(0.680, 0.320), (0.265, 0.690), (0.150, 0.060)], D65), srgb)),
        "calibratedRGB" => Some((rgb_xyz([(0.630, 0.340), (0.295, 0.605), (0.155, 0.077)], D65), g18)),
        _ => None,
    }
}

/// A document double as Apple keeps it: ten significant digits
fn t10(v: f64) -> f64 {
    fmt_g(v, 10).parse().unwrap_or(v)
}

/// The RGB -> XYZ matrix of a space from its primaries' and white's chromaticities
fn rgb_xyz(p: [(f64, f64); 3], w: (f64, f64)) -> [[f64; 3]; 3] {
    let xyz = |(x, y): (f64, f64)| [x / y, 1.0, (1.0 - x - y) / y];
    let (r, g, b) = (xyz(p[0]), xyz(p[1]), xyz(p[2]));
    let m = [[r[0], g[0], b[0]], [r[1], g[1], b[1]], [r[2], g[2], b[2]]];
    let wv = xyz(w);
    let i = inv3(m);
    let s = [0, 1, 2].map(|k| i[k][0] * wv[0] + i[k][1] * wv[1] + i[k][2] * wv[2]);
    [0, 1, 2].map(|row| [0, 1, 2].map(|c| m[row][c] * s[c]))
}

/// Linear Display P3 -> linear sRGB as Xcode 27.2's ibtool (ColorSync) converts: measured from its output for 40
/// colors (within 2e-7 of it there; the matrix from the primaries is up to 6e-5 off, ColorSync's own derivation and
/// float rounding are not known, so its last bits still differ)
const DISPLAY_P3: [[f64; 3]; 3] = [
    [1.225002990, -0.224975542, -0.000027233],
    [-0.042092207, 1.042070998, 0.000021465],
    [-0.019624920, -0.078609955, 1.098235250],
];

fn mul3(a: [[f64; 3]; 3], b: [[f64; 3]; 3]) -> [[f64; 3]; 3] {
    [0, 1, 2].map(|i| [0, 1, 2].map(|j| (0..3).map(|k| a[i][k] * b[k][j]).sum()))
}

fn inv3(m: [[f64; 3]; 3]) -> [[f64; 3]; 3] {
    let d = m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0]) + m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]);
    let c = |a: usize, b: usize, c_: usize, d_: usize| m[a][b] * m[c_][d_] - m[a][d_] * m[c_][b];
    [
        [c(1, 1, 2, 2) / d, -c(0, 1, 2, 2) / d, c(0, 1, 1, 2) / d],
        [-c(1, 0, 2, 2) / d, c(0, 0, 2, 2) / d, -c(0, 0, 1, 2) / d],
        [c(1, 0, 2, 1) / d, -c(0, 0, 2, 1) / d, c(0, 0, 1, 1) / d],
    ]
}

/// An RGB color in `space` as extended sRGB (ColorSync's conversion; components may leave 0...1)
pub(crate) fn to_srgb(space: &str, rgb: [f64; 3]) -> Option<[f64; 3]> {
    let (m, lin) = to_xyz(space)?;
    let l = rgb.map(|v| v.signum() * lin(v.abs()));
    let (s, _) = to_xyz("sRGB").unwrap();
    let m = if space == "displayP3" { DISPLAY_P3 } else { mul3(inv3(s), m) };
    let lin_s = [0, 1, 2].map(|i| m[i][0] * l[0] + m[i][1] * l[1] + m[i][2] * l[2]);
    let enc = |v: f64| {
        let a = v.abs();
        v.signum() * if a <= 0.0031308 { a * 12.92 } else { 1.055 * a.powf(1.0 / 2.4) - 0.055 }
    };
    Some(lin_s.map(enc))
}

impl<'a> G<'a> {
    fn res_color(&self, kind: &str, name: &str) -> Option<&'a El> {
        let res = self.doc.find("resources")?;
        res.kids.iter().filter(|e| e.tag == kind && e.get("name") == Some(name)).last().and_then(|e| e.find("color"))
    }

    /// The components of an inline <color> (no system / named reference)
    fn components(&self, el: &'a El) -> R<C> {
        let n = |k: &str| -> R<f64> {
            match self.num(el, k)? {
                Some(v) => Ok(v),
                None => gen_refuse!("{}: <color> without {k}", self.path),
            }
        };
        let cs = self.a(el, "colorSpace").unwrap_or("");
        let space = if cs == "custom" { self.a(el, "customColorSpace").unwrap_or("") } else { cs };
        if el.has("white") {
            let (w, a) = (n("white")?, n("alpha")?);
            return Ok(match space {
                "genericGamma22GrayColorSpace" | "deviceWhite" => C::White(t10(w), t10(a)),
                // the plain calibratedWhite space (not "custom"): in a color-matched document, the gamma 1.8 gray
                // on the sRGB curve (0.5 -> 0.5723); else a gray as the document says it
                "calibratedWhite" if cs == "calibratedWhite" && self.doc.get("colorMatched") == Some("YES") => {
                    let l = w.powf(1.8);
                    let s = if l <= 0.0031308 { 12.92 * l } else { 1.055 * l.powf(1.0 / 2.4) - 0.055 };
                    C::WhiteConv(s, a)
                }
                "calibratedWhite" if cs == "calibratedWhite" => C::White(w, a),
                // calibrated (gamma 1.8) gray: Apple archives an RGB color with the white repeated
                "calibratedWhite" => {
                    let w = fmt_g(f32_of(w), 10).parse().unwrap();
                    C::Rgba(w, w, w, fmt_g(a, 10).parse().unwrap())
                }
                _ => gen_refuse!("{}: the gray color space {space:?} isn't something x86Sim's ibtool compiles yet", self.path),
            });
        }
        let (r, g, b, a) = (n("red")?, n("green")?, n("blue")?, n("alpha")?);
        if space == "sRGB" {
            return Ok(C::Rgba(r, g, b, a));
        }
        let a = t10(a);
        match to_srgb(space, [r, g, b]) {
            Some([r, g, b]) => Ok(C::Conv(r, g, b, a)),
            None => gen_refuse!("{}: the color space {space:?} isn't something x86Sim's ibtool compiles yet", self.path),
        }
    }

    /// The component keys of a UIColor
    fn put_components(&mut self, c: usize, spec: C) {
        match spec {
            C::White(w, al) | C::WhiteConv(w, al) => {
                let w = if matches!(spec, C::WhiteConv(..)) { f32_of(w) } else { w };
                self.i(c, "UIColorComponentCount", 2);
                self.f32(c, "UIWhite", w);
                if f32_of(w) != w {
                    self.f64(c, "UIWhite-Double", w);
                }
                self.f32(c, "UIAlpha", al);
                if f32_of(al) != al {
                    self.f64(c, "UIAlpha-Double", al);
                }
                let t = if al == 1.0 { fmt_g(w, 3) } else { format!("{} {}", fmt_g(w, 3), fmt_g(al, 3)) };
                self.set(c, "NSWhite", super::Val::Data(t.into_bytes()));
                self.i(c, "NSColorSpace", 4);
            }
            C::Rgba(r, g, bl, al) | C::Conv(r, g, bl, al) => {
                let conv = matches!(spec, C::Conv(..));
                self.i(c, "UIColorComponentCount", 4);
                for (k, v) in [("UIRed", r), ("UIGreen", g), ("UIBlue", bl), ("UIAlpha", al)] {
                    self.f32(c, k, v);
                    if !conv && f32_of(v) != v || conv && k == "UIAlpha" && f32_of(v) != v {
                        self.f64(c, &format!("{k}-Double"), v);
                    }
                }
                let comps: &[f64] = if al == 1.0 { &[r, g, bl] } else { &[r, g, bl, al] };
                let t = comps.iter().map(|v| fmt_g(if conv { f32_of(*v) } else { *v }, 3)).collect::<Vec<_>>().join(" ");
                self.set(c, "NSRGB", super::Val::Data(t.into_bytes()));
                self.i(c, "NSColorSpace", 2);
            }
        }
    }

    fn system_spec(&self, name: &str) -> R<C> {
        // UIKit's own value wins over the one the document lists (an older Xcode's: separatorColor's alpha was 0.29)
        if let Some((_, c)) = SYSTEM.iter().find(|(n, _)| *n == name) {
            if let Some(el) = self.res_color("systemColor", name) {
                self.take(el);
                self.skip(el, &el.attrs.iter().map(|(k, _)| k.as_str()).collect::<Vec<_>>());
                for k in &el.kids {
                    self.take(k);
                    self.skip(k, &k.attrs.iter().map(|(k, _)| k.as_str()).collect::<Vec<_>>());
                }
            }
            return Ok(*c);
        }
        if let Some(el) = self.res_color("systemColor", name) {
            let c = self.components(el)?;
            self.take(el);
            // Apple rounds the document's system color doubles to ten significant digits
            let t = |v: f64| fmt_g(v, 10).parse::<f64>().unwrap();
            return Ok(match c {
                C::Rgba(r, g, b, a) => C::Rgba(t(r), t(g), t(b), t(a)),
                o => o,
            });
        }
        match SYSTEM.iter().find(|(n, _)| *n == name) {
            Some((_, c)) => Ok(*c),
            None => gen_refuse!("{}: the system color {name} isn't one x86Sim's ibtool knows", self.path),
        }
    }

    /// A <color> element (keyed or not) as a pooled UIColor
    pub fn color(&mut self, el: &'a El) -> R<usize> {
        let c = self.color_inner(el)?;
        // a pooled color's attributes were checked when it was first made
        self.skip(el, &el.attrs.iter().map(|(k, _)| k.as_str()).collect::<Vec<_>>());
        Ok(c)
    }

    fn color_inner(&mut self, el: &'a El) -> R<usize> {
        self.take(el);
        self.a(el, "key");
        let sys = self.a(el, "systemColor").or_else(|| self.a(el, "xcode11CocoaTouchSystemColor")).or_else(|| self.a(el, "cocoaTouchSystemColor"));
        if let Some(name) = sys {
            // the newer name wins; the older one is the fallback for old tools
            self.a(el, "cocoaTouchSystemColor");
            self.a(el, "xcode11CocoaTouchSystemColor");
            let key = format!("sys|{name}");
            if let Some(&o) = self.colors.get(&key) {
                return Ok(o);
            }
            let spec = self.system_spec(name)?;
            let c = self.obj("UIColor");
            self.s(c, "UISystemColorName", name);
            self.put_components(c, spec);
            self.colors.insert(key, c);
            return Ok(c);
        }
        // gamma 2.2 or calibrated white 1, black and clear are UIKit's cached whiteColor, blackColor and clearColor
        let gray22 = self.a(el, "customColorSpace") == Some("genericGamma22GrayColorSpace");
        if gray22 || el.get("colorSpace") == Some("calibratedWhite") {
            let (w, a) = (self.num(el, "white")?, self.num(el, "alpha")?);
            let named = match (w, a) {
                (Some(1.0), Some(1.0)) => Some("whiteColor"),
                (Some(0.0), Some(0.0)) => Some("clearColor"),
                (Some(0.0), Some(1.0)) => Some("blackColor"),
                _ => None,
            };
            if let Some(n) = named {
                self.a(el, "colorSpace");
                return self.system(n);
            }
        }
        if let Some(name) = self.a(el, "name") {
            self.a(el, "catalog");
            let key = format!("named|{name}");
            if let Some(&o) = self.colors.get(&key) {
                return Ok(o);
            }
            let c = self.obj("UIColor");
            self.s(c, "UIDynamicCatalogName", name);
            self.flag(c, "UIDynamicCatalogUseNibBundle", true);
            match self.res_color("namedColor", name) {
                Some(rc) => {
                    self.take(rc);
                    let spec = if rc.has("systemColor") || rc.has("cocoaTouchSystemColor") {
                        let n = self.a(rc, "systemColor").or_else(|| self.a(rc, "cocoaTouchSystemColor")).unwrap();
                        self.system_spec(n)?
                    } else {
                        self.components(rc)?
                    };
                    self.put_components(c, spec);
                }
                None => gen_refuse!("{}: the named color {name} has no value in the document", self.path),
            }
            self.colors.insert(key, c);
            return Ok(c);
        }
        // components are rounded to ten digits, except that a xib keeps one a float32 holds exactly (no -Double)
        let xib = !self.doc.get("type").is_some_and(|t| t.contains("Storyboard"));
        let t = |v: f64| if xib && f32_of(v) == v { v } else { t10(v) };
        let spec = match self.components(el)? {
            C::Rgba(r, g, b, a) => C::Rgba(t(r), t(g), t(b), t(a)),
            o => o,
        };
        let key = format!("{spec:?}");
        if let Some(&o) = self.colors.get(&key) {
            return Ok(o);
        }
        let c = self.obj("UIColor");
        self.put_components(c, spec);
        self.colors.insert(key, c);
        Ok(c)
    }

    /// The keyed <color> of an element, if any
    pub fn color_key(&mut self, el: &'a El, key: &str) -> R<Option<usize>> {
        match el.kids.iter().find(|k| k.tag == "color" && k.get("key") == Some(key)) {
            Some(c) => Ok(Some(self.color(c)?)),
            None => Ok(None),
        }
    }

    // ------------------------------------------------------------ fonts

    /// A <fontDescription> as a pooled UIFont
    pub fn font(&mut self, fd: &'a El) -> R<usize> {
        self.take(fd);
        self.a(fd, "key");
        let attrs: Vec<String> = fd.attrs.iter().filter(|(k, _)| k != "key").map(|(k, v)| format!("{k}={v}")).collect();
        let key = attrs.join("|");
        if let Some(&o) = self.fonts.get(&key) {
            self.skip(fd, &fd.attrs.iter().map(|(k, _)| k.as_str()).collect::<Vec<_>>());
            return Ok(o);
        }
        let f = self.font_new(fd)?;
        self.fonts.insert(key, f);
        Ok(f)
    }

    fn font_new(&mut self, fd: &'a El) -> R<usize> {
        if let Some(style) = self.a(fd, "style") {
            let Some(&(_, name, traits, size)) = TEXT_STYLES.iter().find(|s| s.0 == style) else {
                if !style.starts_with("UICTFontTextStyle") {
                    gen_refuse!("{}: the text style {style} isn't something x86Sim's ibtool compiles yet", self.path)
                }
                // a style UIKit does not have: Apple archives an empty system font
                let f = self.obj("UIFont");
                self.nil(f, "UIFontName");
                let d = self.obj("UIFontDescriptor");
                self.nil(d, "UIFontDescriptorAttributes");
                self.i(d, "UIFontDescriptorOptions", 0);
                self.r(f, "UIFontDescriptor", d);
                self.f64(f, "UIFontPointSize", 0.0);
                self.nil(f, "UIFontTextStyleForScaling");
                self.f64(f, "UIFontPointSizeForScaling", 0.0);
                self.f64(f, "UIFontMaximumPointSizeAfterScaling", 0.0);
                self.i(f, "UIFontTraits", 0);
                self.flag(f, "UISystemFont", false);
                self.nil(f, "NSName");
                self.f64(f, "NSSize", 0.0);
                return Ok(f);
            };
            let f = self.obj("UIFont");
            self.s(f, "UIFontName", name);
            self.s(f, "UIIBTextStyle", style);
            self.f64(f, "UIFontPointSize", 0.0);
            self.font_tail(f, name, size, traits, true);
            return Ok(f);
        }
        let size = self.num(fd, "pointSize")?.unwrap_or(17.0);
        self.system_font(fd, size)
    }

    /// The system font at `size` (a button's default), or a <fontDescription>'s custom / system font
    pub fn system_font(&mut self, fd: &'a El, size: f64) -> R<usize> {
        if let Some(name) = self.a(fd, "name") {
            self.a(fd, "family");
            let f = self.obj("UIFont");
            self.s(f, "UIFontName", name);
            let desc = self.obj("UIFontDescriptor");
            let (kn, vn) = (self.string("NSFontNameAttribute"), self.string(name));
            let (ks, vs) = (self.string("NSFontSizeAttribute"), self.number_f(size));
            let attrs = self.dict("NSDictionary", &[(kn, vn), (ks, vs)]);
            self.r(desc, "UIFontDescriptorAttributes", attrs);
            self.i(desc, "UIFontDescriptorOptions", 2147483648);
            self.r(f, "UIFontDescriptor", desc);
            self.f64(f, "UIFontPointSize", size);
            self.font_tail(f, name, size, 0, false);
            return Ok(f);
        }
        let ty = self.a(fd, "type").unwrap_or("system");
        let weight = self.a(fd, "weight");
        let (name, usage, override_, traits) = match (ty, weight) {
            ("system", None | Some("regular")) => (".SFUI-Regular", "CTFontRegularUsage", None, 0),
            ("system", Some("bold")) => (".SFUI-Bold", "CTFontEmphasizedUsage", Some("CTFontBoldUsage"), 2),
            ("system", Some(w)) => match WEIGHTS.iter().find(|x| x.0 == w) {
                Some(&(_, n, u, t)) => (n, u, None, t),
                None => gen_refuse!("{}: the font weight {w} isn't something x86Sim's ibtool compiles yet", self.path),
            },
            ("boldSystem", _) => (".SFUI-Bold", "CTFontEmphasizedUsage", Some("CTFontBoldUsage"), 2),
            ("italicSystem", _) => gen_refuse!("{}: italic system fonts aren't something x86Sim's ibtool compiles yet", self.path),
            _ => gen_refuse!("{}: the font type {ty} isn't something x86Sim's ibtool compiles yet", self.path),
        };
        let f = self.obj("UIFont");
        self.s(f, "UIFontName", name);
        let desc = self.obj("UIFontDescriptor");
        let mut pairs = vec![];
        let k = self.string("NSCTFontUIUsageAttribute");
        let v = self.string(usage);
        pairs.push((k, v));
        if let Some(ov) = override_ {
            let k = self.string("NSCTFontUIUsageOverrideAttribute");
            let v = self.string(ov);
            pairs.push((k, v));
        }
        let k = self.string("NSFontSizeAttribute");
        let v = self.number_f(size);
        pairs.push((k, v));
        let attrs = self.dict(if override_.is_some() { "NSMutableDictionary" } else { "NSDictionary" }, &pairs);
        self.r(desc, "UIFontDescriptorAttributes", attrs);
        self.i(desc, "UIFontDescriptorOptions", 2147517444);
        self.r(f, "UIFontDescriptor", desc);
        self.f64(f, "UIFontPointSize", size);
        self.font_tail(f, name, size, traits, true);
        Ok(f)
    }

    fn font_tail(&mut self, f: usize, name: &str, size: f64, traits: i64, system: bool) {
        self.nil(f, "UIFontTextStyleForScaling");
        self.f64(f, "UIFontPointSizeForScaling", 0.0);
        self.f64(f, "UIFontMaximumPointSizeAfterScaling", 0.0);
        self.i(f, "UIFontTraits", traits);
        self.flag(f, "UISystemFont", system);
        self.s(f, "NSName", name);
        self.f64(f, "NSSize", size);
    }

    /// A text style's font as UIKit resolves it at the default content size (a list content configuration's): the
    /// style's face at UIKit's size, its descriptor naming the size category, the style and the size
    pub fn resolved_style_font(&mut self, style: &str) -> R<usize> {
        let (Some(&(_, name, traits, ns)), Some(size)) = (TEXT_STYLES.iter().find(|s| s.0 == style), text_style_size(style)) else {
            gen_refuse!("{}: the text style {style} isn't one x86Sim's ibtool knows", self.path)
        };
        let f = self.obj("UIFont");
        self.s(f, "UIFontName", name);
        let desc = self.obj("UIFontDescriptor");
        let (kc, vc) = (self.string("NSCTFontSizeCategoryAttribute"), self.number_i(3));
        let (ku, vu) = (self.string("NSCTFontUIUsageAttribute"), self.string(style));
        let (ks, vs) = (self.string("NSFontSizeAttribute"), self.number_f(size));
        let attrs = self.dict("NSDictionary", &[(kc, vc), (ku, vu), (ks, vs)]);
        self.r(desc, "UIFontDescriptorAttributes", attrs);
        self.i(desc, "UIFontDescriptorOptions", 2147517444);
        self.r(f, "UIFontDescriptor", desc);
        self.f64(f, "UIFontPointSize", size);
        self.font_tail(f, name, ns, traits, true);
        Ok(f)
    }

    /// The regular system font at `size`, pooled like a document's
    pub fn default_font(&mut self, size: f64) -> R<usize> {
        let el: &'static El = Box::leak(Box::new(El { tag: "fontDescription".into(), attrs: vec![("type".into(), "system".into()), ("pointSize".into(), crate::dev::py::fmt_g(size, 6))], ..Default::default() }));
        self.font(el)
    }

    // ------------------------------------------------------------ images

    /// The size of a catalog image the document lists
    fn image_size(&self, name: &str) -> (f64, f64) {
        let Some(res) = self.doc.find("resources") else { return (1.0, 1.0) };
        match res.kids.iter().find(|e| e.tag == "image" && e.get("name") == Some(name)) {
            Some(e) => {
                self.take(e);
                self.skip(e, &["name", "width", "height", "catalog"]);
                (1.0, 1.0)
            }
            None => (1.0, 1.0),
        }
    }

    /// A UIImageNibPlaceholder (pooled by name): an SF Symbol (catalog="system") is 0 x 0, a catalog image 1 x 1
    pub fn image(&mut self, name: &str, symbol: bool) -> usize {
        let key = format!("{symbol}|{name}");
        if let Some(&o) = self.images.get(&key) {
            return o;
        }
        let (w, h) = if symbol { (0.0, 0.0) } else { self.image_size(name) };
        let o = self.obj("UIImageNibPlaceholder");
        self.f32(o, "UIImageWidth", w);
        self.f32(o, "UIImageHeight", h);
        self.s(o, "UIResourceName", name);
        if symbol {
            self.s(o, "UISystemSymbolResourceName", name);
        } else {
            self.nil(o, "UISystemSymbolResourceName");
        }
        self.nil(o, "UISymbolImageConfiguration");
        self.nil(o, "UIResourceCatalogName");
        self.images.insert(key, o);
        o
    }

    /// An <imageReference>: its image, an SF Symbol's with its scale (a configuration of the scale alone)
    pub fn image_reference(&mut self, el: &'a El) -> R<usize> {
        let Some(name) = self.a(el, "image") else { gen_refuse!("{}: an <imageReference> without an image", self.path) };
        let symbol = self.a(el, "catalog") == Some("system");
        let scale = match self.a(el, "symbolScale") {
            None => return Ok(self.image(name, symbol)),
            Some("default") => -1,
            Some("unspecified") => 0,
            Some("small") => 1,
            Some("medium") => 2,
            Some("large") => 3,
            Some(v) => gen_refuse!("{}: symbol scale {v:?} isn't something x86Sim's ibtool compiles yet", self.path),
        };
        let key = format!("{symbol}|{name}|{scale}");
        if let Some(&o) = self.images.get(&key) {
            return Ok(o);
        }
        let o = self.obj("UIImageNibPlaceholder");
        let (w, h) = if symbol { (0.0, 0.0) } else { self.image_size(name) };
        self.f32(o, "UIImageWidth", w);
        self.f32(o, "UIImageHeight", h);
        self.s(o, "UIResourceName", name);
        if symbol {
            self.s(o, "UISystemSymbolResourceName", name);
        } else {
            self.nil(o, "UISystemSymbolResourceName");
        }
        let c = self.obj("UIImageSymbolConfiguration");
        self.i(c, "UISymbolScale", scale);
        self.r(o, "UISymbolImageConfiguration", c);
        self.nil(o, "UIResourceCatalogName");
        self.images.insert(key, o);
        Ok(o)
    }

    /// An element's image attribute (`attr`, with its `catalog`), as an image placeholder
    pub fn image_attr(&mut self, el: &'a El, attr: &str) -> Option<usize> {
        let name = self.a(el, attr)?;
        let symbol = self.a(el, "catalog") == Some("system");
        Some(self.image(name, symbol))
    }
}

/// UICTFontTextStyle -> (font name, traits, NSSize): the sizes ibtool archives (its own reference content size)
const TEXT_STYLES: [(&str, &str, i64, f64); 11] = [
    ("UICTFontTextStyleBody", ".SFUI-Regular", 0, 14.0),
    ("UICTFontTextStyleCallout", ".SFUI-Regular", 0, 13.0),
    ("UICTFontTextStyleSubhead", ".SFUI-Regular", 0, 12.0),
    ("UICTFontTextStyleFootnote", ".SFUI-Regular", 0, 12.0),
    ("UICTFontTextStyleCaption1", ".SFUI-Regular", 0, 11.0),
    ("UICTFontTextStyleCaption2", ".SFUI-Regular", 0, 11.0),
    ("UICTFontTextStyleHeadline", ".SFUI-Semibold", 2, 14.0),
    ("UICTFontTextStyleTitle0", ".SFUI-Regular", 0, 31.0),
    ("UICTFontTextStyleTitle1", ".SFUI-Regular", 0, 25.0),
    ("UICTFontTextStyleTitle2", ".SFUI-Regular", 0, 19.0),
    ("UICTFontTextStyleTitle3", ".SFUI-Regular", 0, 17.0),
];

/// A text style's size at UIKit's default content size (what a label's minimum font size scales)
pub fn text_style_size(style: &str) -> Option<f64> {
    const UIKIT: [(&str, f64); 11] = [
        ("UICTFontTextStyleBody", 17.0),
        ("UICTFontTextStyleCallout", 16.0),
        ("UICTFontTextStyleSubhead", 15.0),
        ("UICTFontTextStyleFootnote", 13.0),
        ("UICTFontTextStyleCaption1", 12.0),
        ("UICTFontTextStyleCaption2", 11.0),
        ("UICTFontTextStyleHeadline", 17.0),
        ("UICTFontTextStyleTitle0", 34.0),
        ("UICTFontTextStyleTitle1", 28.0),
        ("UICTFontTextStyleTitle2", 22.0),
        ("UICTFontTextStyleTitle3", 20.0),
    ];
    UIKIT.iter().find(|s| s.0 == style).map(|s| s.1)
}

/// System font weights -> (font name, usage, traits)
const WEIGHTS: [(&str, &str, &str, i64); 8] = [
    ("ultraLight", ".SFUI-Ultralight", "CTFontUltraLightUsage", 16),
    ("thin", ".SFUI-Thin", "CTFontThinUsage", 4),
    ("light", ".SFUI-Light", "CTFontLightUsage", 8),
    ("medium", ".SFUI-Medium", "CTFontMediumUsage", 0),
    ("semibold", ".SFUI-Semibold", "CTFontDemiUsage", 2),
    ("bold", ".SFUI-Bold", "CTFontEmphasizedUsage", 2),
    ("heavy", ".SFUI-Heavy", "CTFontHeavyUsage", 2),
    ("black", ".SFUI-Black", "CTFontBlackUsage", 2),
];
