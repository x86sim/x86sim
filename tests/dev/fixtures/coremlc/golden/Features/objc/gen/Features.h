//
// Features.h
//
// This file was automatically generated and should not be edited.
//

#import <Foundation/Foundation.h>
#import <CoreML/CoreML.h>
#include <stdint.h>
#include <os/log.h>

NS_ASSUME_NONNULL_BEGIN

/// Model Prediction Input Type
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((visibility("hidden")))
@interface FeaturesInput : NSObject<MLFeatureProvider>

/// A count as integer value
@property (readwrite, nonatomic) int64_t count;

/// A scale as double value
@property (readwrite, nonatomic) double scale;

/// text as string value
@property (readwrite, nonatomic, strong) NSString * text;

/// A gray image as grayscale (kCVPixelFormatType_OneComponent8) image buffer, 64 pixels wide by 32 pixels high
@property (readwrite, nonatomic) CVPixelBufferRef gray;

/// A photo as color (kCVPixelFormatType_32BGRA) image buffer, 100 pixels wide by 100 pixels high
@property (readwrite, nonatomic) CVPixelBufferRef photo;

/// A tensor as 1 × 3 × 8 3-dimensional array of floats
@property (readwrite, nonatomic, strong) MLMultiArray * tensor;

/// flex as 2 by 4 matrix of doubles
@property (readwrite, nonatomic, strong) MLMultiArray * flex;

/// Integers as 5 element vector of 32-bit integers
@property (readwrite, nonatomic, strong) MLMultiArray * ints;

/// A map as dictionary of 64-bit integers to doubles
@property (readwrite, nonatomic, strong) NSDictionary<NSNumber *, NSNumber *> * map;

/// Words as sequence of strings
@property (readwrite, nonatomic, strong) NSArray<NSString *> * words;

/// Odd name as double value
@property (readwrite, nonatomic) double my_input_2;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithCount:(int64_t)count scale:(double)scale text:(NSString *)text gray:(CVPixelBufferRef)gray photo:(CVPixelBufferRef)photo tensor:(MLMultiArray *)tensor flex:(MLMultiArray *)flex ints:(MLMultiArray *)ints map:(NSDictionary<NSNumber *, NSNumber *> *)map words:(NSArray<NSString *> *)words my_input_2:(double)my_input_2 NS_DESIGNATED_INITIALIZER;

- (nullable instancetype)initWithCount:(int64_t)count scale:(double)scale text:(NSString *)text grayCGImage:(CGImageRef)gray photoCGImage:(CGImageRef)photo tensor:(MLMultiArray *)tensor flex:(MLMultiArray *)flex ints:(MLMultiArray *)ints map:(NSDictionary<NSNumber *, NSNumber *> *)map words:(NSArray<NSString *> *)words my_input_2:(double)my_input_2 error:(NSError * _Nullable __autoreleasing * _Nullable)error;

- (nullable instancetype)initWithCount:(int64_t)count scale:(double)scale text:(NSString *)text grayAtURL:(NSURL *)grayURL photoAtURL:(NSURL *)photoURL tensor:(MLMultiArray *)tensor flex:(MLMultiArray *)flex ints:(MLMultiArray *)ints map:(NSDictionary<NSNumber *, NSNumber *> *)map words:(NSArray<NSString *> *)words my_input_2:(double)my_input_2 error:(NSError * _Nullable __autoreleasing * _Nullable)error;

-(BOOL)setGrayWithCGImage:(CGImageRef)gray error:(NSError * _Nullable __autoreleasing * _Nullable)error ;
-(BOOL)setPhotoWithCGImage:(CGImageRef)photo error:(NSError * _Nullable __autoreleasing * _Nullable)error ;
-(BOOL)setGrayWithURL:(NSURL *)grayURL error:(NSError * _Nullable __autoreleasing * _Nullable)error ;
-(BOOL)setPhotoWithURL:(NSURL *)photoURL error:(NSError * _Nullable __autoreleasing * _Nullable)error ;
@end

/// Model Prediction Output Type
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((visibility("hidden")))
@interface FeaturesOutput : NSObject<MLFeatureProvider>

/// An array as 10 element vector of doubles
@property (readwrite, nonatomic, strong) MLMultiArray * out_array;

/// An image as color (kCVPixelFormatType_32BGRA) image buffer, 32 pixels wide by 32 pixels high
@property (readwrite, nonatomic) CVPixelBufferRef out_image;

/// A dictionary as dictionary of strings to doubles
@property (readwrite, nonatomic, strong) NSDictionary<NSString *, NSNumber *> * out_dict;

/// out_int as integer value
@property (readwrite, nonatomic) int64_t out_int;

/// A double as double value
@property (readwrite, nonatomic) double out_double;

/// A string as string value
@property (readwrite, nonatomic, strong) NSString * out_string;

/// A sequence as sequence of 64-bit integers
@property (readwrite, nonatomic, strong) NSArray<NSNumber *> * out_seq;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithOut_array:(MLMultiArray *)out_array out_image:(CVPixelBufferRef)out_image out_dict:(NSDictionary<NSString *, NSNumber *> *)out_dict out_int:(int64_t)out_int out_double:(double)out_double out_string:(NSString *)out_string out_seq:(NSArray<NSNumber *> *)out_seq NS_DESIGNATED_INITIALIZER;

@end

/// Class for model loading and prediction
API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0), tvos(13.0)) __attribute__((visibility("hidden")))
@interface Features : NSObject
@property (readonly, nonatomic, nullable) MLModel * model;

/**
    URL of the underlying .mlmodelc directory.
*/
+ (nullable NSURL *)URLOfModelInThisBundle;

/**
    Initialize Features instance from an existing MLModel object.

    Usually the application does not use this initializer unless it makes a subclass of Features.
    Such application may want to use `-[MLModel initWithContentsOfURL:configuration:error:]` and `+URLOfModelInThisBundle` to create a MLModel object to pass-in.
*/
- (instancetype)initWithMLModel:(MLModel *)model NS_DESIGNATED_INITIALIZER;

/**
    Initialize Features instance with the model in this bundle.
*/
- (nullable instancetype)init;

/**
    Initialize Features instance with the model in this bundle.

    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithConfiguration:(MLModelConfiguration *)configuration error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Initialize Features instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for Features.
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Initialize Features instance from the model URL.

    @param modelURL URL to the .mlmodelc directory for Features.
    @param configuration The model configuration object
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
*/
- (nullable instancetype)initWithContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Construct Features instance asynchronously with configuration.
    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid Features instance or NSError object.
*/
+ (void)loadWithConfiguration:(MLModelConfiguration *)configuration completionHandler:(void (^)(Features * _Nullable model, NSError * _Nullable error))handler API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((visibility("hidden")));

/**
    Construct Features instance asynchronously with URL of .mlmodelc directory and optional configuration.

    Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

    @param modelURL The model URL.
    @param configuration The model configuration
    @param handler When the model load completes successfully or unsuccessfully, the completion handler is invoked with a valid Features instance or NSError object.
*/
+ (void)loadContentsOfURL:(NSURL *)modelURL configuration:(MLModelConfiguration *)configuration completionHandler:(void (^)(Features * _Nullable model, NSError * _Nullable error))handler API_AVAILABLE(macos(11.0), ios(14.0), watchos(7.0), tvos(14.0)) __attribute__((visibility("hidden")));

/**
    Make a prediction using the standard interface
    @param input an instance of FeaturesInput to predict from
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the prediction as FeaturesOutput
*/
- (nullable FeaturesOutput *)predictionFromFeatures:(FeaturesInput *)input error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Make a prediction using the standard interface
    @param input an instance of FeaturesInput to predict from
    @param options prediction options
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the prediction as FeaturesOutput
*/
- (nullable FeaturesOutput *)predictionFromFeatures:(FeaturesInput *)input options:(MLPredictionOptions *)options error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Make an asynchronous prediction using the standard interface
    @param input an instance of FeaturesInput to predict from
    @param completionHandler a block that will be called upon completion of the prediction. error will be nil if no error occurred.
*/
- (void)predictionFromFeatures:(FeaturesInput *)input completionHandler:(void (^)(FeaturesOutput * _Nullable output, NSError * _Nullable error))completionHandler API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((visibility("hidden")));

/**
    Make an asynchronous prediction using the standard interface
    @param input an instance of FeaturesInput to predict from
    @param options prediction options
    @param completionHandler a block that will be called upon completion of the prediction. error will be nil if no error occurred.
*/
- (void)predictionFromFeatures:(FeaturesInput *)input options:(MLPredictionOptions *)options completionHandler:(void (^)(FeaturesOutput * _Nullable output, NSError * _Nullable error))completionHandler API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((visibility("hidden")));

/**
    Make a prediction using the convenience interface
    @param count A count as integer value
    @param scale A scale as double value
    @param text string value
    @param gray A gray image as grayscale (kCVPixelFormatType_OneComponent8) image buffer, 64 pixels wide by 32 pixels high
    @param photo A photo as color (kCVPixelFormatType_32BGRA) image buffer, 100 pixels wide by 100 pixels high
    @param tensor A tensor as 1 × 3 × 8 3-dimensional array of floats
    @param flex 2 by 4 matrix of doubles
    @param ints Integers as 5 element vector of 32-bit integers
    @param map A map as dictionary of 64-bit integers to doubles
    @param words Words as sequence of strings
    @param my_input_2 Odd name as double value
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the prediction as FeaturesOutput
*/
- (nullable FeaturesOutput *)predictionFromCount:(int64_t)count scale:(double)scale text:(NSString *)text gray:(CVPixelBufferRef)gray photo:(CVPixelBufferRef)photo tensor:(MLMultiArray *)tensor flex:(MLMultiArray *)flex ints:(MLMultiArray *)ints map:(NSDictionary<NSNumber *, NSNumber *> *)map words:(NSArray<NSString *> *)words my_input_2:(double)my_input_2 error:(NSError * _Nullable __autoreleasing * _Nullable)error;

/**
    Batch prediction
    @param inputArray array of FeaturesInput instances to obtain predictions from
    @param options prediction options
    @param error If an error occurs, upon return contains an NSError object that describes the problem. If you are not interested in possible errors, pass in NULL.
    @return the predictions as NSArray<FeaturesOutput *>
*/
- (nullable NSArray<FeaturesOutput *> *)predictionsFromInputs:(NSArray<FeaturesInput*> *)inputArray options:(MLPredictionOptions *)options error:(NSError * _Nullable __autoreleasing * _Nullable)error;
@end

NS_ASSUME_NONNULL_END
