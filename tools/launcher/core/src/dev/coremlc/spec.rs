//! The parts of a Core ML model specification (coremltools' mlmodel/format/Model.proto, protobuf) coremlc's metadata
//! and generated classes come from: the model's description (inputs, outputs, states, metadata), its type, its class
//! labels and, for a neural network, its layers and the precisions of their weights. A small protobuf wire reader:
//! nothing else in x86Sim reads protobuf.
use super::tables;
use anyhow::{bail, Context, Result};
use std::path::Path;

/// A protobuf field's value
#[derive(Clone, Copy)]
enum V<'a> {
    Int(u64),
    Bytes(&'a [u8]),
    Fixed(u64),
}

fn varint(b: &[u8], i: &mut usize) -> Result<u64> {
    let mut v = 0u64;
    for shift in (0..64).step_by(7) {
        let c = *b.get(*i).context("truncated protobuf")?;
        *i += 1;
        v |= u64::from(c & 0x7f) << shift;
        if c & 0x80 == 0 {
            return Ok(v);
        }
    }
    bail!("bad protobuf varint")
}

/// A message's fields in order: (number, value)
fn fields(b: &[u8]) -> Result<Vec<(u32, V<'_>)>> {
    let mut out = vec![];
    let mut i = 0;
    while i < b.len() {
        let key = varint(b, &mut i)?;
        let n = (key >> 3) as u32;
        let v = match key & 7 {
            0 => V::Int(varint(b, &mut i)?),
            1 => {
                let s = b.get(i..i + 8).context("truncated protobuf")?;
                i += 8;
                V::Fixed(u64::from_le_bytes(s.try_into()?))
            }
            2 => {
                let len = varint(b, &mut i)? as usize;
                let s = b.get(i..i + len).context("truncated protobuf")?;
                i += len;
                V::Bytes(s)
            }
            5 => {
                let s = b.get(i..i + 4).context("truncated protobuf")?;
                i += 4;
                V::Fixed(u64::from(u32::from_le_bytes(s.try_into()?)))
            }
            w => bail!("unsupported protobuf wire type {w}"),
        };
        out.push((n, v));
    }
    Ok(out)
}

fn bytes<'a>(f: &[(u32, V<'a>)], n: u32) -> Option<&'a [u8]> {
    f.iter().rev().find_map(|(k, v)| match v {
        V::Bytes(b) if *k == n => Some(*b),
        _ => None,
    })
}

fn all_bytes<'a>(f: &[(u32, V<'a>)], n: u32) -> Vec<&'a [u8]> {
    f.iter()
        .filter_map(|(k, v)| match v {
            V::Bytes(b) if *k == n => Some(*b),
            _ => None,
        })
        .collect()
}

fn int(f: &[(u32, V)], n: u32) -> i64 {
    f.iter()
        .rev()
        .find_map(|(k, v)| match v {
            V::Int(x) | V::Fixed(x) if *k == n => Some(*x as i64),
            _ => None,
        })
        .unwrap_or(0)
}

fn string(f: &[(u32, V)], n: u32) -> String {
    bytes(f, n).map(|b| String::from_utf8_lossy(b).into_owned()).unwrap_or_default()
}

/// A repeated integer field, packed or not
fn ints(f: &[(u32, V)], n: u32) -> Result<Vec<i64>> {
    let mut out = vec![];
    for (k, v) in f {
        if *k != n {
            continue;
        }
        match v {
            V::Int(x) => out.push(*x as i64),
            V::Bytes(b) => {
                let mut i = 0;
                while i < b.len() {
                    out.push(varint(b, &mut i)? as i64);
                }
            }
            V::Fixed(x) => out.push(*x as i64),
        }
    }
    Ok(out)
}

fn has(f: &[(u32, V)], n: u32) -> bool {
    f.iter().any(|(k, _)| *k == n)
}

/// SizeRange: (lowerBound, upperBound; -1 = unbounded)
pub type Range = (u64, i64);

fn range(b: &[u8]) -> Result<Range> {
    let f = fields(b)?;
    Ok((int(&f, 1) as u64, int(&f, 2)))
}

#[derive(Debug, Clone, PartialEq)]
pub enum ImageFlex {
    None,
    Sizes(Vec<(u64, u64)>),
    Range(Range, Range),
}

#[derive(Debug, Clone, PartialEq)]
pub struct Image {
    pub width: i64,
    pub height: i64,
    /// ImageFeatureType.ColorSpace: 10 grayscale, 20 RGB, 30 BGR, 40 grayscale float16
    pub color: i64,
    pub flex: ImageFlex,
}

#[derive(Debug, Clone, PartialEq)]
pub enum ArrayFlex {
    None,
    Shapes(Vec<Vec<i64>>),
    Ranges(Vec<Range>),
}

#[derive(Debug, Clone, PartialEq)]
pub struct Array {
    pub shape: Vec<i64>,
    /// ArrayDataType: 65568 float32, 65600 double, 131104 int32, 65552 float16
    pub dtype: i64,
    pub flex: ArrayFlex,
}

#[derive(Debug, Clone, PartialEq)]
pub enum Type {
    Int64,
    Double,
    String,
    Image(Image),
    Array(Array),
    /// keys are Int64 (else String)
    Dictionary { int_keys: bool },
    /// values are Int64 (else String)
    Sequence { ints: bool, range: Range },
    State(Array),
    Unknown,
}

#[derive(Debug, Clone, PartialEq)]
pub struct Feature {
    pub name: String,
    pub description: String,
    pub ty: Type,
    pub optional: bool,
}

#[derive(Debug, Default, Clone)]
pub struct Metadata {
    pub short_description: String,
    pub version: String,
    pub author: String,
    pub license: String,
    pub user: Vec<(String, String)>,
}

#[derive(Debug, Default, Clone)]
pub struct Description {
    pub inputs: Vec<Feature>,
    pub outputs: Vec<Feature>,
    pub states: Vec<Feature>,
    pub predicted: String,
    pub probabilities: String,
    pub metadata: Metadata,
    /// the names of a multi-function model's functions (an ML program's)
    pub functions: Vec<String>,
}

#[derive(Debug, Clone, PartialEq)]
pub enum Labels {
    None,
    Strings(Vec<String>),
    Ints(Vec<i64>),
}

#[derive(Debug, Clone)]
pub struct Model {
    pub spec_version: i64,
    pub description: Description,
    pub updatable: bool,
    /// Model.Type's field name ("neuralNetworkClassifier", ...), "" when none
    pub kind: String,
    pub labels: Labels,
    /// a neural network's layer kinds as coremlc counts them, in the order first seen
    pub layers: Vec<(String, u64)>,
    /// the weights' storage types ("Float32", "Float16", "Int8", ...), in the order first seen
    pub weight_types: Vec<String>,
    /// a custom model's (className, description)
    pub custom: Option<(String, String)>,
}

fn feature_type(b: &[u8]) -> Result<(Type, bool)> {
    let f = fields(b)?;
    let optional = int(&f, 1000) != 0;
    let arr = |b: &[u8]| -> Result<Array> {
        let a = fields(b)?;
        let flex = if let Some(e) = bytes(&a, 21) {
            ArrayFlex::Shapes(all_bytes(&fields(e)?, 1).into_iter().map(|s| ints(&fields(s)?, 1)).collect::<Result<_>>()?)
        } else if let Some(r) = bytes(&a, 31) {
            ArrayFlex::Ranges(all_bytes(&fields(r)?, 1).into_iter().map(range).collect::<Result<_>>()?)
        } else {
            ArrayFlex::None
        };
        Ok(Array { shape: ints(&a, 1)?, dtype: int(&a, 2), flex })
    };
    let ty = if has(&f, 1) {
        Type::Int64
    } else if has(&f, 2) {
        Type::Double
    } else if has(&f, 3) {
        Type::String
    } else if let Some(i) = bytes(&f, 4) {
        let g = fields(i)?;
        let flex = if let Some(e) = bytes(&g, 21) {
            ImageFlex::Sizes(
                all_bytes(&fields(e)?, 1)
                    .into_iter()
                    .map(|s| {
                        let s = fields(s)?;
                        Ok((int(&s, 1) as u64, int(&s, 2) as u64))
                    })
                    .collect::<Result<_>>()?,
            )
        } else if let Some(r) = bytes(&g, 31) {
            let r = fields(r)?;
            ImageFlex::Range(bytes(&r, 1).map(range).transpose()?.unwrap_or((0, 0)), bytes(&r, 2).map(range).transpose()?.unwrap_or((0, 0)))
        } else {
            ImageFlex::None
        };
        Type::Image(Image { width: int(&g, 1), height: int(&g, 2), color: int(&g, 3), flex })
    } else if let Some(a) = bytes(&f, 5) {
        Type::Array(arr(a)?)
    } else if let Some(d) = bytes(&f, 6) {
        Type::Dictionary { int_keys: has(&fields(d)?, 1) }
    } else if let Some(s) = bytes(&f, 7) {
        let s = fields(s)?;
        Type::Sequence { ints: has(&s, 1), range: bytes(&s, 101).map(range).transpose()?.unwrap_or((0, 0)) }
    } else if let Some(s) = bytes(&f, 8) {
        Type::State(bytes(&fields(s)?, 1).map(arr).transpose()?.unwrap_or(Array { shape: vec![], dtype: 0, flex: ArrayFlex::None }))
    } else {
        Type::Unknown
    };
    Ok((ty, optional))
}

fn features(f: &[(u32, V)], n: u32) -> Result<Vec<Feature>> {
    all_bytes(f, n)
        .into_iter()
        .map(|b| {
            let d = fields(b)?;
            let (ty, optional) = bytes(&d, 3).map(feature_type).transpose()?.unwrap_or((Type::Unknown, false));
            Ok(Feature { name: string(&d, 1), description: string(&d, 2), ty, optional })
        })
        .collect()
}

fn description(b: &[u8]) -> Result<Description> {
    let f = fields(b)?;
    let mut d = Description {
        inputs: features(&f, 1)?,
        outputs: features(&f, 10)?,
        states: features(&f, 13)?,
        predicted: string(&f, 11),
        probabilities: string(&f, 12),
        ..Default::default()
    };
    let funcs: Vec<_> = all_bytes(&f, 20).into_iter().map(fields).collect::<Result<_>>()?;
    d.functions = funcs.iter().map(|g| string(g, 1)).collect();
    // a multi-function model: the default function's description is the model's
    let default = string(&f, 21);
    if let Some(g) = funcs.iter().find(|g| string(g, 1) == default) {
        d.inputs = features(g, 2)?;
        d.outputs = features(g, 3)?;
        d.states = features(g, 6)?;
        d.predicted = string(g, 4);
        d.probabilities = string(g, 5);
    }
    if let Some(m) = bytes(&f, 100) {
        let m = fields(m)?;
        d.metadata = Metadata {
            short_description: string(&m, 1),
            version: string(&m, 2),
            author: string(&m, 3),
            license: string(&m, 4),
            user: all_bytes(&m, 100)
                .into_iter()
                .map(|e| {
                    let e = fields(e)?;
                    Ok((string(&e, 1), string(&e, 2)))
                })
                .collect::<Result<_>>()?,
        };
    }
    Ok(d)
}

/// Class labels of a classifier's params (stringClassLabels / int64ClassLabels: 100 / 101, 200 for the text ones)
fn labels(f: &[(u32, V)]) -> Result<Labels> {
    if let Some(s) = bytes(f, 100).or_else(|| bytes(f, 200)) {
        return Ok(Labels::Strings(all_bytes(&fields(s)?, 1).into_iter().map(|b| String::from_utf8_lossy(b).into_owned()).collect()));
    }
    if let Some(s) = bytes(f, 101) {
        return Ok(Labels::Ints(ints(&fields(s)?, 1)?));
    }
    Ok(Labels::None)
}

fn title(s: &str) -> String {
    let lower = s.to_lowercase();
    let mut c = lower.chars();
    c.next().map(|f| f.to_uppercase().chain(c).collect()).unwrap_or_default()
}

fn upper_first(s: &str) -> String {
    let mut c = s.chars();
    c.next().map(|f| f.to_uppercase().chain(c).collect()).unwrap_or_default()
}

/// A layer's kind as coremlc's neuralNetworkLayerTypeHistogram names it. coremlc keeps its own name table (not in
/// the runtime): seen in Apple's output are the field name capitalized (InnerProduct, Convolution, Add, Clip,
/// ReshapeStatic, SoftmaxND), activations, pooling, unary and reduce layers with their kind appended
/// (ActivationLinear, ActivationReLU, PoolingAverage, UnaryThreshold), and a few spelled differently (BatchNorm);
/// coremlc's strings give the rest of those spellings.
fn layer_kind(num: u32, params: &[u8]) -> Result<String> {
    let name = tables::LAYERS.iter().find(|(n, _)| *n == num).map(|(_, s)| *s).unwrap_or("Unknown");
    let p = fields(params)?;
    Ok(match name {
        "activation" => {
            let a = p.first().map(|(n, _)| *n).unwrap_or(0);
            format!("Activation{}", upper_first(tables::ACTIVATIONS.iter().find(|(n, _)| *n == a).map(|(_, s)| *s).unwrap_or("")))
        }
        "pooling" => {
            let t = int(&p, 1);
            format!("Pooling{}", tables::POOLING.iter().find(|(n, _)| *n == t).map(|(_, s)| if *s == "L2" { "L2".to_string() } else { title(s) }).unwrap_or_default())
        }
        "unary" => {
            let t = int(&p, 1);
            format!("Unary{}", tables::UNARY.iter().find(|(n, _)| *n == t).map(|(_, s)| title(s)).unwrap_or_default())
        }
        "batchnorm" => "BatchNorm".into(),
        "l2normalize" => "L2Normalize".into(),
        "gru" => "GRU".into(),
        "mvn" => "MVN".into(),
        "lrn" => "LRN".into(),
        "simpleRecurrent" => "SimpleRNN".into(),
        "batchedMatmul" => "BatchedMatmul".into(),
        n => upper_first(n),
    })
}

/// A WeightParams' storage type as coremlc's storagePrecision names it
fn weight_type(b: &[u8]) -> Result<Option<String>> {
    let w = fields(b)?;
    if let Some(q) = bytes(&w, 40) {
        return Ok(Some(format!("Int{}", int(&fields(q)?, 1))));
    }
    Ok(if has(&w, 1) {
        Some("Float32".into())
    } else if bytes(&w, 2).is_some_and(|b| !b.is_empty()) {
        Some("Float16".into())
    } else if bytes(&w, 31).is_some_and(|b| !b.is_empty()) {
        Some("Int8".into())
    } else {
        None
    })
}

/// The WeightParams at a field-number path inside a layer's params
fn weights_at<'a>(params: &'a [u8], path: &[u32], out: &mut Vec<&'a [u8]>) -> Result<()> {
    let f = fields(params)?;
    for b in all_bytes(&f, path[0]) {
        if path.len() == 1 {
            out.push(b);
        } else {
            weights_at(b, &path[1..], out)?;
        }
    }
    Ok(())
}

fn neural_network(b: &[u8], m: &mut Model) -> Result<()> {
    let f = fields(b)?;
    for l in all_bytes(&f, 1) {
        let lf = fields(l)?;
        let Some((num, params)) = lf.iter().find_map(|(n, v)| match v {
            V::Bytes(p) if *n >= 100 => Some((*n, *p)),
            _ => None,
        }) else {
            continue;
        };
        let kind = layer_kind(num, params)?;
        match m.layers.iter_mut().find(|(k, _)| *k == kind) {
            Some(e) => e.1 += 1,
            None => m.layers.push((kind, 1)),
        }
        for (_, path) in tables::WEIGHTS.iter().filter(|(n, _)| *n == num) {
            let mut ws = vec![];
            weights_at(params, path, &mut ws)?;
            for w in ws {
                if let Some(t) = weight_type(w)? {
                    if !m.weight_types.contains(&t) {
                        m.weight_types.push(t);
                    }
                }
            }
        }
    }
    Ok(())
}

pub fn parse(b: &[u8]) -> Result<Model> {
    let f = fields(b)?;
    let mut m = Model {
        spec_version: int(&f, 1),
        description: bytes(&f, 2).map(description).transpose()?.unwrap_or_default(),
        updatable: int(&f, 10) != 0,
        kind: String::new(),
        labels: Labels::None,
        layers: vec![],
        weight_types: vec![],
        custom: None,
    };
    if let Some((num, body)) = f.iter().find_map(|(n, v)| match v {
        V::Bytes(p) if *n >= 200 => Some((*n, *p)),
        _ => None,
    }) {
        m.kind = tables::MODEL_TYPES.iter().find(|(n, _)| *n == num).map(|(_, s)| s.to_string()).unwrap_or_default();
        let bf = fields(body)?;
        if m.kind.ends_with("Classifier") {
            m.labels = labels(&bf)?;
        }
        match m.kind.as_str() {
            "neuralNetwork" | "neuralNetworkClassifier" | "neuralNetworkRegressor" => neural_network(body, &mut m)?,
            "customModel" => m.custom = Some((string(&bf, 10), string(&bf, 40))),
            _ => {}
        }
    }
    Ok(m)
}

/// The specification of a .mlmodel file or .mlpackage directory (its Manifest.json names the root model's file)
pub fn spec_path(input: &Path) -> Result<std::path::PathBuf> {
    if !input.is_dir() {
        return Ok(input.to_path_buf());
    }
    let man: serde_json::Value = serde_json::from_slice(&std::fs::read(input.join("Manifest.json")).context("the package has no Manifest.json")?)?;
    let root = man["rootModelIdentifier"].as_str().context("Manifest.json names no root model")?;
    let path = man["itemInfoEntries"][root]["path"].as_str().context("Manifest.json has no path for its root model")?;
    Ok(input.join("Data").join(path))
}

pub fn load(input: &Path) -> Result<Model> {
    let p = spec_path(input)?;
    parse(&std::fs::read(&p).with_context(|| format!("reading {}", p.display()))?)
}
