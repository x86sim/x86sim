//! `coremlc generate --language Objective-C`: <Name>.h and <Name>.m as Xcode 27.2's coremlc writes them, text for
//! text (tests/dev/fixtures/coremlc).
use super::names::{api, base, ident, objc_available, param_doc, property_doc, upper_first};
use super::spec::{Feature, Model, Type};
use std::fmt::Write;

const ERR: &str = "(NSError * _Nullable __autoreleasing * _Nullable)error";
const HIDDEN: &str = "__attribute__((visibility(\"hidden\")))";

fn objc_type(f: &Feature) -> &'static str {
    match &f.ty {
        Type::Int64 => "int64_t",
        Type::Double => "double",
        Type::String => "NSString *",
        Type::Image(_) => "CVPixelBufferRef",
        Type::Array(_) | Type::State(_) | Type::Unknown => "MLMultiArray *",
        Type::Dictionary { int_keys: true } => "NSDictionary<NSNumber *, NSNumber *> *",
        Type::Dictionary { int_keys: false } => "NSDictionary<NSString *, NSNumber *> *",
        Type::Sequence { ints: true, .. } => "NSArray<NSNumber *> *",
        Type::Sequence { ints: false, .. } => "NSArray<NSString *> *",
    }
}

fn is_object(f: &Feature) -> bool {
    !matches!(f.ty, Type::Int64 | Type::Double | Type::Image(_))
}

fn is_image(f: &Feature) -> bool {
    matches!(f.ty, Type::Image(_))
}

/// A parameter's type in a method: "(MLMultiArray *)", "(nullable MLMultiArray *)"
fn param_type(f: &Feature) -> String {
    format!("({}{})", if f.optional && is_object(f) { "nullable " } else { "" }, objc_type(f))
}

fn property(f: &Feature) -> String {
    let attrs = if is_object(f) {
        if f.optional {
            "readwrite, nonatomic, strong, nullable"
        } else {
            "readwrite, nonatomic, strong"
        }
    } else {
        "readwrite, nonatomic"
    };
    format!("\n/// {}\n@property ({attrs}) {} {};\n", property_doc(f), objc_type(f), ident(&f.name))
}

/// A selector's pieces with their parameters: "initWithCount:(int64_t)count scale:(double)scale"; the first piece
/// is `first` + the name. image: how images come in (None: pixel buffers, Some("CGImage") / Some("URL"))
fn selector(first: &str, fs: &[&Feature], image: Option<&str>) -> String {
    fs.iter()
        .enumerate()
        .map(|(k, f)| {
            let id = ident(&f.name);
            let label = if k == 0 { format!("{first}{}", upper_first(&base(&f.name))) } else { id.clone() };
            match (image, is_image(f)) {
                (Some("CGImage"), true) => format!("{label}{}:(CGImageRef){id}", if k == 0 { "FromCGImage" } else { "CGImage" }),
                (Some(_), true) => format!("{label}AtURL:(NSURL *){id}URL"),
                _ => format!("{label}:{}{id}", param_type(f)),
            }
        })
        .collect::<Vec<_>>()
        .join(" ")
}

/// The arguments of a call with the same pieces as selector(); `value` gives each argument
fn call(first: &str, fs: &[&Feature], value: impl Fn(&Feature) -> String) -> String {
    fs.iter()
        .enumerate()
        .map(|(k, f)| {
            let label = if k == 0 { format!("{first}{}", upper_first(&base(&f.name))) } else { ident(&f.name) };
            format!("{label}:{}", value(f))
        })
        .collect::<Vec<_>>()
        .join(" ")
}

/// " API_AVAILABLE(...) __attribute__((visibility(\"hidden\")))" when an API needs more than the model
fn avail(m: &Model, need: i64, sep: &str) -> String {
    if need > m.spec_version {
        format!("{sep}API_AVAILABLE({}) {HIDDEN}", objc_available(need))
    } else {
        String::new()
    }
}

/// An output's value read from an MLFeatureValue of provider `p`
fn read(f: &Feature, p: &str) -> String {
    let fv = format!("[{p} featureValueForName:@\"{}\"]", f.name);
    match &f.ty {
        Type::Int64 => format!("{fv}.int64Value"),
        Type::Double => format!("{fv}.doubleValue"),
        Type::String => format!("(NSString *){fv}.stringValue"),
        Type::Image(_) => format!("(CVPixelBufferRef){fv}.imageBufferValue"),
        Type::Array(_) | Type::State(_) | Type::Unknown => format!("(MLMultiArray *){fv}.multiArrayValue"),
        Type::Dictionary { .. } => format!("({}){fv}.dictionaryValue", objc_type(f)),
        Type::Sequence { ints: true, .. } => format!("(NSArray<NSNumber *> *){fv}.sequenceValue.int64Values"),
        Type::Sequence { ints: false, .. } => format!("(NSArray<NSString *> *){fv}.sequenceValue.stringValues"),
    }
}

/// An MLFeatureValue of a property
fn feature_value(f: &Feature) -> String {
    let id = ident(&f.name);
    let v = if f.optional { format!("({})self.{id}", objc_type(f)) } else { format!("self.{id}") };
    let fv = match &f.ty {
        Type::Int64 => format!("[MLFeatureValue featureValueWithInt64:{v}]"),
        Type::Double => format!("[MLFeatureValue featureValueWithDouble:{v}]"),
        Type::String => format!("[MLFeatureValue featureValueWithString:{v}]"),
        Type::Image(_) => format!("[MLFeatureValue featureValueWithPixelBuffer:{v}]"),
        Type::Array(_) | Type::State(_) | Type::Unknown => format!("[MLFeatureValue featureValueWithMultiArray:{v}]"),
        Type::Dictionary { .. } => format!("[MLFeatureValue featureValueWithDictionary:{v} error:nil]"),
        Type::Sequence { ints: true, .. } => format!("[MLFeatureValue featureValueWithSequence:[MLSequence sequenceWithInt64Array:{v}]]"),
        Type::Sequence { ints: false, .. } => format!("[MLFeatureValue featureValueWithSequence:[MLSequence sequenceWithStringArray:{v}]]"),
    };
    if f.optional {
        format!("self.{id} == nil ? nil : {fv}")
    } else {
        fv
    }
}

fn image_args(f: &Feature) -> String {
    let Type::Image(i) = &f.ty else { return String::new() };
    format!("pixelsWide:{} pixelsHigh:{} pixelFormatType:{} options:nil error:&localError", i.width, i.height, super::names::pixel_format(i.color))
}

fn header(m: &Model, c: &str) -> String {
    let av = objc_available(m.spec_version);
    let ins: Vec<&Feature> = m.description.inputs.iter().collect();
    let outs: Vec<&Feature> = m.description.outputs.iter().collect();
    let required: Vec<&Feature> = ins.iter().copied().filter(|f| !f.optional).collect();
    let mut s = format!(
        "//\n// {c}.h\n//\n// This file was automatically generated and should not be edited.\n//\n\n#import <Foundation/Foundation.h>\n#import <CoreML/CoreML.h>\n#include <stdint.h>\n#include <os/log.h>\n\nNS_ASSUME_NONNULL_BEGIN\n\n/// Model Prediction Input Type\nAPI_AVAILABLE({av}) {HIDDEN}\n@interface {c}Input : NSObject<MLFeatureProvider>\n"
    );
    for f in &ins {
        s += &property(f);
    }
    s += "- (instancetype)init NS_UNAVAILABLE;\n";
    if required.len() < ins.len() {
        let _ = writeln!(s, "- (instancetype){};", selector("initWith", &required, None));
    }
    let _ = writeln!(s, "- (instancetype){} NS_DESIGNATED_INITIALIZER;", selector("initWith", &ins, None));
    if ins.iter().any(|f| is_image(f)) {
        for how in ["CGImage", "URL"] {
            let _ = write!(s, "\n- (nullable instancetype){} error:{ERR}{};\n", selector("initWith", &ins, Some(how)), avail(m, api::IMAGE, " "));
        }
        s.push('\n');
        for how in ["CGImage", "URL"] {
            for f in ins.iter().filter(|f| is_image(f)) {
                let id = ident(&f.name);
                let p = if how == "CGImage" { format!("(CGImageRef){id}") } else { format!("(NSURL *){id}URL") };
                let _ = writeln!(s, "-(BOOL)set{}With{how}:{p} error:{ERR} {};", upper_first(&id), avail(m, api::IMAGE, " "));
            }
        }
    } else {
        s.push('\n');
    }
    let _ = write!(s, "@end\n\n/// Model Prediction Output Type\nAPI_AVAILABLE({av}) {HIDDEN}\n@interface {c}Output : NSObject<MLFeatureProvider>\n");
    for f in &outs {
        s += &property(f);
    }
    let _ = write!(s, "- (instancetype)init NS_UNAVAILABLE;\n- (instancetype){} NS_DESIGNATED_INITIALIZER;\n\n@end\n\n", selector("initWith", &outs, None));
    let conf = avail(m, api::CONFIGURATION, " ");
    let load = avail(m, api::LOAD, " ");
    let pred = avail(m, api::ASYNC_PREDICTION, " ");
    let _ = write!(
        s,
        r#"/// Class for model loading and prediction
API_AVAILABLE({av}) {HIDDEN}
@interface {c} : NSObject
@property (readonly, nonatomic, nullable) MLModel * model;

/**
    URL of the underlying .mlmodelc directory.
*/
+ (nullable NSURL *)URLOfModelInThisBundle;

/**
    Initialize {c} instance from an existing MLModel object.

    Usually the application does not use this initializer unless it makes a subclass of {c}.
    Such application may want to use `-[MLModel initWithContentsOfURL:configuration:error:]` and `+URLOfModelInThisBundle` to create a MLModel object to pass-in.
*/
- (instancetype)initWithMLModel:(MLModel *)model NS_DESIGNATED_INITIALIZER;

/**
    Initialize {c} instance with the model in this bundle.
*/
- (nullable instancetype)init;

/**
    Initialize {c} instance with the model in this bundle.

    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithConfiguration:(MLModelConfiguration *)configuration error:{ERR}{conf};

/**
    Initialize {c} instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for {c}.
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL error:{ERR};

/**
    Initialize {c} instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for {c}.
    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration error:{ERR}{conf};

/**
    Construct {c} instance asynchronously with configuration.
    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid {c} instance or NSError object.
*/
+ (void)loadWithConfiguration:(MLModelConfiguration *)configuration completionHandler:(void (^)({c} * _Nullable model, NSError * _Nullable error))handler{load};

/**
    Construct {c} instance asynchronously with URL of .mlmodelc directory and optional configuration.

    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param modelURL The model URL.
    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid {c} instance or NSError object.
*/
+ (void)loadContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration completionHandler:(void (^)({c} * _Nullable model, NSError * _Nullable error))handler{load};

/**
    Make a prediction using the standard interface
    @param input an instance of {c}Input to predict from
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the prediction as {c}Output
*/
- (nullable {c}Output *)predictionFromFeatures:({c}Input *)input error:{ERR};

/**
    Make a prediction using the standard interface
    @param input an instance of {c}Input to predict from
    @param options prediction options
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the prediction as {c}Output
*/
- (nullable {c}Output *)predictionFromFeatures:({c}Input *)input options:(MLPredictionOptions *)options error:{ERR};

/**
    Make an asynchronous prediction using the standard interface
    @param input an instance of {c}Input to predict from
    @param completionHandler a block that will be called upon completion of the prediction. error will be nil if no error occurred.
*/
- (void)predictionFromFeatures:({c}Input *)input completionHandler:(void (^)({c}Output * _Nullable output, NSError * _Nullable error))completionHandler{pred};

/**
    Make an asynchronous prediction using the standard interface
    @param input an instance of {c}Input to predict from
    @param options prediction options
    @param completionHandler a block that will be called upon completion of the prediction. error will be nil if no error occurred.
*/
- (void)predictionFromFeatures:({c}Input *)input options:(MLPredictionOptions *)options completionHandler:(void (^)({c}Output * _Nullable output, NSError * _Nullable error))completionHandler{pred};

/**
    Make a prediction using the convenience interface
"#
    );
    for f in &ins {
        let _ = writeln!(s, "    @param {} {}", ident(&f.name), param_doc(f));
    }
    let _ = write!(
        s,
        r#"    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the prediction as {c}Output
*/
- (nullable {c}Output *){} error:{ERR};

/**
    Batch prediction
    @param inputArray array of {c}Input instances to obtain predictions from
    @param options prediction options
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the predictions as NSArray<{c}Output *>
*/
- (nullable NSArray<{c}Output *> *)predictionsFromInputs:(NSArray<{c}Input*> *)inputArray options:(MLPredictionOptions *)options error:{ERR}{conf};
@end

NS_ASSUME_NONNULL_END
"#,
        selector("predictionFrom", &ins, None),
        conf = avail(m, api::CONFIGURATION, " ")
    );
    s
}

/// An initializer's body: the ivars, image buffers retained
fn init_body(fs: &[&Feature]) -> String {
    let mut s = "    self = [super init];\n    if (self) {\n".to_string();
    for f in fs {
        let id = ident(&f.name);
        let _ = writeln!(s, "        _{id} = {id};");
        if is_image(f) {
            let _ = writeln!(s, "        CVPixelBufferRetain(_{id});");
        }
    }
    s + "    }\n    return self;\n}\n"
}

fn dealloc(fs: &[&Feature]) -> String {
    let imgs: Vec<&&Feature> = fs.iter().filter(|f| is_image(f)).collect();
    if imgs.is_empty() {
        return String::new();
    }
    let mut s = "\n- (void)dealloc {\n".to_string();
    for f in imgs {
        let _ = writeln!(s, "    CVPixelBufferRelease(_{});", ident(&f.name));
    }
    s + "}\n"
}

fn provider_methods(fs: &[&Feature]) -> String {
    let names: Vec<String> = fs.iter().map(|f| format!("@\"{}\"", f.name)).collect();
    let mut s = format!(
        "\n- (NSSet<NSString *> *)featureNames {{\n    return [NSSet setWithArray:@[{}]];\n}}\n\n- (nullable MLFeatureValue *)featureValueForName:(NSString *)featureName {{\n",
        names.join(", ")
    );
    for f in fs {
        let _ = write!(s, "    if ([featureName isEqualToString:@\"{}\"]) {{\n        return {};\n    }}\n", f.name, feature_value(f));
    }
    s + "    return nil;\n}\n"
}

fn implementation(m: &Model, c: &str) -> String {
    let ins: Vec<&Feature> = m.description.inputs.iter().collect();
    let outs: Vec<&Feature> = m.description.outputs.iter().collect();
    let required: Vec<&Feature> = ins.iter().copied().filter(|f| !f.optional).collect();
    let mut s = format!(
        "//\n// {c}.m\n//\n// This file was automatically generated and should not be edited.\n//\n\n#if !__has_feature(objc_arc)\n#error This file must be compiled with automatic reference counting enabled (-fobjc-arc)\n#endif\n\n#import \"{c}.h\"\n\n@implementation {c}Input\n\n"
    );
    if required.len() < ins.len() {
        let _ = write!(s, "- (instancetype){} {{\n    return [self {}];\n}}\n", selector("initWith", &required, None), call("initWith", &ins, |f| if f.optional { "nil".into() } else { ident(&f.name) }));
    }
    let _ = write!(s, "- (instancetype){} {{\n{}", selector("initWith", &ins, None), init_body(&ins));
    s += &dealloc(&ins);
    let images: Vec<&Feature> = ins.iter().copied().filter(|f| is_image(f)).collect();
    if !images.is_empty() {
        for (how, ctor) in [("CGImage", "featureValueWithCGImage"), ("URL", "featureValueWithImageAtURL")] {
            let _ = write!(s, "\n- (nullable instancetype){} error:{ERR} {{\n    if (self) {{\n        NSError *localError;\n        BOOL result = YES;\n        id retVal = nil;\n        @autoreleasepool {{\n            do {{\n", selector("initWith", &ins, Some(how)));
            for f in &images {
                let id = ident(&f.name);
                let src = if how == "CGImage" { id.clone() } else { format!("{id}URL") };
                let _ = write!(s, "                MLFeatureValue * __{id} = [MLFeatureValue {ctor}:{src} {}];\n                if (__{id} == nil) {{\n                    result = NO;\n                    break;\n                }}\n", image_args(f));
            }
            let _ = write!(
                s,
                "                retVal = [self {}];\n            }}\n            while(0);\n        }}\n        if (error != NULL) {{\n            *error = localError;\n        }}\n        return result ? retVal : nil;\n    }}\n    return self;\n}}\n",
                call("initWith", &ins, |f| if is_image(f) { format!("(CVPixelBufferRef)__{}.imageBufferValue", ident(&f.name)) } else { ident(&f.name) })
            );
        }
        for (how, ctor) in [("CGImage", "featureValueWithCGImage"), ("URL", "featureValueWithImageAtURL")] {
            for f in &images {
                let id = ident(&f.name);
                let (p, src) = if how == "CGImage" { (format!("(CGImageRef){id}"), id.clone()) } else { (format!("(NSURL *){id}URL"), format!("{id}URL")) };
                let _ = write!(
                    s,
                    "\n-(BOOL)set{}With{how}:{p} error:{ERR} {{\n    NSError *localError;\n    BOOL result = NO;\n    @autoreleasepool {{\n        MLFeatureValue * __{id} = [MLFeatureValue {ctor}:{src} {}];\n        if (__{id} != nil) {{\n            CVPixelBufferRelease(self.{id});\n            self.{id} =  (CVPixelBufferRef)__{id}.imageBufferValue;\n            CVPixelBufferRetain(self.{id});\n            result = YES;\n        }}\n    }}\n    if (error != NULL) {{\n        *error = localError;\n    }}\n    return result;\n}}\n",
                    upper_first(&id),
                    image_args(f)
                );
            }
        }
    }
    s += &provider_methods(&ins);
    let _ = write!(s, "\n@end\n\n@implementation {c}Output\n\n- (instancetype){} {{\n{}", selector("initWith", &outs, None), init_body(&outs));
    s += &dealloc(&outs);
    s += &provider_methods(&outs);
    let out_init = |p: &str| format!("[[{c}Output alloc] {}]", call("initWith", &outs, |f| read(f, p)));
    let _ = write!(
        s,
        r#"
@end

@implementation {c}


/**
    URL of the underlying .mlmodelc directory.
*/
+ (nullable NSURL *)URLOfModelInThisBundle {{
    NSString *assetPath = [[NSBundle bundleForClass:[self class]] pathForResource:@"{c}" ofType:@"mlmodelc"];
    if (nil == assetPath) {{ os_log_error(OS_LOG_DEFAULT, "Could not load {c}.mlmodelc in the bundle resource"); return nil; }}
    return [NSURL fileURLWithPath:assetPath];
}}


/**
    Initialize {c} instance from an existing MLModel object.

    Usually the application does not use this initializer unless it makes a subclass of {c}.
    Such application may want to use `-[MLModel initWithContentsOfURL:configuration:error:]` and `+URLOfModelInThisBundle` to create a MLModel object to pass-in.
*/
- (instancetype)initWithMLModel:(MLModel *)model {{
    if (model == nil) {{
        return nil;
    }}
    self = [super init];
    if (self != nil) {{
        _model = model;
    }}
    return self;
}}


/**
    Initialize {c} instance with the model in this bundle.
*/
- (nullable instancetype)init {{
    return [self initWithContentsOfURL:(NSURL * _Nonnull)self.class.URLOfModelInThisBundle error:nil];
}}


/**
    Initialize {c} instance with the model in this bundle.

    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithConfiguration:(MLModelConfiguration *)configuration error:{ERR} {{
    return [self initWithContentsOfURL:(NSURL * _Nonnull)self.class.URLOfModelInThisBundle configuration:configuration error:error];
}}


/**
    Initialize {c} instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for {c}.
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL error:{ERR} {{
    MLModel *model = [MLModel modelWithContentsOfURL:modelURL error:error];
    if (model == nil) {{ return nil; }}
    return [self initWithMLModel:model];
}}


/**
    Initialize {c} instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for {c}.
    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration error:{ERR} {{
    MLModel *model = [MLModel modelWithContentsOfURL:modelURL configuration:configuration error:error];
    if (model == nil) {{ return nil; }}
    return [self initWithMLModel:model];
}}


/**
    Construct {c} instance asynchronously with configuration.
    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid {c} instance or NSError object.
*/
+ (void)loadWithConfiguration:(MLModelConfiguration *)configuration completionHandler:(void (^)({c} * _Nullable model, NSError * _Nullable error))handler {{
    [self loadContentsOfURL:(NSURL * _Nonnull)[self URLOfModelInThisBundle]
              configuration:configuration
          completionHandler:handler];
}}


/**
    Construct {c} instance asynchronously with URL of .mlmodelc directory and optional configuration.

    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param modelURL The model URL.
    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid {c} instance or NSError object.
*/
+ (void)loadContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration completionHandler:(void (^)({c} * _Nullable model, NSError * _Nullable error))handler {{
    [MLModel loadContentsOfURL:modelURL
                 configuration:configuration
             completionHandler:^(MLModel *model, NSError *error) {{
        if (model != nil) {{
            {c} *typedModel = [[{c} alloc] initWithMLModel:model];
            handler(typedModel, nil);
        }} else {{
            handler(nil, error);
        }}
    }}];
}}

- (nullable {c}Output *)predictionFromFeatures:({c}Input *)input error:{ERR} {{
    return [self predictionFromFeatures:input options:[[MLPredictionOptions alloc] init] error:error];
}}

- (nullable {c}Output *)predictionFromFeatures:({c}Input *)input options:(MLPredictionOptions *)options error:{ERR} {{
    id<MLFeatureProvider> outFeatures = [self.model predictionFromFeatures:input options:options error:error];
    if (!outFeatures) {{ return nil; }}
    return {from_out};
}}

- (void)predictionFromFeatures:({c}Input *)input completionHandler:(void (^)({c}Output * _Nullable output, NSError * _Nullable error))completionHandler {{
    [self.model predictionFromFeatures:input completionHandler:^(id<MLFeatureProvider> prediction, NSError *predictionError) {{
        if (prediction != nil) {{
            {c}Output *output = {from_pred};
            completionHandler(output, predictionError);
        }} else {{
            completionHandler(nil, predictionError);
        }}
    }}];
}}

- (void)predictionFromFeatures:({c}Input *)input options:(MLPredictionOptions *)options completionHandler:(void (^)({c}Output * _Nullable output, NSError * _Nullable error))completionHandler {{
    [self.model predictionFromFeatures:input options:options completionHandler:^(id<MLFeatureProvider> prediction, NSError *predictionError) {{
        if (prediction != nil) {{
            {c}Output *output = {from_pred};
            completionHandler(output, predictionError);
        }} else {{
            completionHandler(nil, predictionError);
        }}
    }}];
}}

- (nullable {c}Output *){conv} error:{ERR} {{
    {c}Input *input_ = [[{c}Input alloc] {conv_call}];
    return [self predictionFromFeatures:input_ error:error];
}}

- (nullable NSArray<{c}Output *> *)predictionsFromInputs:(NSArray<{c}Input*> *)inputArray options:(MLPredictionOptions *)options error:{ERR} {{
    id<MLBatchProvider> inBatch = [[MLArrayBatchProvider alloc] initWithFeatureProviderArray:inputArray];
    id<MLBatchProvider> outBatch = [self.model predictionsFromBatch:inBatch options:options error:error];
    if (!outBatch) {{ return nil; }}
    NSMutableArray<{c}Output*> *results = [NSMutableArray arrayWithCapacity:(NSUInteger)outBatch.count];
    for (NSInteger i = 0; i < outBatch.count; i++) {{
        id<MLFeatureProvider> resultProvider = [outBatch featuresAtIndex:i];
        {c}Output * result = {from_res};
        [results addObject:result];
    }}
    return results;
}}

@end
"#,
        from_out = out_init("outFeatures"),
        from_pred = out_init("prediction"),
        from_res = out_init("resultProvider"),
        conv = selector("predictionFrom", &ins, None),
        conv_call = call("initWith", &ins, |f| ident(&f.name)),
    );
    s
}

/// (<c>.h, <c>.m) texts
pub fn generate(m: &Model, c: &str) -> (String, String) {
    (header(m, c), implementation(m, c))
}
