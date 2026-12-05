//
// _2nd_model_v1.h
//
// This file was automatically generated and should not be edited.
//

#import <Foundation/Foundation.h>
#import <CoreML/CoreML.h>
#include <stdint.h>
#include <os/log.h>

NS_ASSUME_NONNULL_BEGIN

/// Model Prediction Input Type
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((visibility("hidden")))
@interface _2nd_model_v1Input : NSObject<MLFeatureProvider>

/// class as double value
@property (readwrite, nonatomic) double class_;

/// default as double value
@property (readwrite, nonatomic) double default_;

/// self as double value
@property (readwrite, nonatomic) double self_;

/// Type as double value
@property (readwrite, nonatomic) double Type_;

/// 1st as double value
@property (readwrite, nonatomic) double _1st;

/// a.b as double value
@property (readwrite, nonatomic) double a_b;

/// inputValue as double value
@property (readwrite, nonatomic) double inputValue;

/// Depth as grayscale (kCVPixelFormatType_OneComponent16Half) image buffer, 16 pixels wide by 8 pixels high
@property (readwrite, nonatomic) CVPixelBufferRef depth;

/// four as 1 × 2 × 3 × 4 4-dimensional array of 32-bit integers
@property (readwrite, nonatomic, strong) MLMultiArray * four;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithClass:(double)class_ default_:(double)default_ self_:(double)self_ Type_:(double)Type_ _1st:(double)_1st a_b:(double)a_b inputValue:(double)inputValue depth:(CVPixelBufferRef)depth four:(MLMultiArray *)four NS_DESIGNATED_INITIALIZER;

- (nullable instancetype)initWithClass:(double)class_ default_:(double)default_ self_:(double)self_ Type_:(double)Type_ _1st:(double)_1st a_b:(double)a_b inputValue:(double)inputValue depthCGImage:(CGImageRef)depth four:(MLMultiArray *)four error:(NSError * _Nullable __autoreleasing * _Nullable)error;

- (nullable instancetype)initWithClass:(double)class_ default_:(double)default_ self_:(double)self_ Type_:(double)Type_ _1st:(double)_1st a_b:(double)a_b inputValue:(double)inputValue depthAtURL:(NSURL *)depthURL four:(MLMultiArray *)four error:(NSError * _Nullable __autoreleasing * _Nullable)error;

-(BOOL)setDepthWithCGImage:(CGImageRef)depth error:(NSError * _Nullable __autoreleasing * _Nullable)error ;
-(BOOL)setDepthWithURL:(NSURL *)depthURL error:(NSError * _Nullable __autoreleasing * _Nullable)error ;
@end

/// Model Prediction Output Type
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((visibility("hidden")))
@interface _2nd_model_v1Output : NSObject<MLFeatureProvider>

/// Tokens as sequence of strings
@property (readwrite, nonatomic, strong) NSArray<NSString *> * tokens;

/// A mask as grayscale (kCVPixelFormatType_OneComponent8) image buffer, 16 pixels wide by 8 pixels high
@property (readwrite, nonatomic) CVPixelBufferRef mask;

/// Clash as integer value
@property (readwrite, nonatomic) int64_t featureNames;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithTokens:(NSArray<NSString *> *)tokens mask:(CVPixelBufferRef)mask featureNames:(int64_t)featureNames NS_DESIGNATED_INITIALIZER;

@end

/// Class for model loading and prediction
API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((visibility("hidden")))
@interface _2nd_model_v1 : NSObject
@property (readonly, nonatomic, nullable) MLModel * model;

/**
    URL of the underlying .mlmodelc directory.
*/
+ (nullable NSURL *)URLOfModelInThisBundle;

/**
    Initialize _2nd_model_v1 instance from an existing MLModel object.

    Usually the application does not use this initializer unless it makes a subclass of _2nd_model_v1.
    Such application may want to use `-[MLModel initWithContentsOfURL:configuration:error:]` and `+URLOfModelInThisBundle` to create a MLModel object to pass-in.
*/
- (instancetype)initWithMLModel:(MLModel *)model NS_DESIGNATED_INITIALIZER;

/**
    Initialize _2nd_model_v1 instance with the model in this bundle.
*/
- (nullable instancetype)init;

/**
    Initialize _2nd_model_v1 instance with the model in this bundle.

    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithConfiguration:(MLModelConfiguration *)configuration error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Initialize _2nd_model_v1 instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for _2nd_model_v1.
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Initialize _2nd_model_v1 instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for _2nd_model_v1.
    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Construct _2nd_model_v1 instance asynchronously with configuration.
    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid _2nd_model_v1 instance or NSError object.
*/
+ (void)loadWithConfiguration:(MLModelConfiguration *)configuration completionHandler:(void (^)(_2nd_model_v1 * _Nullable model, NSError * _Nullable error))handler;

/**
    Construct _2nd_model_v1 instance asynchronously with URL of .mlmodelc directory and optional configuration.

    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param modelURL The model URL.
    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid _2nd_model_v1 instance or NSError object.
*/
+ (void)loadContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration completionHandler:(void (^)(_2nd_model_v1 * _Nullable model, NSError * _Nullable error))handler;

/**
    Make a prediction using the standard interface
    @param input an instance of _2nd_model_v1Input to predict from
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the prediction as _2nd_model_v1Output
*/
- (nullable _2nd_model_v1Output *)predictionFromFeatures:(_2nd_model_v1Input *)input error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Make a prediction using the standard interface
    @param input an instance of _2nd_model_v1Input to predict from
    @param options prediction options
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the prediction as _2nd_model_v1Output
*/
- (nullable _2nd_model_v1Output *)predictionFromFeatures:(_2nd_model_v1Input *)input options:(MLPredictionOptions *)options error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Make an asynchronous prediction using the standard interface
    @param input an instance of _2nd_model_v1Input to predict from
    @param completionHandler a block that will be called upon completion of the prediction. error will be nil if no error occurred.
*/
- (void)predictionFromFeatures:(_2nd_model_v1Input *)input completionHandler:(void (^)(_2nd_model_v1Output * _Nullable output, NSError * _Nullable error))completionHandler API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((visibility("hidden")));

/**
    Make an asynchronous prediction using the standard interface
    @param input an instance of _2nd_model_v1Input to predict from
    @param options prediction options
    @param completionHandler a block that will be called upon completion of the prediction. error will be nil if no error occurred.
*/
- (void)predictionFromFeatures:(_2nd_model_v1Input *)input options:(MLPredictionOptions *)options completionHandler:(void (^)(_2nd_model_v1Output * _Nullable output, NSError * _Nullable error))completionHandler API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((visibility("hidden")));

/**
    Make a prediction using the convenience interface
    @param class_ double value
    @param default_ double value
    @param self_ double value
    @param Type_ double value
    @param _1st double value
    @param a_b double value
    @param inputValue double value
    @param depth Depth as grayscale (kCVPixelFormatType_OneComponent16Half) image buffer, 16 pixels wide by 8 pixels high
    @param four 1 × 2 × 3 × 4 4-dimensional array of 32-bit integers
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the prediction as _2nd_model_v1Output
*/
- (nullable _2nd_model_v1Output *)predictionFromClass:(double)class_ default_:(double)default_ self_:(double)self_ Type_:(double)Type_ _1st:(double)_1st a_b:(double)a_b inputValue:(double)inputValue depth:(CVPixelBufferRef)depth four:(MLMultiArray *)four error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Batch prediction
    @param inputArray array of _2nd_model_v1Input instances to obtain predictions from
    @param options prediction options
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the predictions as NSArray<_2nd_model_v1Output *>
*/
- (nullable NSArray<_2nd_model_v1Output *> *)predictionsFromInputs:(NSArray<_2nd_model_v1Input*> *)inputArray options:(MLPredictionOptions *)options error:(NSError * _Nullable __autoreleasing * _Nullable)error;
@end

NS_ASSUME_NONNULL_END
