//
// Features.m
//
// This file was automatically generated and should not be edited.
//

#if !__has_feature(objc_arc)
#error This file must be compiled with automatic reference counting enabled (-fobjc-arc)
#endif

#import "Features.h"

@implementation FeaturesInput

- (instancetype)initWithCount:(int64_t)count scale:(double)scale text:(NSString *)text gray:(CVPixelBufferRef)gray photo:(CVPixelBufferRef)photo tensor:(MLMultiArray *)tensor flex:(MLMultiArray *)flex ints:(MLMultiArray *)ints map:(NSDictionary<NSNumber *, NSNumber *> *)map words:(NSArray<NSString *> *)words my_input_2:(double)my_input_2 {
    self = [super init];
    if (self) {
        _count = count;
        _scale = scale;
        _text = text;
        _gray = gray;
        CVPixelBufferRetain(_gray);
        _photo = photo;
        CVPixelBufferRetain(_photo);
        _tensor = tensor;
        _flex = flex;
        _ints = ints;
        _map = map;
        _words = words;
        _my_input_2 = my_input_2;
    }
    return self;
}

- (void)dealloc {
    CVPixelBufferRelease(_gray);
    CVPixelBufferRelease(_photo);
}

- (nullable instancetype)initWithCount:(int64_t)count scale:(double)scale text:(NSString *)text grayCGImage:(CGImageRef)gray photoCGImage:(CGImageRef)photo tensor:(MLMultiArray *)tensor flex:(MLMultiArray *)flex ints:(MLMultiArray *)ints map:(NSDictionary<NSNumber *, NSNumber *> *)map words:(NSArray<NSString *> *)words my_input_2:(double)my_input_2 error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    if (self) {
        NSError *localError;
        BOOL result = YES;
        id retVal = nil;
        @autoreleasepool {
            do {
                MLFeatureValue * __gray = [MLFeatureValue featureValueWithCGImage:gray pixelsWide:64 pixelsHigh:32 pixelFormatType:kCVPixelFormatType_OneComponent8 options:nil error:&localError];
                if (__gray == nil) {
                    result = NO;
                    break;
                }
                MLFeatureValue * __photo = [MLFeatureValue featureValueWithCGImage:photo pixelsWide:100 pixelsHigh:100 pixelFormatType:kCVPixelFormatType_32BGRA options:nil error:&localError];
                if (__photo == nil) {
                    result = NO;
                    break;
                }
                retVal = [self initWithCount:count scale:scale text:text gray:(CVPixelBufferRef)__gray.imageBufferValue photo:(CVPixelBufferRef)__photo.imageBufferValue tensor:tensor flex:flex ints:ints map:map words:words my_input_2:my_input_2];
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

- (nullable instancetype)initWithCount:(int64_t)count scale:(double)scale text:(NSString *)text grayAtURL:(NSURL *)grayURL photoAtURL:(NSURL *)photoURL tensor:(MLMultiArray *)tensor flex:(MLMultiArray *)flex ints:(MLMultiArray *)ints map:(NSDictionary<NSNumber *, NSNumber *> *)map words:(NSArray<NSString *> *)words my_input_2:(double)my_input_2 error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    if (self) {
        NSError *localError;
        BOOL result = YES;
        id retVal = nil;
        @autoreleasepool {
            do {
                MLFeatureValue * __gray = [MLFeatureValue featureValueWithImageAtURL:grayURL pixelsWide:64 pixelsHigh:32 pixelFormatType:kCVPixelFormatType_OneComponent8 options:nil error:&localError];
                if (__gray == nil) {
                    result = NO;
                    break;
                }
                MLFeatureValue * __photo = [MLFeatureValue featureValueWithImageAtURL:photoURL pixelsWide:100 pixelsHigh:100 pixelFormatType:kCVPixelFormatType_32BGRA options:nil error:&localError];
                if (__photo == nil) {
                    result = NO;
                    break;
                }
                retVal = [self initWithCount:count scale:scale text:text gray:(CVPixelBufferRef)__gray.imageBufferValue photo:(CVPixelBufferRef)__photo.imageBufferValue tensor:tensor flex:flex ints:ints map:map words:words my_input_2:my_input_2];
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

-(BOOL)setGrayWithCGImage:(CGImageRef)gray error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    NSError *localError;
    BOOL result = NO;
    @autoreleasepool {
        MLFeatureValue * __gray = [MLFeatureValue featureValueWithCGImage:gray pixelsWide:64 pixelsHigh:32 pixelFormatType:kCVPixelFormatType_OneComponent8 options:nil error:&localError];
        if (__gray != nil) {
            CVPixelBufferRelease(self.gray);
            self.gray =  (CVPixelBufferRef)__gray.imageBufferValue;
            CVPixelBufferRetain(self.gray);
            result = YES;
        }
    }
    if (error != NULL) {
        *error = localError;
    }
    return result;
}

-(BOOL)setPhotoWithCGImage:(CGImageRef)photo error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    NSError *localError;
    BOOL result = NO;
    @autoreleasepool {
        MLFeatureValue * __photo = [MLFeatureValue featureValueWithCGImage:photo pixelsWide:100 pixelsHigh:100 pixelFormatType:kCVPixelFormatType_32BGRA options:nil error:&localError];
        if (__photo != nil) {
            CVPixelBufferRelease(self.photo);
            self.photo =  (CVPixelBufferRef)__photo.imageBufferValue;
            CVPixelBufferRetain(self.photo);
            result = YES;
        }
    }
    if (error != NULL) {
        *error = localError;
    }
    return result;
}

-(BOOL)setGrayWithURL:(NSURL *)grayURL error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    NSError *localError;
    BOOL result = NO;
    @autoreleasepool {
        MLFeatureValue * __gray = [MLFeatureValue featureValueWithImageAtURL:grayURL pixelsWide:64 pixelsHigh:32 pixelFormatType:kCVPixelFormatType_OneComponent8 options:nil error:&localError];
        if (__gray != nil) {
            CVPixelBufferRelease(self.gray);
            self.gray =  (CVPixelBufferRef)__gray.imageBufferValue;
            CVPixelBufferRetain(self.gray);
            result = YES;
        }
    }
    if (error != NULL) {
        *error = localError;
    }
    return result;
}

-(BOOL)setPhotoWithURL:(NSURL *)photoURL error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    NSError *localError;
    BOOL result = NO;
    @autoreleasepool {
        MLFeatureValue * __photo = [MLFeatureValue featureValueWithImageAtURL:photoURL pixelsWide:100 pixelsHigh:100 pixelFormatType:kCVPixelFormatType_32BGRA options:nil error:&localError];
        if (__photo != nil) {
            CVPixelBufferRelease(self.photo);
            self.photo =  (CVPixelBufferRef)__photo.imageBufferValue;
            CVPixelBufferRetain(self.photo);
            result = YES;
        }
    }
    if (error != NULL) {
        *error = localError;
    }
    return result;
}

- (NSSet<NSString *> *)featureNames {
    return [NSSet setWithArray:@[@"count", @"scale", @"text", @"gray", @"photo", @"tensor", @"flex", @"ints", @"map", @"words", @"my-input 2"]];
}

- (nullable MLFeatureValue *)featureValueForName:(NSString *)featureName {
    if ([featureName isEqualToString:@"count"]) {
        return [MLFeatureValue featureValueWithInt64:self.count];
    }
    if ([featureName isEqualToString:@"scale"]) {
        return [MLFeatureValue featureValueWithDouble:self.scale];
    }
    if ([featureName isEqualToString:@"text"]) {
        return [MLFeatureValue featureValueWithString:self.text];
    }
    if ([featureName isEqualToString:@"gray"]) {
        return [MLFeatureValue featureValueWithPixelBuffer:self.gray];
    }
    if ([featureName isEqualToString:@"photo"]) {
        return [MLFeatureValue featureValueWithPixelBuffer:self.photo];
    }
    if ([featureName isEqualToString:@"tensor"]) {
        return [MLFeatureValue featureValueWithMultiArray:self.tensor];
    }
    if ([featureName isEqualToString:@"flex"]) {
        return [MLFeatureValue featureValueWithMultiArray:self.flex];
    }
    if ([featureName isEqualToString:@"ints"]) {
        return [MLFeatureValue featureValueWithMultiArray:self.ints];
    }
    if ([featureName isEqualToString:@"map"]) {
        return [MLFeatureValue featureValueWithDictionary:self.map error:nil];
    }
    if ([featureName isEqualToString:@"words"]) {
        return [MLFeatureValue featureValueWithSequence:[MLSequence sequenceWithStringArray:self.words]];
    }
    if ([featureName isEqualToString:@"my-input 2"]) {
        return [MLFeatureValue featureValueWithDouble:self.my_input_2];
    }
    return nil;
}

@end

@implementation FeaturesOutput

- (instancetype)initWithOut_array:(MLMultiArray *)out_array out_image:(CVPixelBufferRef)out_image out_dict:(NSDictionary<NSString *, NSNumber *> *)out_dict out_int:(int64_t)out_int out_double:(double)out_double out_string:(NSString *)out_string out_seq:(NSArray<NSNumber *> *)out_seq {
    self = [super init];
    if (self) {
        _out_array = out_array;
        _out_image = out_image;
        CVPixelBufferRetain(_out_image);
        _out_dict = out_dict;
        _out_int = out_int;
        _out_double = out_double;
        _out_string = out_string;
        _out_seq = out_seq;
    }
    return self;
}

- (void)dealloc {
    CVPixelBufferRelease(_out_image);
}

- (NSSet<NSString *> *)featureNames {
    return [NSSet setWithArray:@[@"out_array", @"out_image", @"out_dict", @"out_int", @"out_double", @"out_string", @"out_seq"]];
}

- (nullable MLFeatureValue *)featureValueForName:(NSString *)featureName {
    if ([featureName isEqualToString:@"out_array"]) {
        return [MLFeatureValue featureValueWithMultiArray:self.out_array];
    }
    if ([featureName isEqualToString:@"out_image"]) {
        return [MLFeatureValue featureValueWithPixelBuffer:self.out_image];
    }
    if ([featureName isEqualToString:@"out_dict"]) {
        return [MLFeatureValue featureValueWithDictionary:self.out_dict error:nil];
    }
    if ([featureName isEqualToString:@"out_int"]) {
        return [MLFeatureValue featureValueWithInt64:self.out_int];
    }
    if ([featureName isEqualToString:@"out_double"]) {
        return [MLFeatureValue featureValueWithDouble:self.out_double];
    }
    if ([featureName isEqualToString:@"out_string"]) {
        return [MLFeatureValue featureValueWithString:self.out_string];
    }
    if ([featureName isEqualToString:@"out_seq"]) {
        return [MLFeatureValue featureValueWithSequence:[MLSequence sequenceWithInt64Array:self.out_seq]];
    }
    return nil;
}

@end

@implementation Features


/**
    URL of the underlying .mlmodelc directory.
*/
+ (nullable NSURL *)URLOfModelInThisBundle {
    NSString *assetPath = [[NSBundle bundleForClass:[self class]] pathForResource:@"Features" ofType:@"mlmodelc"];
    if (nil == assetPath) { os_log_error(OS_LOG_DEFAULT, "Could not load Features.mlmodelc in the bundle resource"); return nil; }
    return [NSURL fileURLWithPath:assetPath];
}


/**
    Initialize Features instance from an existing MLModel object.

    Usually the application does not use this initializer unless it makes a subclass of Features.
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
    Initialize Features instance with the model in this bundle.
*/
- (nullable instancetype)init {
    return [self initWithContentsOfURL:(NSURL * _Nonnull)self.class.URLOfModelInThisBundle error:nil];
}


/**
    Initialize Features instance with the model in this bundle.

    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithConfiguration:(MLModelConfiguration *)configuration error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    return [self initWithContentsOfURL:(NSURL * _Nonnull)self.class.URLOfModelInThisBundle configuration:configuration error:error];
}


/**
    Initialize Features instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for Features.
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    MLModel *model = [MLModel modelWithContentsOfURL:modelURL error:error];
    if (model == nil) { return nil; }
    return [self initWithMLModel:model];
}


/**
    Initialize Features instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for Features.
    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    MLModel *model = [MLModel modelWithContentsOfURL:modelURL configuration:configuration error:error];
    if (model == nil) { return nil; }
    return [self initWithMLModel:model];
}


/**
    Construct Features instance asynchronously with configuration.
    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid Features instance or NSError object.
*/
+ (void)loadWithConfiguration:(MLModelConfiguration *)configuration completionHandler:(void (^)(Features * _Nullable model, NSError * _Nullable error))handler {
    [self loadContentsOfURL:(NSURL * _Nonnull)[self URLOfModelInThisBundle]
              configuration:configuration
          completionHandler:handler];
}


/**
    Construct Features instance asynchronously with URL of .mlmodelc directory and optional configuration.

    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param modelURL The model URL.
    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid Features instance or NSError object.
*/
+ (void)loadContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration completionHandler:(void (^)(Features * _Nullable model, NSError * _Nullable error))handler {
    [MLModel loadContentsOfURL:modelURL
                 configuration:configuration
             completionHandler:^(MLModel *model, NSError *error) {
        if (model != nil) {
            Features *typedModel = [[Features alloc] initWithMLModel:model];
            handler(typedModel, nil);
        } else {
            handler(nil, error);
        }
    }];
}

- (nullable FeaturesOutput *)predictionFromFeatures:(FeaturesInput *)input error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    return [self predictionFromFeatures:input options:[[MLPredictionOptions alloc] init] error:error];
}

- (nullable FeaturesOutput *)predictionFromFeatures:(FeaturesInput *)input options:(MLPredictionOptions *)options error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    id<MLFeatureProvider> outFeatures = [self.model predictionFromFeatures:input options:options error:error];
    if (!outFeatures) { return nil; }
    return [[FeaturesOutput alloc] initWithOut_array:(MLMultiArray *)[outFeatures featureValueForName:@"out_array"].multiArrayValue out_image:(CVPixelBufferRef)[outFeatures featureValueForName:@"out_image"].imageBufferValue out_dict:(NSDictionary<NSString *, NSNumber *> *)[outFeatures featureValueForName:@"out_dict"].dictionaryValue out_int:[outFeatures featureValueForName:@"out_int"].int64Value out_double:[outFeatures featureValueForName:@"out_double"].doubleValue out_string:(NSString *)[outFeatures featureValueForName:@"out_string"].stringValue out_seq:(NSArray<NSNumber *> *)[outFeatures featureValueForName:@"out_seq"].sequenceValue.int64Values];
}

- (void)predictionFromFeatures:(FeaturesInput *)input completionHandler:(void (^)(FeaturesOutput * _Nullable output, NSError * _Nullable error))completionHandler {
    [self.model predictionFromFeatures:input completionHandler:^(id<MLFeatureProvider> prediction, NSError *predictionError) {
        if (prediction != nil) {
            FeaturesOutput *output = [[FeaturesOutput alloc] initWithOut_array:(MLMultiArray *)[prediction featureValueForName:@"out_array"].multiArrayValue out_image:(CVPixelBufferRef)[prediction featureValueForName:@"out_image"].imageBufferValue out_dict:(NSDictionary<NSString *, NSNumber *> *)[prediction featureValueForName:@"out_dict"].dictionaryValue out_int:[prediction featureValueForName:@"out_int"].int64Value out_double:[prediction featureValueForName:@"out_double"].doubleValue out_string:(NSString *)[prediction featureValueForName:@"out_string"].stringValue out_seq:(NSArray<NSNumber *> *)[prediction featureValueForName:@"out_seq"].sequenceValue.int64Values];
            completionHandler(output, predictionError);
        } else {
            completionHandler(nil, predictionError);
        }
    }];
}

- (void)predictionFromFeatures:(FeaturesInput *)input options:(MLPredictionOptions *)options completionHandler:(void (^)(FeaturesOutput * _Nullable output, NSError * _Nullable error))completionHandler {
    [self.model predictionFromFeatures:input options:options completionHandler:^(id<MLFeatureProvider> prediction, NSError *predictionError) {
        if (prediction != nil) {
            FeaturesOutput *output = [[FeaturesOutput alloc] initWithOut_array:(MLMultiArray *)[prediction featureValueForName:@"out_array"].multiArrayValue out_image:(CVPixelBufferRef)[prediction featureValueForName:@"out_image"].imageBufferValue out_dict:(NSDictionary<NSString *, NSNumber *> *)[prediction featureValueForName:@"out_dict"].dictionaryValue out_int:[prediction featureValueForName:@"out_int"].int64Value out_double:[prediction featureValueForName:@"out_double"].doubleValue out_string:(NSString *)[prediction featureValueForName:@"out_string"].stringValue out_seq:(NSArray<NSNumber *> *)[prediction featureValueForName:@"out_seq"].sequenceValue.int64Values];
            completionHandler(output, predictionError);
        } else {
            completionHandler(nil, predictionError);
        }
    }];
}

- (nullable FeaturesOutput *)predictionFromCount:(int64_t)count scale:(double)scale text:(NSString *)text gray:(CVPixelBufferRef)gray photo:(CVPixelBufferRef)photo tensor:(MLMultiArray *)tensor flex:(MLMultiArray *)flex ints:(MLMultiArray *)ints map:(NSDictionary<NSNumber *, NSNumber *> *)map words:(NSArray<NSString *> *)words my_input_2:(double)my_input_2 error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    FeaturesInput *input_ = [[FeaturesInput alloc] initWithCount:count scale:scale text:text gray:gray photo:photo tensor:tensor flex:flex ints:ints map:map words:words my_input_2:my_input_2];
    return [self predictionFromFeatures:input_ error:error];
}

- (nullable NSArray<FeaturesOutput *> *)predictionsFromInputs:(NSArray<FeaturesInput*> *)inputArray options:(MLPredictionOptions *)options error:(NSError * _Nullable __autoreleasing * _Nullable)error {
    id<MLBatchProvider> inBatch = [[MLArrayBatchProvider alloc] initWithFeatureProviderArray:inputArray];
    id<MLBatchProvider> outBatch = [self.model predictionsFromBatch:inBatch options:options error:error];
    if (!outBatch) { return nil; }
    NSMutableArray<FeaturesOutput*> *results = [NSMutableArray arrayWithCapacity:(NSUInteger)outBatch.count];
    for (NSInteger i = 0; i < outBatch.count; i++) {
        id<MLFeatureProvider> resultProvider = [outBatch featuresAtIndex:i];
        FeaturesOutput * result = [[FeaturesOutput alloc] initWithOut_array:(MLMultiArray *)[resultProvider featureValueForName:@"out_array"].multiArrayValue out_image:(CVPixelBufferRef)[resultProvider featureValueForName:@"out_image"].imageBufferValue out_dict:(NSDictionary<NSString *, NSNumber *> *)[resultProvider featureValueForName:@"out_dict"].dictionaryValue out_int:[resultProvider featureValueForName:@"out_int"].int64Value out_double:[resultProvider featureValueForName:@"out_double"].doubleValue out_string:(NSString *)[resultProvider featureValueForName:@"out_string"].stringValue out_seq:(NSArray<NSNumber *> *)[resultProvider featureValueForName:@"out_seq"].sequenceValue.int64Values];
        [results addObject:result];
    }
    return results;
}

@end
