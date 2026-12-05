//! What the generated classes and metadata.json share: identifiers made from model and feature names, the OS
//! versions a specification version needs, and the words coremlc describes a feature's type with.
use super::spec::{Array, Feature, Model, Type};

const KEYWORDS: &[&str] = &[
    "associatedtype", "class", "deinit", "enum", "extension", "fileprivate", "func", "import", "init", "inout", "internal", "let", "open",
    "operator", "private", "precedencegroup", "protocol", "public", "rethrows", "static", "struct", "subscript", "typealias", "var", "break",
    "case", "catch", "continue", "default", "defer", "do", "else", "fallthrough", "for", "guard", "if", "in", "repeat", "return", "throw",
    "switch", "where", "while", "Any", "as", "await", "false", "is", "nil", "self", "Self", "super", "throws", "true", "try", "Type",
    "Protocol", "id", "BOOL", "YES", "NO",
];

/// A name as an identifier without the keyword suffix: other characters become "_", a leading digit gets one
pub fn base(name: &str) -> String {
    let mut s: String = name.chars().map(|c| if c.is_ascii_alphanumeric() || c == '_' { c } else { '_' }).collect();
    if s.is_empty() || s.starts_with(|c: char| c.is_ascii_digit()) {
        s.insert(0, '_');
    }
    s
}

/// A name as coremlc's identifier: base() and a keyword gets a trailing "_" (class_, self_, Type_)
pub fn ident(name: &str) -> String {
    let s = base(name);
    if KEYWORDS.contains(&s.as_str()) {
        s + "_"
    } else {
        s
    }
}

pub fn upper_first(s: &str) -> String {
    let mut c = s.chars();
    c.next().map(|f| f.to_uppercase().chain(c).collect()).unwrap_or_default()
}

/// The OS versions a specification version needs: (macOS, iOS, tvOS, watchOS, visionOS)
pub fn availability(spec: i64) -> [&'static str; 5] {
    match spec {
        i64::MIN..=1 => ["10.13", "11.0", "11.0", "4.0", "1.0"],
        2 => ["10.13.2", "11.2", "11.2", "4.2", "1.0"],
        3 => ["10.14", "12.0", "12.0", "5.0", "1.0"],
        4 => ["10.15", "13.0", "13.0", "6.0", "1.0"],
        5 => ["11.0", "14.0", "14.0", "7.0", "1.0"],
        6 => ["12.0", "15.0", "15.0", "8.0", "1.0"],
        7 => ["13.0", "16.0", "16.0", "9.0", "1.0"],
        8 => ["14.0", "17.0", "17.0", "10.0", "1.0"],
        9 => ["15.0", "18.0", "18.0", "11.0", "2.0"],
        _ => ["26.0", "26.0", "26.0", "26.0", "26.0"],
    }
}

/// Swift's @available arguments for a specification version
pub fn swift_available(spec: i64) -> String {
    let [m, i, t, w, v] = availability(spec);
    format!("macOS {m}, iOS {i}, tvOS {t}, watchOS {w}, visionOS {v}, *")
}

/// Objective-C's API_AVAILABLE arguments for a specification version
pub fn objc_available(spec: i64) -> String {
    let [m, i, t, w, _] = availability(spec);
    format!("macos({m}), ios({i}), watchos({w}), tvos({t})")
}

/// The specification version whose OS versions an API of the generated classes needs
pub mod api {
    /// MLModelConfiguration
    pub const CONFIGURATION: i64 = 3;
    /// MLFeatureValue from a CGImage or an image file
    pub const IMAGE: i64 = 4;
    /// MLModel.load(contentsOf:configuration:completionHandler:)
    pub const LOAD: i64 = 5;
    /// MLModel.load async, MLShapedArray
    pub const ASYNC_LOAD: i64 = 6;
    pub const SHAPED: i64 = 6;
    /// async prediction
    pub const ASYNC_PREDICTION: i64 = 8;
}

/// What coremlc says a platform name of --platform needs of a model: (name as given, version)
pub fn required(m: &Model, platform: &str) -> Option<&'static str> {
    let a = availability(m.spec_version);
    Some(match platform {
        "macos" => a[0],
        "ios" | "maccatalyst" => a[1],
        "tvos" => a[2],
        "watchos" => a[3],
        "xros" | "visionos" => a[4],
        _ => return None,
    })
}

/// Version strings compared numerically ("10.13.2" < "10.15")
pub fn version_less(a: &str, b: &str) -> bool {
    let p = |s: &str| s.split('.').map(|x| x.parse::<u64>().unwrap_or(0)).collect::<Vec<_>>();
    let (mut x, mut y) = (p(a), p(b));
    let n = x.len().max(y.len());
    x.resize(n, 0);
    y.resize(n, 0);
    x < y
}

pub fn dtype_words(dt: i64) -> &'static str {
    match dt {
        65600 => "doubles",
        131104 => "32-bit integers",
        65552 => "16-bit floats",
        _ => "floats",
    }
}

fn array_words(a: &Array) -> String {
    let dims: Vec<String> = a.shape.iter().map(|d| d.to_string()).collect();
    let t = dtype_words(a.dtype);
    match dims.len() {
        0 => format!("array of {t}"),
        1 => format!("{} element vector of {t}", dims[0]),
        2 => format!("{} by {} matrix of {t}", dims[0], dims[1]),
        n => format!("{} {n}-dimensional array of {t}", dims.join(" × ")),
    }
}

/// kCVPixelFormatType_... of an image color space as the documentation comments name it
pub fn pixel_format_doc(color: i64) -> &'static str {
    match color {
        10 => "kCVPixelFormatType_OneComponent8",
        40 => "kCVPixelFormatType_OneComponent16Half",
        _ => "kCVPixelFormatType_32BGRA",
    }
}

/// kCVPixelFormatType_... the generated code makes an image's pixel buffer in
pub fn pixel_format(color: i64) -> &'static str {
    match color {
        10 => "kCVPixelFormatType_OneComponent8",
        40 => "kCVPixelFormatType_OneComponent16Half",
        20 => "kCVPixelFormatType_32ARGB",
        _ => "kCVPixelFormatType_32BGRA",
    }
}

/// How coremlc describes a feature's type ("3 element vector of doubles", "string value")
pub fn type_words(f: &Feature) -> String {
    let t = match &f.ty {
        Type::Int64 => "integer value".to_string(),
        Type::Double => "double value".into(),
        Type::String => "string value".into(),
        Type::Image(i) => {
            let c = if matches!(i.color, 10 | 40) { "grayscale" } else { "color" };
            format!("{c} ({}) image buffer, {} pixels wide by {} pixels high", pixel_format_doc(i.color), i.width, i.height)
        }
        Type::Array(a) | Type::State(a) => array_words(a),
        Type::Dictionary { int_keys } => format!("dictionary of {} to doubles", if *int_keys { "64-bit integers" } else { "strings" }),
        Type::Sequence { ints, .. } => format!("sequence of {}", if *ints { "64-bit integers" } else { "strings" }),
        Type::Unknown => "value".into(),
    };
    if f.optional {
        format!("optional {t}")
    } else {
        t
    }
}

/// A property's documentation: "<description or name> as <type>"
pub fn property_doc(f: &Feature) -> String {
    format!("{} as {}", if f.description.is_empty() { &f.name } else { &f.description }, type_words(f))
}

/// A parameter's documentation: "<description> as <type>", or the type alone
pub fn param_doc(f: &Feature) -> String {
    if f.description.is_empty() {
        type_words(f)
    } else {
        format!("{} as {}", f.description, type_words(f))
    }
}
