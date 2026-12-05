//
// Half.m
//
// This file was automatically generated and should not be edited.
//

#if !__has_feature(objc_arc)
#error This file must be compiled with automatic reference counting enabled (-fobjc-arc)
#endif

#import "Half.h"

@implementation HalfInput

- (instancetype)initWithH:(MLMultiArray *)h {
    return [self initWithH:h opt:nil];
}
- (instancetype)initWithH:(MLMultiArray *)h opt:(nullable MLMultiArray *)opt {
    self = [super init];
    if (self) {
        _h = h;
        _opt = opt;
    }
    return self;
}

- (NSSet<NSString *> *)featureNames {
    return [NSSet setWithArray:@[@"h", @"opt"]];
}

- (nullable MLFeatureValue *)featureValueForName:(NSString *)featureName {
    if ([featureName isEqualToString:@"h"]) {
        return [MLFeatureValue featureValueWithMultiArray:self.h];
    }
    if ([featureName isEqualToString:@"opt"]) {
        return self.opt == nil ? nil : [MLFeatureValue featureValueWithMultiArray:(MLMultiArray *)self.opt];
    }
    return nil;
}

@end

@implementation HalfOutput

- (instancetype)initWithH_out:(MLMultiArray *)h_out opt_out:(MLMultiArray *)opt_out {
    self = [super init];
    if (self) {
        _h_out = h_out;
        _opt_out = opt_out;
    }
    return self;
}

- (NSSet<NSString *> *)featureNames {
    return [NSSet setWithArray:@[@"h_out", @"opt_out"]];
}

- (nullable MLFeatureValue *)featureValueForName:(NSString *)featureName {
    if ([featureName isEqualToString:@"h_out"]) {
        return [MLFeatureValue featureValueWithMultiArray:self.h_out];
    }
    if ([featureName isEqualToString:@"opt_out"]) {
        return [MLFeatureValue featureValueWithMultiArray:self.opt_out];
    }
    return nil;
}

@end

@implementation Half


/**
    URL of the underlying .mlmodelc directory.
*/
+ (nullable NSURL *)URLOfModelInThisBundle {
    NSString *assetPath = [[NSBundle bundleForClass:[self class]] pathForResource:@"Half" ofType:@"mlmodelc"];
    if (nil == assetPath) { os_log_error(OS_LOG_DEFAULT, "Could not load Half.mlmodelc in the bundle resource"); return nil; }
    return [NSURL fileURLWithPath:assetPath];
}


/**
    Initialize Half instance from an existing MLModel object.

    Usually the application does not use this initializer unless it makes a subclass of Half.
    Such application may want to use `-[MLModel initWithContentsOfURL:configuration:error:]` and `+URLOfModelInThisBundle` to create a MLModel object to pass-in.
*/
- (instancetype)initWithMLModel:(MLModel *)model {
    if (model == nil) {
        return nil;
    }
    self = [super init];
    if (self != nil) {
        _model = model;
    }
    return self;
}


/**
    Initialize Half instance with the model in this bundle.
*/
- (nullable instancetype)init {
    return [self initWithContentsOfURL:(NSURL * _Nonnull)self.class.URLOfModelInThisBundle error:nil];
}


/**
    Initialize Half instance with the model in this bundle.

    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithConfiguration:(MLModelConfiguration *)configuration error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    return [self initWithContentsOfURL:(NSURL * _Nonnull)self.class.URLOfModelInThisBundle configuration:configuration error:error];
}


/**
    Initialize Half instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for Half.
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    MLModel *model = [MLModel modelWithContentsOfURL:modelURL error:error];
    if (model == nil) { return nil; }
    return [self initWithMLModel:model];
}


/**
    Initialize Half instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for Half.
    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    MLModel *model = [MLModel modelWithContentsOfURL:modelURL configuration:configuration error:error];
    if (model == nil) { return nil; }
    return [self initWithMLModel:model];
}


/**
    Construct Half instance asynchronously with configuration.
    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid Half instance or NSError object.
*/
+ (void)loadWithConfiguration:(MLModelConfiguration *)configuration completionHandler:(void (^)(Half * _Nullable model, NSError * _Nullable error))handler {
    [self loadContentsOfURL:(NSURL * _Nonnull)[self URLOfModelInThisBundle]
              configuration:configuration
          completionHandler:handler];
}


/**
    Construct Half instance asynchronously with URL of .mlmodelc directory and optional configuration.

    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param modelURL The model URL.
    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid Half instance or NSError object.
*/
+ (void)loadContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration completionHandler:(void (^)(Half * _Nullable model, NSError * _Nullable error))handler {
    [MLModel loadContentsOfURL:modelURL
                 configuration:configuration
             completionHandler:^(MLModel *model, NSError *error) {
        if (model != nil) {
            Half *typedModel = [[Half alloc] initWithMLModel:model];
            handler(typedModel, nil);
        } else {
            handler(nil, error);
        }
    }];
}

- (nullable HalfOutput *)predictionFromFeatures:(HalfInput *)input error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    return [self predictionFromFeatures:input options:[[MLPredictionOptions alloc] init] error:error];
}

- (nullable HalfOutput *)predictionFromFeatures:(HalfInput *)input options:(MLPredictionOptions *)options error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    id<MLFeatureProvider> outFeatures = [self.model predictionFromFeatures:input options:options error:error];
    if (!outFeatures) { return nil; }
    return [[HalfOutput alloc] initWithH_out:(MLMultiArray *)[outFeatures featureValueForName:@"h_out"].multiArrayValue opt_out:(MLMultiArray *)[outFeatures featureValueForName:@"opt_out"].multiArrayValue];
}

- (void)predictionFromFeatures:(HalfInput *)input completionHandler:(void (^)(HalfOutput * _Nullable output, NSError * _Nullable error))completionHandler {
    [self.model predictionFromFeatures:input completionHandler:^(id<MLFeatureProvider> prediction, NSError *predictionError) {
        if (prediction != nil) {
            HalfOutput *output = [[HalfOutput alloc] initWithH_out:(MLMultiArray *)[prediction featureValueForName:@"h_out"].multiArrayValue opt_out:(MLMultiArray *)[prediction featureValueForName:@"opt_out"].multiArrayValue];
            completionHandler(output, predictionError);
        } else {
            completionHandler(nil, predictionError);
        }
    }];
}

- (void)predictionFromFeatures:(HalfInput *)input options:(MLPredictionOptions *)options completionHandler:(void (^)(HalfOutput * _Nullable output, NSError * _Nullable error))completionHandler {
    [self.model predictionFromFeatures:input options:options completionHandler:^(id<MLFeatureProvider> prediction, NSError *predictionError) {
        if (prediction != nil) {
            HalfOutput *output = [[HalfOutput alloc] initWithH_out:(MLMultiArray *)[prediction featureValueForName:@"h_out"].multiArrayValue opt_out:(MLMultiArray *)[prediction featureValueForName:@"opt_out"].multiArrayValue];
            completionHandler(output, predictionError);
        } else {
            completionHandler(nil, predictionError);
        }
    }];
}

- (nullable HalfOutput *)predictionFromH:(MLMultiArray *)h opt:(nullable MLMultiArray *)opt error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    HalfInput *input_ = [[HalfInput alloc] initWithH:h opt:opt];
    return [self predictionFromFeatures:input_ error:error];
}

- (nullable NSArray<HalfOutput *> *)predictionsFromInputs:(NSArray<HalfInput*> *)inputArray options:(MLPredictionOptions *)options error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    id<MLBatchProvider> inBatch = [[MLArrayBatchProvider alloc] initWithFeatureProviderArray:inputArray];
    id<MLBatchProvider> outBatch = [self.model predictionsFromBatch:inBatch options:options error:error];
    if (!outBatch) { return nil; }
    NSMutableArray<HalfOutput*> *results = [NSMutableArray arrayWithCapacity:(NSUInteger)outBatch.count];
    for (NSInteger i = 0; i < outBatch.count; i++) {
        id<MLFeatureProvider> resultProvider = [outBatch featuresAtIndex:i];
        HalfOutput * result = [[HalfOutput alloc] initWithH_out:(MLMultiArray *)[resultProvider featureValueForName:@"h_out"].multiArrayValue opt_out:(MLMultiArray *)[resultProvider featureValueForName:@"opt_out"].multiArrayValue];
        [results addObject:result];
    }
    return results;
}

@end
