//
// _2nd_model_v1.swift
//
// This file was automatically generated and should not be edited.
//

@preconcurrency import CoreML


/// Model Prediction Input Type
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *)
public class _2nd_model_v1Input : MLFeatureProvider {

    /// class as double value
    public var class_: Double

    /// default as double value
    public var default_: Double

    /// self as double value
    public var self_: Double

    /// Type as double value
    public var Type_: Double

    /// 1st as double value
    public var _1st: Double

    /// a.b as double value
    public var a_b: Double

    /// inputValue as double value
    public var inputValue: Double

    /// Depth as grayscale (kCVPixelFormatType_OneComponent16Half) image buffer, 16 pixels wide by 8 pixels high
    public var depth: CVPixelBuffer

    /// four as 1 × 2 × 3 × 4 4-dimensional array of 32-bit integers
    public var four: MLMultiArray

    public var featureNames: Set<String> { ["class", "default", "self", "Type", "1st", "a.b", "inputValue", "depth", "four"] }

    public func featureValue(for featureName: String) -> MLFeatureValue? {
        if featureName == "class" {
            return MLFeatureValue(double: class_)
        }
        if featureName == "default" {
            return MLFeatureValue(double: default_)
        }
        if featureName == "self" {
            return MLFeatureValue(double: self_)
        }
        if featureName == "Type" {
            return MLFeatureValue(double: Type_)
        }
        if featureName == "1st" {
            return MLFeatureValue(double: _1st)
        }
        if featureName == "a.b" {
            return MLFeatureValue(double: a_b)
        }
        if featureName == "inputValue" {
            return MLFeatureValue(double: inputValue)
        }
        if featureName == "depth" {
            return MLFeatureValue(pixelBuffer: depth)
        }
        if featureName == "four" {
            return MLFeatureValue(multiArray: four)
        }
        return nil
    }

    public init(class_: Double, default_: Double, self_: Double, Type_: Double, _1st: Double, a_b: Double, inputValue: Double, depth: CVPixelBuffer, four: MLMultiArray) {
        self.class_ = class_
        self.default_ = default_
        self.self_ = self_
        self.Type_ = Type_
        self._1st = _1st
        self.a_b = a_b
        self.inputValue = inputValue
        self.depth = depth
        self.four = four
    }

    public convenience init(class_: Double, default_: Double, self_: Double, Type_: Double, _1st: Double, a_b: Double, inputValue: Double, depth: CVPixelBuffer, four: MLShapedArray<Int32>) {
        self.init(class_: class_, default_: default_, self_: self_, Type_: Type_, _1st: _1st, a_b: a_b, inputValue: inputValue, depth: depth, four: MLMultiArray(four))
    }

    public convenience init(class_: Double, default_: Double, self_: Double, Type_: Double, _1st: Double, a_b: Double, inputValue: Double, depthWith depth: CGImage, four: MLMultiArray) throws {
        self.init(class_: class_, default_: default_, self_: self_, Type_: Type_, _1st: _1st, a_b: a_b, inputValue: inputValue, depth: try MLFeatureValue(cgImage: depth, pixelsWide: 16, pixelsHigh: 8, pixelFormatType: kCVPixelFormatType_OneComponent16Half, options: nil).imageBufferValue!, four: four)
    }

    public convenience init(class_: Double, default_: Double, self_: Double, Type_: Double, _1st: Double, a_b: Double, inputValue: Double, depthWith depth: CGImage, four: MLShapedArray<Int32>) throws {
        self.init(class_: class_, default_: default_, self_: self_, Type_: Type_, _1st: _1st, a_b: a_b, inputValue: inputValue, depth: try MLFeatureValue(cgImage: depth, pixelsWide: 16, pixelsHigh: 8, pixelFormatType: kCVPixelFormatType_OneComponent16Half, options: nil).imageBufferValue!, four: MLMultiArray(four))
    }

    public convenience init(class_: Double, default_: Double, self_: Double, Type_: Double, _1st: Double, a_b: Double, inputValue: Double, depthAt depth: URL, four: MLMultiArray) throws {
        self.init(class_: class_, default_: default_, self_: self_, Type_: Type_, _1st: _1st, a_b: a_b, inputValue: inputValue, depth: try MLFeatureValue(imageAt: depth, pixelsWide: 16, pixelsHigh: 8, pixelFormatType: kCVPixelFormatType_OneComponent16Half, options: nil).imageBufferValue!, four: four)
    }

    public convenience init(class_: Double, default_: Double, self_: Double, Type_: Double, _1st: Double, a_b: Double, inputValue: Double, depthAt depth: URL, four: MLShapedArray<Int32>) throws {
        self.init(class_: class_, default_: default_, self_: self_, Type_: Type_, _1st: _1st, a_b: a_b, inputValue: inputValue, depth: try MLFeatureValue(imageAt: depth, pixelsWide: 16, pixelsHigh: 8, pixelFormatType: kCVPixelFormatType_OneComponent16Half, options: nil).imageBufferValue!, four: MLMultiArray(four))
    }

    public func setDepth(with depth: CGImage) throws  {
        self.depth = try MLFeatureValue(cgImage: depth, pixelsWide: 16, pixelsHigh: 8, pixelFormatType: kCVPixelFormatType_OneComponent16Half, options: nil).imageBufferValue!
    }

    public func setDepth(with depth: URL) throws  {
        self.depth = try MLFeatureValue(imageAt: depth, pixelsWide: 16, pixelsHigh: 8, pixelFormatType: kCVPixelFormatType_OneComponent16Half, options: nil).imageBufferValue!
    }

}


/// Model Prediction Output Type
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *)
public class _2nd_model_v1Output : MLFeatureProvider {

    /// Source provided by CoreML
    private let provider : any MLFeatureProvider

    /// Tokens as sequence of strings
    public var tokens: [String] {
        provider.featureValue(for: "tokens")!.sequenceValue!.stringValues
    }

    /// A mask as grayscale (kCVPixelFormatType_OneComponent8) image buffer, 16 pixels wide by 8 pixels high
    public var mask: CVPixelBuffer {
        provider.featureValue(for: "mask")!.imageBufferValue!
    }

    /// Clash as integer value
    public var featureNames: Int64 {
        provider.featureValue(for: "featureNames")!.int64Value
    }

    public var featureNames: Set<String> {
        provider.featureNames
    }

    public func featureValue(for featureName: String) -> MLFeatureValue? {
        provider.featureValue(for: featureName)
    }

    public init(tokens: [String], mask: CVPixelBuffer, featureNames: Int64) {
        self.provider = try! MLDictionaryFeatureProvider(dictionary: ["tokens" : MLFeatureValue(sequence: MLSequence(strings: tokens)), "mask" : MLFeatureValue(pixelBuffer: mask), "featureNames" : MLFeatureValue(int64: featureNames)])
    }

    public init(features: any MLFeatureProvider) {
        self.provider = features
    }
}


/// Class for model loading and prediction
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *)
@objc public class _2nd_model_v1:NSObject {
    public let model: MLModel

    /// URL of model assuming it was installed in the same bundle as this class
    class var urlOfModelInThisBundle : URL {
        let bundle = Bundle(for: self)
        return bundle.url(forResource: "2nd model-v1", withExtension:"mlmodelc")!
    }

    /**
        Construct _2nd_model_v1 instance with an existing MLModel object.

        Usually the application does not use this initializer unless it makes a subclass of _2nd_model_v1.
        Such application may want to use `MLModel(contentsOfURL:configuration:)` and `_2nd_model_v1.urlOfModelInThisBundle` to create a MLModel object to pass-in.

        - parameters:
          - model: MLModel object
    */
    init(model: MLModel) {
        self.model = model
    }

    /**
        Construct a model with configuration

        - parameters:
           - configuration: the desired model configuration

        - throws: an NSError object that describes the problem
    */
    public convenience init(configuration: MLModelConfiguration = MLModelConfiguration()) throws {
        try self.init(contentsOf: type(of:self).urlOfModelInThisBundle, configuration: configuration)
    }

    /**
        Construct _2nd_model_v1 instance with explicit path to mlmodelc file
        - parameters:
           - modelURL: the file url of the model

        - throws: an NSError object that describes the problem
    */
    public convenience init(contentsOf modelURL: URL) throws {
        try self.init(model: MLModel(contentsOf: modelURL))
    }

    /**
        Construct a model with URL of the .mlmodelc directory and configuration

        - parameters:
           - modelURL: the file url of the model
           - configuration: the desired model configuration

        - throws: an NSError object that describes the problem
    */
    public convenience init(contentsOf modelURL: URL, configuration: MLModelConfiguration) throws {
        try self.init(model: MLModel(contentsOf: modelURL, configuration: configuration))
    }

    /**
        Construct _2nd_model_v1 instance asynchronously with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - configuration: the desired model configuration
          - handler: the completion handler to be called when the model loading completes successfully or unsuccessfully
    */
    public class func load(configuration: MLModelConfiguration = MLModelConfiguration(), completionHandler handler: @escaping (Swift.Result<_2nd_model_v1, any Error>) -> Void) {
        load(contentsOf: self.urlOfModelInThisBundle, configuration: configuration, completionHandler: handler)
    }

    /**
        Construct _2nd_model_v1 instance asynchronously with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - configuration: the desired model configuration
    */
    public class func load(configuration: MLModelConfiguration = MLModelConfiguration()) async throws -> _2nd_model_v1 {
        try await load(contentsOf: self.urlOfModelInThisBundle, configuration: configuration)
    }

    /**
        Construct _2nd_model_v1 instance asynchronously with URL of the .mlmodelc directory with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - modelURL: the URL to the model
          - configuration: the desired model configuration
          - handler: the completion handler to be called when the model loading completes successfully or unsuccessfully
    */
    public class func load(contentsOf modelURL: URL, configuration: MLModelConfiguration = MLModelConfiguration(), completionHandler handler: @escaping (Swift.Result<_2nd_model_v1, any Error>) -> Void) {
        MLModel.load(contentsOf: modelURL, configuration: configuration) { result in
            switch result {
            case .failure(let error):
                handler(.failure(error))
            case .success(let model):
                handler(.success(_2nd_model_v1(model: model)))
            }
        }
    }

    /**
        Construct _2nd_model_v1 instance asynchronously with URL of the .mlmodelc directory with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - modelURL: the URL to the model
          - configuration: the desired model configuration
    */
    public class func load(contentsOf modelURL: URL, configuration: MLModelConfiguration = MLModelConfiguration()) async throws -> _2nd_model_v1 {
        let model = try await MLModel.load(contentsOf: modelURL, configuration: configuration)
        return _2nd_model_v1(model: model)
    }

    /**
        Make a prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as _2nd_model_v1Input

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as _2nd_model_v1Output
    */
    public func prediction(input: _2nd_model_v1Input) throws -> _2nd_model_v1Output {
        try prediction(input: input, options: MLPredictionOptions())
    }

    /**
        Make a prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as _2nd_model_v1Input
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as _2nd_model_v1Output
    */
    public func prediction(input: _2nd_model_v1Input, options: MLPredictionOptions) throws -> _2nd_model_v1Output {
        let outFeatures = try model.prediction(from: input, options: options)
        return _2nd_model_v1Output(features: outFeatures)
    }

    /**
        Make an asynchronous prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as _2nd_model_v1Input
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as _2nd_model_v1Output
    */
    @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
    public func prediction(input: _2nd_model_v1Input, options: MLPredictionOptions = MLPredictionOptions()) async throws -> _2nd_model_v1Output {
        let outFeatures = try await model.prediction(from: input, options: options)
        return _2nd_model_v1Output(features: outFeatures)
    }

    /**
        Make a prediction using the convenience interface

        It uses the default function if the model has multiple functions.

        - parameters:
            - class_: double value
            - default_: double value
            - self_: double value
            - Type_: double value
            - _1st: double value
            - a_b: double value
            - inputValue: double value
            - depth: Depth as grayscale (kCVPixelFormatType_OneComponent16Half) image buffer, 16 pixels wide by 8 pixels high
            - four: 1 × 2 × 3 × 4 4-dimensional array of 32-bit integers

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as _2nd_model_v1Output
    */
    public func prediction(class_: Double, default_: Double, self_: Double, Type_: Double, _1st: Double, a_b: Double, inputValue: Double, depth: CVPixelBuffer, four: MLMultiArray) throws -> _2nd_model_v1Output {
        let input_ = _2nd_model_v1Input(class_: class_, default_: default_, self_: self_, Type_: Type_, _1st: _1st, a_b: a_b, inputValue: inputValue, depth: depth, four: four)
        return try prediction(input: input_)
    }

    /**
        Make a prediction using the convenience interface

        It uses the default function if the model has multiple functions.

        - parameters:
            - class_: double value
            - default_: double value
            - self_: double value
            - Type_: double value
            - _1st: double value
            - a_b: double value
            - inputValue: double value
            - depth: Depth as grayscale (kCVPixelFormatType_OneComponent16Half) image buffer, 16 pixels wide by 8 pixels high
            - four: 1 × 2 × 3 × 4 4-dimensional array of 32-bit integers

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as _2nd_model_v1Output
    */

    public func prediction(class_: Double, default_: Double, self_: Double, Type_: Double, _1st: Double, a_b: Double, inputValue: Double, depth: CVPixelBuffer, four: MLShapedArray<Int32>) throws -> _2nd_model_v1Output {
        let input_ = _2nd_model_v1Input(class_: class_, default_: default_, self_: self_, Type_: Type_, _1st: _1st, a_b: a_b, inputValue: inputValue, depth: depth, four: four)
        return try prediction(input: input_)
    }

    /**
        Make a batch prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - inputs: the inputs to the prediction as [_2nd_model_v1Input]
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as [_2nd_model_v1Output]
    */
    public func predictions(inputs: [_2nd_model_v1Input], options: MLPredictionOptions = MLPredictionOptions()) throws -> [_2nd_model_v1Output] {
        let batchIn = MLArrayBatchProvider(array: inputs)
        let batchOut = try model.predictions(from: batchIn, options: options)
        var results : [_2nd_model_v1Output] = []
        results.reserveCapacity(inputs.count)
        for i in 0..<batchOut.count {
            let outProvider = batchOut.features(at: i)
            let result =  _2nd_model_v1Output(features: outProvider)
            results.append(result)
        }
        return results
    }
}
