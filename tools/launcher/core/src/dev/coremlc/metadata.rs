//! The metadata.json coremlc writes into a compiled model (the model's description for Xcode's model viewer; Core ML
//! itself does not read it). Values and formatting are Apple's (NSJSONSerialization's pretty printing: two-space
//! indent, " : ", escaped "/", an empty array as "[\n\n  ]"). The order of keys is not: coremlc's comes from
//! NSDictionary's hash layout and differs per model; here it is a fixed one (Apple's for DeTeXt's model).
use super::names::{availability, ident};
use super::spec::{ArrayFlex, Feature, ImageFlex, Labels, Model, Range, Type};

/// A JSON value with its keys in order
enum J {
    S(String),
    I(i64),
    A(Vec<J>),
    O(Vec<(&'static str, J)>),
    /// a dictionary with keys from the model (userDefinedMetadata, the layer histogram)
    M(Vec<(String, J)>),
}

fn s(v: impl Into<String>) -> J {
    J::S(v.into())
}

fn quote(v: &str, out: &mut String) {
    out.push('"');
    for c in v.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '/' => out.push_str("\\/"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c if (c as u32) < 0x20 => out.push_str(&format!("\\u{:04x}", c as u32)),
            c => out.push(c),
        }
    }
    out.push('"');
}

fn write(v: &J, depth: usize, out: &mut String) {
    let pad = "  ".repeat(depth + 1);
    let end = "  ".repeat(depth);
    match v {
        J::S(x) => quote(x, out),
        J::I(i) => out.push_str(&i.to_string()),
        J::A(items) => {
            out.push_str("[\n");
            if items.is_empty() {
                out.push('\n');
            }
            for (k, it) in items.iter().enumerate() {
                out.push_str(&pad);
                write(it, depth + 1, out);
                out.push_str(if k + 1 < items.len() { ",\n" } else { "\n" });
            }
            out.push_str(&end);
            out.push(']');
        }
        J::O(_) | J::M(_) => {
            let pairs: Vec<(&str, &J)> = match v {
                J::O(p) => p.iter().map(|(k, v)| (*k, v)).collect(),
                J::M(p) => p.iter().map(|(k, v)| (k.as_str(), v)).collect(),
                _ => unreachable!(),
            };
            out.push_str("{\n");
            if pairs.is_empty() {
                out.push('\n');
            }
            for (k, (key, it)) in pairs.iter().enumerate() {
                out.push_str(&pad);
                quote(key, out);
                out.push_str(" : ");
                write(it, depth + 1, out);
                out.push_str(if k + 1 < pairs.len() { ",\n" } else { "\n" });
            }
            out.push_str(&end);
            out.push('}');
        }
    }
}

fn bool01(b: bool) -> J {
    s(if b { "1" } else { "0" })
}

fn dtype(dt: i64) -> &'static str {
    match dt {
        65600 => "Double",
        131104 => "Int32",
        65552 => "Float16",
        _ => "Float32",
    }
}

fn range_text((lo, hi): Range) -> String {
    if hi < 0 {
        format!("{lo}...")
    } else if lo as i64 == hi {
        lo.to_string()
    } else {
        format!("{lo}...{hi}")
    }
}

fn list<T: ToString>(v: &[T]) -> String {
    format!("[{}]", v.iter().map(ToString::to_string).collect::<Vec<_>>().join(", "))
}

/// One feature's entry of inputSchema / outputSchema
fn schema(f: &Feature) -> J {
    let opt = if f.optional { "?" } else { "" };
    let mut o: Vec<(&'static str, J)> = vec![];
    match &f.ty {
        Type::Int64 | Type::Double | Type::String => {
            let t = match f.ty {
                Type::Int64 => "Int64",
                Type::Double => "Double",
                _ => "String",
            };
            o.push(("isOptional", bool01(f.optional)));
            o.push(("formattedType", s(format!("{t}{opt}"))));
            o.push(("type", s(t)));
            o.push(("name", s(&f.name)));
            o.push(("shortDescription", s(&f.description)));
        }
        Type::Image(i) => {
            let (cs, color) = match i.color {
                10 => ("Grayscale", false),
                40 => ("Grayscale16Half", false),
                30 => ("BGR", true),
                _ => ("RGB", true),
            };
            let kind = if i.color == 40 { "Grayscale16Half" } else if color { "Color" } else { "Grayscale" };
            o.push(("height", s(i.height.to_string())));
            o.push(("colorspace", s(cs)));
            o.push(("isOptional", bool01(f.optional)));
            o.push(("width", s(i.width.to_string())));
            o.push(("isColor", bool01(color)));
            o.push(("formattedType", s(format!("Image ({kind} {} × {}){opt}", i.width, i.height))));
            o.push(("hasSizeFlexibility", bool01(i.flex != ImageFlex::None)));
            match &i.flex {
                ImageFlex::Sizes(sz) => {
                    o.push(("enumeratedSizes", s(list(&sz.iter().map(|(w, h)| format!("[{w}, {h}]")).collect::<Vec<_>>()))));
                    o.push(("sizeFlexibility", s(sz.iter().map(|(w, h)| format!("{w} × {h}")).collect::<Vec<_>>().join(" | "))));
                }
                ImageFlex::Range(w, h) => {
                    o.push(("sizeRange", s(format!("[[{}, {}], [{}, {}]]", w.0, w.1, h.0, h.1))));
                    o.push(("sizeFlexibility", s(format!("{} × {}", range_text(*w), range_text(*h)))));
                }
                ImageFlex::None => {}
            }
            o.push(("type", s("Image")));
            o.push(("shortDescription", s(&f.description)));
            o.push(("name", s(&f.name)));
        }
        Type::Array(a) | Type::State(a) => {
            let dims = a.shape.iter().map(|d| d.to_string()).collect::<Vec<_>>().join(" × ");
            o.push(("hasShapeFlexibility", bool01(a.flex != ArrayFlex::None)));
            o.push(("isOptional", bool01(f.optional)));
            o.push(("dataType", s(dtype(a.dtype))));
            o.push(("formattedType", s(format!("MultiArray ({} {dims}){opt}", dtype(a.dtype)))));
            o.push(("shortDescription", s(&f.description)));
            o.push(("shape", s(list(&a.shape))));
            match &a.flex {
                ArrayFlex::Shapes(sh) => {
                    o.push(("shapeFlexibility", s(sh.iter().map(|x| x.iter().map(|d| d.to_string()).collect::<Vec<_>>().join(" × ")).collect::<Vec<_>>().join(" | "))));
                    o.push(("enumeratedShapes", s(list(&sh.iter().map(|x| list(x)).collect::<Vec<_>>()))));
                }
                ArrayFlex::Ranges(r) => {
                    o.push(("shapeFlexibility", s(r.iter().map(|x| range_text(*x)).collect::<Vec<_>>().join(" × "))));
                    o.push(("shapeRange", s(list(&r.iter().map(|(lo, hi)| format!("[{lo}, {hi}]")).collect::<Vec<_>>()))));
                }
                ArrayFlex::None => {}
            }
            o.push(("name", s(&f.name)));
            o.push(("type", s(if matches!(f.ty, Type::State(_)) { "State" } else { "MultiArray" })));
        }
        Type::Dictionary { int_keys } => {
            let k = if *int_keys { "Int64" } else { "String" };
            o.push(("isOptional", bool01(f.optional)));
            o.push(("keyType", s(k)));
            o.push(("formattedType", s(format!("Dictionary ({k} → Double){opt}"))));
            o.push(("type", s("Dictionary")));
            o.push(("name", s(&f.name)));
            o.push(("shortDescription", s(&f.description)));
        }
        Type::Sequence { ints, range } => {
            let v = if *ints { "Int64" } else { "String" };
            o.push(("valueType", s(v)));
            o.push(("isOptional", bool01(f.optional)));
            o.push(("formattedType", s(format!("Sequence ({v} {}){opt}", range_text(*range)))));
            o.push(("sizeRange", s(format!("[{}, {}]", range.0, range.1))));
            o.push(("shortDescription", s(&f.description)));
            o.push(("type", s("Sequence")));
            o.push(("name", s(&f.name)));
        }
        Type::Unknown => {
            o.push(("isOptional", bool01(f.optional)));
            o.push(("name", s(&f.name)));
            o.push(("shortDescription", s(&f.description)));
        }
    }
    J::O(o)
}

/// metadata.json's text for a model whose generated class is `class` (names::ident of its file name)
pub fn json(m: &Model, class: &str) -> String {
    let d = &m.description;
    let md = &d.metadata;
    let a = availability(m.spec_version);
    let nn = m.kind.starts_with("neuralNetwork");
    let mut o: Vec<(&'static str, J)> = vec![("metadataOutputVersion", s("3.0"))];
    o.push(("userDefinedMetadata", J::M(md.user.iter().map(|(k, v)| (k.clone(), s(v))).collect())));
    // coremlc lists each label once (an ordered set: MobileNetV2's "crane" is in its labels twice)
    fn once<T: PartialEq + Clone>(l: &[T]) -> Vec<T> {
        let mut v: Vec<T> = vec![];
        for x in l {
            if !v.contains(x) {
                v.push(x.clone());
            }
        }
        v
    }
    match &m.labels {
        Labels::Strings(l) => o.push(("classLabels", J::A(once(l).into_iter().map(s).collect()))),
        Labels::Ints(l) => o.push(("classLabels", J::A(once(l).into_iter().map(J::I).collect()))),
        Labels::None => {}
    }
    o.push((
        "availability",
        J::O(vec![("macOS", s(a[0])), ("tvOS", s(a[2])), ("visionOS", s(a[4])), ("watchOS", s(a[3])), ("iOS", s(a[1])), ("macCatalyst", s(a[1]))]),
    ));
    o.push(("inputSchema", J::A(d.inputs.iter().map(schema).collect())));
    o.push(("outputSchema", J::A(d.outputs.iter().map(schema).collect())));
    o.push(("modelParameters", J::A(vec![])));
    if let Some(t) = match m.weight_types.len() {
        0 => None,
        1 => Some(m.weight_types[0].clone()),
        _ => Some(format!("Mixed ({})", m.weight_types.join(", "))),
    } {
        o.push(("storagePrecision", s(t)));
    }
    if nn {
        o.push(("neuralNetworkLayerTypeHistogram", J::M(m.layers.iter().map(|(k, n)| (k.clone(), J::I(*n as i64))).collect())));
    }
    o.push(("method", s("predict")));
    if !md.version.is_empty() {
        o.push(("version", s(&md.version)));
    }
    o.push(("isUpdatable", bool01(m.updatable)));
    o.push(("specificationVersion", J::I(m.spec_version)));
    o.push(("stateSchema", J::A(d.states.iter().map(schema).collect())));
    if nn {
        o.push(("computePrecision", s("Float16")));
    }
    if let Some((cls, desc)) = &m.custom {
        o.push(("customModels", J::A(vec![J::O(vec![("className", s(cls)), ("description", s(desc))])])));
    }
    if !md.short_description.is_empty() {
        o.push(("shortDescription", s(&md.short_description)));
    }
    if !md.license.is_empty() {
        o.push(("license", s(&md.license)));
    }
    o.push(("generatedClassName", s(ident(class))));
    if !md.author.is_empty() {
        o.push(("author", s(&md.author)));
    }
    o.push(("modelType", J::O(vec![("name", s(format!("MLModelType_{}", m.kind)))])));
    let mut out = String::new();
    write(&J::A(vec![J::O(o)]), 0, &mut out);
    out
}
