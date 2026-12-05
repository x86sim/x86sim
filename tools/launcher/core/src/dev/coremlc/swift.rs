//! `coremlc generate --language Swift`: the model's Swift classes (<Name>Input, <Name>Output, <Name>) as Xcode
//! 27.2's coremlc writes them, text for text (tests/dev/fixtures/coremlc: Apple's output for every feature type).
use super::names::{self, api, ident, param_doc, property_doc, swift_available, upper_first};
use super::spec::{Array, Feature, Model, Type};
use std::fmt::Write;

pub struct Opts {
    /// --swift-version 6 or later: `any` existentials, @preconcurrency import
    pub swift6: bool,
    /// --public-access
    pub public: bool,
    /// --globalmodule: the model class is an NSObject visible to Objective-C
    pub global: bool,
}

fn elem(a: &Array) -> &'static str {
    match a.dtype {
        65600 => "Double",
        131104 => "Int32",
        65552 => "Float16",
        _ => "Float",
    }
}

fn swift_type(f: &Feature) -> String {
    let t = match &f.ty {
        Type::Int64 => "Int64",
        Type::Double => "Double",
        Type::String => "String",
        Type::Image(_) => "CVPixelBuffer",
        Type::Array(_) | Type::State(_) | Type::Unknown => "MLMultiArray",
        Type::Dictionary { int_keys: true } => "[Int64 : Double]",
        Type::Dictionary { int_keys: false } => "[String : Double]",
        Type::Sequence { ints: true, .. } => "[Int64]",
        Type::Sequence { ints: false, .. } => "[String]",
    };
    if f.optional {
        format!("{t}?")
    } else {
        t.to_string()
    }
}

/// An MLFeatureValue made of the value `v` (an input's featureValue(for:), an output's initializer)
fn feature_value(f: &Feature, v: &str, input: bool) -> String {
    match &f.ty {
        Type::Int64 => format!("MLFeatureValue(int64: {v})"),
        Type::Double => format!("MLFeatureValue(double: {v})"),
        Type::String => format!("MLFeatureValue(string: {v})"),
        Type::Image(_) => format!("MLFeatureValue(pixelBuffer: {v})"),
        Type::Array(_) | Type::State(_) | Type::Unknown => format!("MLFeatureValue(multiArray: {v})"),
        Type::Dictionary { .. } if input => format!("try! MLFeatureValue(dictionary: {v} as [NSObject : NSNumber])"),
        Type::Dictionary { .. } => format!("MLFeatureValue(dictionary: {v} as [AnyHashable : NSNumber])"),
        Type::Sequence { ints: true, .. } => format!("MLFeatureValue(sequence: MLSequence(int64s: {v} as [NSNumber]))"),
        Type::Sequence { ints: false, .. } => format!("MLFeatureValue(sequence: MLSequence(strings: {v}))"),
    }
}

/// An output's value read from the provider's MLFeatureValue
fn getter(f: &Feature) -> String {
    match &f.ty {
        Type::Int64 => "int64Value".into(),
        Type::Double => "doubleValue".into(),
        Type::String => "stringValue".into(),
        Type::Image(_) => "imageBufferValue!".into(),
        Type::Array(_) | Type::State(_) | Type::Unknown => "multiArrayValue!".into(),
        Type::Dictionary { .. } => format!("dictionaryValue as! {}", swift_type(&Feature { optional: false, ..f.clone() })),
        Type::Sequence { ints: true, .. } => "sequenceValue!.int64Values as! [Int64]".into(),
        Type::Sequence { ints: false, .. } => "sequenceValue!.stringValues".into(),
    }
}

fn is_array(f: &Feature) -> bool {
    matches!(f.ty, Type::Array(_))
}

fn is_image(f: &Feature) -> bool {
    matches!(f.ty, Type::Image(_))
}

fn is_f16(f: &Feature) -> bool {
    matches!(&f.ty, Type::Array(a) if a.dtype == 65552)
}

const F16_AVAILABLE: &str = "    #if (os(macOS) || targetEnvironment(macCatalyst)) && arch(x86_64)\n    @available(macOS, unavailable)\n    @available(macCatalyst, unavailable)\n    #else\n    @available(macOS 15.0, *)\n    #endif\n";

/// The availability lines of a member that needs `need` (a specification version), with Float16 shaped arrays'
/// macOS-only exception; nothing when the model's own availability covers it
fn available(m: &Model, need: i64, f16: bool) -> String {
    if f16 {
        F16_AVAILABLE.into()
    } else if need > m.spec_version {
        format!("    @available({})\n", swift_available(need))
    } else {
        String::new()
    }
}

/// How an image parameter is made into a pixel buffer: "cgImage" / "imageAt"
fn image_value(f: &Feature, from: &str) -> String {
    let Type::Image(i) = &f.ty else { return String::new() };
    let id = ident(&f.name);
    format!("try MLFeatureValue({from}: {id}, pixelsWide: {}, pixelsHigh: {}, pixelFormatType: {}, options: nil).imageBufferValue!", i.width, i.height, names::pixel_format(i.color))
}

fn shaped_type(f: &Feature) -> String {
    let Type::Array(a) = &f.ty else { return swift_type(f) };
    format!("MLShapedArray<{}>{}", elem(a), if f.optional { "?" } else { "" })
}

/// The input initializers' parameter lists and the arguments they pass on: image = how images come in (None:
/// pixel buffers, "With"/"At": CGImage/URL), shaped = arrays as MLShapedArray
fn init_params(ins: &[Feature], image: Option<&str>, shaped: bool, defaults: bool) -> (String, String) {
    let mut params = vec![];
    let mut args = vec![];
    for f in ins {
        let id = ident(&f.name);
        let dflt = if f.optional && defaults { " = nil" } else { "" };
        if let (Some(how), true) = (image, is_image(f)) {
            params.push(format!("{id}{how} {id}: {}", if how == "With" { "CGImage" } else { "URL" }));
            args.push(format!("{id}: {}", image_value(f, if how == "With" { "cgImage" } else { "imageAt" })));
        } else if shaped && is_array(f) {
            params.push(format!("{id}: {}{dflt}", shaped_type(f)));
            args.push(if f.optional { format!("{id}: {id} != nil ? MLMultiArray({id}!) : nil") } else { format!("{id}: MLMultiArray({id})") });
        } else {
            params.push(format!("{id}: {}{dflt}", swift_type(f)));
            args.push(format!("{id}: {id}"));
        }
    }
    (params.join(", "), args.join(", "))
}

fn input_class(m: &Model, c: &str, o: &Opts, s: &mut String) {
    let p = if o.public { "public " } else { "" };
    let ins = &m.description.inputs;
    let _ = write!(s, "/// Model Prediction Input Type\n@available({})\n{p}class {c}Input : MLFeatureProvider {{\n", swift_available(m.spec_version));
    for f in ins {
        let _ = write!(s, "\n    /// {}\n    {p}var {}: {}{}\n", property_doc(f), ident(&f.name), swift_type(f), if f.optional { " = nil" } else { "" });
    }
    let quoted: Vec<String> = ins.iter().map(|f| format!("\"{}\"", f.name)).collect();
    let _ = write!(s, "\n    {p}var featureNames: Set<String> {{ [{}] }}\n\n    {p}func featureValue(for featureName: String) -> MLFeatureValue? {{\n", quoted.join(", "));
    for f in ins {
        let id = ident(&f.name);
        let v = if f.optional { format!("{id} == nil ? nil : {}", feature_value(f, &format!("{id}!"), true)) } else { feature_value(f, &id, true) };
        let _ = write!(s, "        if featureName == \"{}\" {{\n            return {v}\n        }}\n", f.name);
    }
    s.push_str("        return nil\n    }\n\n");
    let (params, _) = init_params(ins, None, false, true);
    let _ = write!(s, "    {p}init({params}) {{\n");
    for f in ins {
        let id = ident(&f.name);
        let _ = writeln!(s, "        self.{id} = {id}");
    }
    s.push_str("    }\n\n");
    let arrays = ins.iter().any(is_array);
    let f16 = ins.iter().any(is_f16);
    let images: Vec<&Feature> = ins.iter().filter(|f| is_image(f)).collect();
    if arrays {
        let (params, args) = init_params(ins, None, true, true);
        let _ = write!(s, "{}    {p}convenience init({params}) {{\n        self.init({args})\n    }}\n\n", available(m, api::SHAPED, f16));
    }
    if !images.is_empty() {
        for how in ["With", "At"] {
            let (params, args) = init_params(ins, Some(how), false, true);
            let _ = write!(s, "{}    {p}convenience init({params}) throws {{\n        self.init({args})\n    }}\n\n", available(m, api::IMAGE, false));
            if arrays {
                let (params, args) = init_params(ins, Some(how), true, true);
                let _ = write!(s, "{}    {p}convenience init({params}) throws {{\n        self.init({args})\n    }}\n\n", available(m, api::IMAGE.max(api::SHAPED), f16));
            }
        }
        for (from, ty) in [("cgImage", "CGImage"), ("imageAt", "URL")] {
            for f in &images {
                let id = ident(&f.name);
                let _ = write!(s, "{}    {p}func set{}(with {id}: {ty}) throws  {{\n        self.{id} = {}\n    }}\n\n", available(m, api::IMAGE, false), upper_first(&id), image_value(f, from));
            }
        }
    }
    s.push_str("}\n");
}

fn output_class(m: &Model, c: &str, o: &Opts, s: &mut String) {
    let p = if o.public { "public " } else { "" };
    let any = if o.swift6 { "any " } else { "" };
    let outs = &m.description.outputs;
    let _ = write!(
        s,
        "/// Model Prediction Output Type\n@available({})\n{p}class {c}Output : MLFeatureProvider {{\n\n    /// Source provided by CoreML\n    private let provider : {any}MLFeatureProvider\n",
        swift_available(m.spec_version)
    );
    for f in outs {
        let id = ident(&f.name);
        let _ = write!(s, "\n    /// {}\n    {p}var {id}: {} {{\n        provider.featureValue(for: \"{}\")!.{}\n    }}\n", property_doc(f), swift_type(f), f.name, getter(f));
        if let Type::Array(a) = &f.ty {
            let _ = write!(
                s,
                "\n    /// {}\n{}    {p}var {id}ShapedArray: MLShapedArray<{e}> {{\n        MLShapedArray<{e}>({id})\n    }}\n",
                property_doc(f),
                available(m, api::SHAPED, is_f16(f)),
                e = elem(a)
            );
        }
    }
    let params: Vec<String> = outs.iter().map(|f| format!("{}: {}", ident(&f.name), swift_type(f))).collect();
    let values: Vec<String> = outs.iter().map(|f| format!("\"{}\" : {}", f.name, feature_value(f, &ident(&f.name), false))).collect();
    let _ = write!(
        s,
        "\n    {p}var featureNames: Set<String> {{\n        provider.featureNames\n    }}\n\n    {p}func featureValue(for featureName: String) -> MLFeatureValue? {{\n        provider.featureValue(for: featureName)\n    }}\n\n    {p}init({}) {{\n        self.provider = try! MLDictionaryFeatureProvider(dictionary: [{}])\n    }}\n\n    {p}init(features: {any}MLFeatureProvider) {{\n        self.provider = features\n    }}\n}}\n",
        params.join(", "),
        values.join(", ")
    );
}

fn model_class(m: &Model, c: &str, resource: &str, o: &Opts, s: &mut String) {
    let p = if o.public { "public " } else { "" };
    let err = if o.swift6 { "any Error" } else { "Error" };
    let ins = &m.description.inputs;
    let decl = if o.global { format!("@objc {p}class {c}:NSObject {{") } else { format!("{p}class {c} {{") };
    let _ = write!(
        s,
        r#"/// Class for model loading and prediction
@available({av})
{decl}
    {p}let model: MLModel

    /// URL of model assuming it was installed in the same bundle as this class
    class var urlOfModelInThisBundle : URL {{
        let bundle = Bundle(for: self)
        return bundle.url(forResource: "{resource}", withExtension:"mlmodelc")!
    }}

    /**
        Construct {c} instance with an existing MLModel object.

        Usually the application does not use this initializer unless it makes a subclass of {c}.
        Such application may want to use `MLModel(contentsOfURL:configuration:)` and `{c}.urlOfModelInThisBundle` to create a MLModel object to pass-in.

        - parameters:
          - model: MLModel object
    */
    init(model: MLModel) {{
        self.model = model
    }}

"#,
        av = swift_available(m.spec_version)
    );
    // models for iOS 14 and later: no deprecated init(), init(configuration:) defaults its configuration
    let modern = m.spec_version >= api::LOAD;
    if !modern {
        let _ = write!(
            s,
            r#"    /**
        Construct {c} instance by automatically loading the model from the app's bundle.
    */
    @available(*, deprecated, message: "Use init(configuration:) instead and handle errors appropriately.")
    {p}convenience {ov}init() {{
        try! self.init(contentsOf: type(of:self).urlOfModelInThisBundle)
    }}

"#,
            ov = if o.global { "override " } else { "" }
        );
    }
    let _ = write!(
        s,
        r#"    /**
        Construct a model with configuration

        - parameters:
           - configuration: the desired model configuration

        - throws: an NSError object that describes the problem
    */
{a_conf}    {p}convenience init(configuration: MLModelConfiguration{dflt}) throws {{
        try self.init(contentsOf: type(of:self).urlOfModelInThisBundle, configuration: configuration)
    }}

    /**
        Construct {c} instance with explicit path to mlmodelc file
        - parameters:
           - modelURL: the file url of the model

        - throws: an NSError object that describes the problem
    */
    {p}convenience init(contentsOf modelURL: URL) throws {{
        try self.init(model: MLModel(contentsOf: modelURL))
    }}

    /**
        Construct a model with URL of the .mlmodelc directory and configuration

        - parameters:
           - modelURL: the file url of the model
           - configuration: the desired model configuration

        - throws: an NSError object that describes the problem
    */
{a_conf}    {p}convenience init(contentsOf modelURL: URL, configuration: MLModelConfiguration) throws {{
        try self.init(model: MLModel(contentsOf: modelURL, configuration: configuration))
    }}

    /**
        Construct {c} instance asynchronously with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - configuration: the desired model configuration
          - handler: the completion handler to be called when the model loading completes successfully or unsuccessfully
    */
{a_load}    {p}class func load(configuration: MLModelConfiguration = MLModelConfiguration(), completionHandler handler: @escaping (Swift.Result<{c}, {err}>) -> Void) {{
        load(contentsOf: self.urlOfModelInThisBundle, configuration: configuration, completionHandler: handler)
    }}

    /**
        Construct {c} instance asynchronously with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - configuration: the desired model configuration
    */
{a_async}    {p}class func load(configuration: MLModelConfiguration = MLModelConfiguration()) async throws -> {c} {{
        try await load(contentsOf: self.urlOfModelInThisBundle, configuration: configuration)
    }}

    /**
        Construct {c} instance asynchronously with URL of the .mlmodelc directory with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - modelURL: the URL to the model
          - configuration: the desired model configuration
          - handler: the completion handler to be called when the model loading completes successfully or unsuccessfully
    */
{a_load}    {p}class func load(contentsOf modelURL: URL, configuration: MLModelConfiguration = MLModelConfiguration(), completionHandler handler: @escaping (Swift.Result<{c}, {err}>) -> Void) {{
        MLModel.load(contentsOf: modelURL, configuration: configuration) {{ result in
            switch result {{
            case .failure(let error):
                handler(.failure(error))
            case .success(let model):
                handler(.success({c}(model: model)))
            }}
        }}
    }}

    /**
        Construct {c} instance asynchronously with URL of the .mlmodelc directory with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - modelURL: the URL to the model
          - configuration: the desired model configuration
    */
{a_async}    {p}class func load(contentsOf modelURL: URL, configuration: MLModelConfiguration = MLModelConfiguration()) async throws -> {c} {{
        let model = try await MLModel.load(contentsOf: modelURL, configuration: configuration)
        return {c}(model: model)
    }}

    /**
        Make a prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as {c}Input

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as {c}Output
    */
    {p}func prediction(input: {c}Input) throws -> {c}Output {{
        try prediction(input: input, options: MLPredictionOptions())
    }}

    /**
        Make a prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as {c}Input
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as {c}Output
    */
    {p}func prediction(input: {c}Input, options: MLPredictionOptions) throws -> {c}Output {{
        let outFeatures = try model.prediction(from: input, options: options)
        return {c}Output(features: outFeatures)
    }}

    /**
        Make an asynchronous prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as {c}Input
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as {c}Output
    */
{a_pred}    {p}func prediction(input: {c}Input, options: MLPredictionOptions = MLPredictionOptions()) async throws -> {c}Output {{
        let outFeatures = try await model.prediction(from: input, options: options)
        return {c}Output(features: outFeatures)
    }}
"#,
        dflt = if modern { " = MLModelConfiguration()" } else { "" },
        a_conf = available(m, api::CONFIGURATION, false),
        a_load = available(m, api::LOAD, false),
        a_async = available(m, api::ASYNC_LOAD, false),
        a_pred = available(m, api::ASYNC_PREDICTION, false),
    );
    // the convenience interface: the inputs as parameters (again with MLShapedArray arrays)
    let docs: String = ins.iter().map(|f| format!("            - {}: {}\n", ident(&f.name), param_doc(f))).collect();
    let doc = format!(
        "    /**\n        Make a prediction using the convenience interface\n\n        It uses the default function if the model has multiple functions.\n\n        - parameters:\n{docs}\n        - throws: an NSError object that describes the problem\n\n        - returns: the result of the prediction as {c}Output\n    */\n"
    );
    let (params, _) = init_params(ins, None, false, false);
    let args: Vec<String> = ins.iter().map(|f| format!("{0}: {0}", ident(&f.name))).collect();
    let _ = write!(s, "\n{doc}    {p}func prediction({params}) throws -> {c}Output {{\n        let input_ = {c}Input({})\n        return try prediction(input: input_)\n    }}\n", args.join(", "));
    if ins.iter().any(is_array) {
        let (params, _) = init_params(ins, None, true, false);
        let _ = write!(
            s,
            "\n{doc}\n{}    {p}func prediction({params}) throws -> {c}Output {{\n        let input_ = {c}Input({})\n        return try prediction(input: input_)\n    }}\n",
            available(m, api::SHAPED, ins.iter().any(is_f16)),
            args.join(", ")
        );
    }
    let _ = write!(
        s,
        r#"
    /**
        Make a batch prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - inputs: the inputs to the prediction as [{c}Input]
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as [{c}Output]
    */
{a_conf}    {p}func predictions(inputs: [{c}Input], options: MLPredictionOptions = MLPredictionOptions()) throws -> [{c}Output] {{
        let batchIn = MLArrayBatchProvider(array: inputs)
        let batchOut = try model.predictions(from: batchIn, options: options)
        var results : [{c}Output] = []
        results.reserveCapacity(inputs.count)
        for i in 0..<batchOut.count {{
            let outProvider = batchOut.features(at: i)
            let result =  {c}Output(features: outProvider)
            results.append(result)
        }}
        return results
    }}
}}
"#,
        a_conf = available(m, api::CONFIGURATION, false)
    );
}

/// The generated Swift file's text; `c` is the class name (names::ident of the model's file name)
pub fn generate(m: &Model, c: &str, resource: &str, o: &Opts) -> String {
    let mut s = format!("//\n// {c}.swift\n//\n// This file was automatically generated and should not be edited.\n//\n\n{}import CoreML\n\n\n", if o.swift6 { "@preconcurrency " } else { "" });
    input_class(m, c, o, &mut s);
    s.push_str("\n\n");
    output_class(m, c, o, &mut s);
    s.push_str("\n\n");
    model_class(m, c, resource, o, &mut s);
    s
}
