//
// _2nd_model_v1.m
//
// This file was automatically generated and should not be edited.
//

#if !__has_feature(objc_arc)
#error This file must be compiled with automatic reference counting enabled (-fobjc-arc)
#endif

#import "_2nd_model_v1.h"

@implementation _2nd_model_v1Input

- (instancetype)initWithClass:(double)class_ default_:(double)default_ self_:(double)self_ Type_:(double)Type_ _1st:(double)_1st a_b:(double)a_b inputValue:(double)inputValue depth:(CVPixelBufferRef)depth four:(MLMultiArray *)four {
    self = [super init];
    if (self) {
        _class_ = class_;
        _default_ = default_;
        _self_ = self_;
        _Type_ = Type_;
        __1st = _1st;
        _a_b = a_b;
        _inputValue = inputValue;
        _depth = depth;
        CVPixelBufferRetain(_depth);
        _four = four;
    }
    return self;
}

- (void)dealloc {
    CVPixelBufferRelease(_depth);
}

- (nullable instancetype)initWithClass:(double)class_ default_:(double)default_ self_:(double)self_ Type_:(double)Type_ _1st:(double)_1st a_b:(double)a_b inputValue:(double)inputValue depthCGImage:(CGImageRef)depth four:(MLMultiArray *)four error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    if (self) {
        NSError *localError;
        BOOL result = YES;
        id retVal = nil;
        @autoreleasepool {
            do {
                MLFeatureValue * __depth = [MLFeatureValue featureValueWithCGImage:depth pixelsWide:16 pixelsHigh:8 pixelFormatType:kCVPixelFormatType_OneComponent16Half options:nil error:&localError];
                if (__depth == nil) {
                    result = NO;
                    break;
                }
                retVal = [self initWithClass:class_ default_:default_ self_:self_ Type_:Type_ _1st:_1st a_b:a_b inputValue:inputValue depth:(CVPixelBufferRef)__depth.imageBufferValue four:four];
            }
            while(0);
        }
        if (error != NULL) {
            *error = localError;
        }
        return result ? retVal : nil;
    }
    return self;
}

- (nullable instancetype)initWithClass:(double)class_ default_:(double)default_ self_:(double)self_ Type_:(double)Type_ _1st:(double)_1st a_b:(double)a_b inputValue:(double)inputValue depthAtURL:(NSURL *)depthURL four:(MLMultiArray *)four error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    if (self) {
        NSError *localError;
        BOOL result = YES;
        id retVal = nil;
        @autoreleasepool {
            do {
                MLFeatureValue * __depth = [MLFeatureValue featureValueWithImageAtURL:depthURL pixelsWide:16 pixelsHigh:8 pixelFormatType:kCVPixelFormatType_OneComponent16Half options:nil error:&localError];
                if (__depth == nil) {
                    result = NO;
                    break;
                }
                retVal = [self initWithClass:class_ default_:default_ self_:self_ Type_:Type_ _1st:_1st a_b:a_b inputValue:inputValue depth:(CVPixelBufferRef)__depth.imageBufferValue four:four];
            }
            while(0);
        }
        if (error != NULL) {
            *error = localError;
        }
        return result ? retVal : nil;
    }
    return self;
}

-(BOOL)setDepthWithCGImage:(CGImageRef)depth error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    NSError *localError;
    BOOL result = NO;
    @autoreleasepool {
        MLFeatureValue * __depth = [MLFeatureValue featureValueWithCGImage:depth pixelsWide:16 pixelsHigh:8 pixelFormatType:kCVPixelFormatType_OneComponent16Half options:nil error:&localError];
        if (__depth != nil) {
            CVPixelBufferRelease(self.depth);
            self.depth =  (CVPixelBufferRef)__depth.imageBufferValue;
            CVPixelBufferRetain(self.depth);
            result = YES;
        }
    }
    if (error != NULL) {
        *error = localError;
    }
    return result;
}

-(BOOL)setDepthWithURL:(NSURL *)depthURL error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    NSError *localError;
    BOOL result = NO;
    @autoreleasepool {
        MLFeatureValue * __depth = [MLFeatureValue featureValueWithImageAtURL:depthURL pixelsWide:16 pixelsHigh:8 pixelFormatType:kCVPixelFormatType_OneComponent16Half options:nil error:&localError];
        if (__depth != nil) {
            CVPixelBufferRelease(self.depth);
            self.depth =  (CVPixelBufferRef)__depth.imageBufferValue;
            CVPixelBufferRetain(self.depth);
            result = YES;
        }
    }
    if (error != NULL) {
        *error = localError;
    }
    return result;
}

- (NSSet<NSString *> *)featureNames {
    return [NSSet setWithArray:@[@"class", @"default", @"self", @"Type", @"1st", @"a.b", @"inputValue", @"depth", @"four"]];
}

- (nullable MLFeatureValue *)featureValueForName:(NSString *)featureName {
    if ([featureName isEqualToString:@"class"]) {
        return [MLFeatureValue featureValueWithDouble:self.class_];
    }
    if ([featureName isEqualToString:@"default"]) {
        return [MLFeatureValue featureValueWithDouble:self.default_];
    }
    if ([featureName isEqualToString:@"self"]) {
        return [MLFeatureValue featureValueWithDouble:self.self_];
    }
    if ([featureName isEqualToString:@"Type"]) {
        return [MLFeatureValue featureValueWithDouble:self.Type_];
    }
    if ([featureName isEqualToString:@"1st"]) {
        return [MLFeatureValue featureValueWithDouble:self._1st];
    }
    if ([featureName isEqualToString:@"a.b"]) {
        return [MLFeatureValue featureValueWithDouble:self.a_b];
    }
    if ([featureName isEqualToString:@"inputValue"]) {
        return [MLFeatureValue featureValueWithDouble:self.inputValue];
    }
    if ([featureName isEqualToString:@"depth"]) {
        return [MLFeatureValue featureValueWithPixelBuffer:self.depth];
    }
    if ([featureName isEqualToString:@"four"]) {
        return [MLFeatureValue featureValueWithMultiArray:self.four];
    }
    return nil;
}

@end

@implementation _2nd_model_v1Output

- (instancetype)initWithTokens:(NSArray<NSString *> *)tokens mask:(CVPixelBufferRef)mask featureNames:(int64_t)featureNames {
    self = [super init];
    if (self) {
        _tokens = tokens;
        _mask = mask;
        CVPixelBufferRetain(_mask);
        _featureNames = featureNames;
    }
    return self;
}

- (void)dealloc {
    CVPixelBufferRelease(_mask);
}

- (NSSet<NSString *> *)featureNames {
    return [NSSet setWithArray:@[@"tokens", @"mask", @"featureNames"]];
}

- (nullable MLFeatureValue *)featureValueForName:(NSString *)featureName {
    if ([featureName isEqualToString:@"tokens"]) {
        return [MLFeatureValue featureValueWithSequence:[MLSequence sequenceWithStringArray:self.tokens]];
    }
    if ([featureName isEqualToString:@"mask"]) {
        return [MLFeatureValue featureValueWithPixelBuffer:self.mask];
    }
    if ([featureName isEqualToString:@"featureNames"]) {
        return [MLFeatureValue featureValueWithInt64:self.featureNames];
    }
    return nil;
}

@end

@implementation _2nd_model_v1


/**
    URL of the underlying .mlmodelc directory.
*/
+ (nullable NSURL *)URLOfModelInThisBundle {
    NSString *assetPath = [[NSBundle bundleForClass:[self class]] pathForResource:@"_2nd_model_v1" ofType:@"mlmodelc"];
    if (nil == assetPath) { os_log_error(OS_LOG_DEFAULT, "Could not load _2nd_model_v1.mlmodelc in the bundle resource"); return nil; }
    return [NSURL fileURLWithPath:assetPath];
}


/**
    Initialize _2nd_model_v1 instance from an existing MLModel object.

    Usually the application does not use this initializer unless it makes a subclass of _2nd_model_v1.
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
    Initialize _2nd_model_v1 instance with the model in this bundle.
*/
- (nullable instancetype)init {
    return [self initWithContentsOfURL:(NSURL * _Nonnull)self.class.URLOfModelInThisBundle error:nil];
}


/**
    Initialize _2nd_model_v1 instance with the model in this bundle.

    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithConfiguration:(MLModelConfiguration *)configuration error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    return [self initWithContentsOfURL:(NSURL * _Nonnull)self.class.URLOfModelInThisBundle configuration:configuration error:error];
}


/**
    Initialize _2nd_model_v1 instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for _2nd_model_v1.
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    MLModel *model = [MLModel modelWithContentsOfURL:modelURL error:error];
    if (model == nil) { return nil; }
    return [self initWithMLModel:model];
}


/**
    Initialize _2nd_model_v1 instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for _2nd_model_v1.
    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    MLModel *model = [MLModel modelWithContentsOfURL:modelURL configuration:configuration error:error];
    if (model == nil) { return nil; }
    return [self initWithMLModel:model];
}


/**
    Construct _2nd_model_v1 instance asynchronously with configuration.
    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid _2nd_model_v1 instance or NSError object.
*/
+ (void)loadWithConfiguration:(MLModelConfiguration *)configuration completionHandler:(void (^)(_2nd_model_v1 * _Nullable model, NSError * _Nullable error))handler {
    [self loadContentsOfURL:(NSURL * _Nonnull)[self URLOfModelInThisBundle]
              configuration:configuration
          completionHandler:handler];
}


/**
    Construct _2nd_model_v1 instance asynchronously with URL of .mlmodelc directory and optional configuration.

    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param modelURL The model URL.
    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid _2nd_model_v1 instance or NSError object.
*/
+ (void)loadContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration completionHandler:(void (^)(_2nd_model_v1 * _Nullable model, NSError * _Nullable error))handler {
    [MLModel loadContentsOfURL:modelURL
                 configuration:configuration
             completionHandler:^(MLModel *model, NSError *error) {
        if (model != nil) {
            _2nd_model_v1 *typedModel = [[_2nd_model_v1 alloc] initWithMLModel:model];
            handler(typedModel, nil);
        } else {
            handler(nil, error);
        }
    }];
}

- (nullable _2nd_model_v1Output *)predictionFromFeatures:(_2nd_model_v1Input *)input error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    return [self predictionFromFeatures:input options:[[MLPredictionOptions alloc] init] error:error];
}

- (nullable _2nd_model_v1Output *)predictionFromFeatures:(_2nd_model_v1Input *)input options:(MLPredictionOptions *)options error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    id<MLFeatureProvider> outFeatures = [self.model predictionFromFeatures:input options:options error:error];
    if (!outFeatures) { return nil; }
    return [[_2nd_model_v1Output alloc] initWithTokens:(NSArray<NSString *> *)[outFeatures featureValueForName:@"tokens"].sequenceValue.stringValues mask:(CVPixelBufferRef)[outFeatures featureValueForName:@"mask"].imageBufferValue featureNames:[outFeatures featureValueForName:@"featureNames"].int64Value];
}

- (void)predictionFromFeatures:(_2nd_model_v1Input *)input completionHandler:(void (^)(_2nd_model_v1Output * _Nullable output, NSError * _Nullable error))completionHandler {
    [self.model predictionFromFeatures:input completionHandler:^(id<MLFeatureProvider> prediction, NSError *predictionError) {
        if (prediction != nil) {
            _2nd_model_v1Output *output = [[_2nd_model_v1Output alloc] initWithTokens:(NSArray<NSString *> *)[prediction featureValueForName:@"tokens"].sequenceValue.stringValues mask:(CVPixelBufferRef)[prediction featureValueForName:@"mask"].imageBufferValue featureNames:[prediction featureValueForName:@"featureNames"].int64Value];
            completionHandler(output, predictionError);
        } else {
            completionHandler(nil, predictionError);
        }
    }];
}

- (void)predictionFromFeatures:(_2nd_model_v1Input *)input options:(MLPredictionOptions *)options completionHandler:(void (^)(_2nd_model_v1Output * _Nullable output, NSError * _Nullable error))completionHandler {
    [self.model predictionFromFeatures:input options:options completionHandler:^(id<MLFeatureProvider> prediction, NSError *predictionError) {
        if (prediction != nil) {
            _2nd_model_v1Output *output = [[_2nd_model_v1Output alloc] initWithTokens:(NSArray<NSString *> *)[prediction featureValueForName:@"tokens"].sequenceValue.stringValues mask:(CVPixelBufferRef)[prediction featureValueForName:@"mask"].imageBufferValue featureNames:[prediction featureValueForName:@"featureNames"].int64Value];
            completionHandler(output, predictionError);
        } else {
            completionHandler(nil, predictionError);
        }
    }];
}

- (nullable _2nd_model_v1Output *)predictionFromClass:(double)class_ default_:(double)default_ self_:(double)self_ Type_:(double)Type_ _1st:(double)_1st a_b:(double)a_b inputValue:(double)inputValue depth:(CVPixelBufferRef)depth four:(MLMultiArray *)four error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    _2nd_model_v1Input *input_ = [[_2nd_model_v1Input alloc] initWithClass:class_ default_:default_ self_:self_ Type_:Type_ _1st:_1st a_b:a_b inputValue:inputValue depth:depth four:four];
    return [self predictionFromFeatures:input_ error:error];
}

- (nullable NSArray<_2nd_model_v1Output *> *)predictionsFromInputs:(NSArray<_2nd_model_v1Input*> *)inputArray options:(MLPredictionOptions *)options error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    id<MLBatchProvider> inBatch = [[MLArrayBatchProvider alloc] initWithFeatureProviderArray:inputArray];
    id<MLBatchProvider> outBatch = [self.model predictionsFromBatch:inBatch options:options error:error];
    if (!outBatch) { return nil; }
    NSMutableArray<_2nd_model_v1Output*> *results = [NSMutableArray arrayWithCapacity:(NSUInteger)outBatch.count];
    for (NSInteger i = 0; i < outBatch.count; i++) {
        id<MLFeatureProvider> resultProvider = [outBatch featuresAtIndex:i];
        _2nd_model_v1Output * result = [[_2nd_model_v1Output alloc] initWithTokens:(NSArray<NSString *> *)[resultProvider featureValueForName:@"tokens"].sequenceValue.stringValues mask:(CVPixelBufferRef)[resultProvider featureValueForName:@"mask"].imageBufferValue featureNames:[resultProvider featureValueForName:@"featureNames"].int64Value];
        [results addObject:result];
    }
    return results;
}

@end
