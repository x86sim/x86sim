//
// Half.swift
//
// This file was automatically generated and should not be edited.
//

@preconcurrency import CoreML


/// Model Prediction Input Type
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *)
public class HalfInput : MLFeatureProvider {

    /// Half input as 2 by 2 matrix of 16-bit floats
    public var h: MLMultiArray

    /// Optional with default as optional 3 element vector of floats
    public var opt: MLMultiArray? = nil

    public var featureNames: Set<String> { ["h", "opt"] }

    public func featureValue(for featureName: String) -> MLFeatureValue? {
        if featureName == "h" {
            return MLFeatureValue(multiArray: h)
        }
        if featureName == "opt" {
            return opt == nil ? nil : MLFeatureValue(multiArray: opt!)
        }
        return nil
    }

    public init(h: MLMultiArray, opt: MLMultiArray? = nil) {
        self.h = h
        self.opt = opt
    }

    #if (os(macOS) || targetEnvironment(macCatalyst)) && arch(x86_64)
    @available(macOS, unavailable)
    @available(macCatalyst, unavailable)
    #else
    @available(macOS 15.0, *)
    #endif
    public convenience init(h: MLShapedArray<Float16>, opt: MLShapedArray<Float>? = nil) {
        self.init(h: MLMultiArray(h), opt: opt != nil ? MLMultiArray(opt!) : nil)
    }

}


/// Model Prediction Output Type
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *)
public class HalfOutput : MLFeatureProvider {

    /// Source provided by CoreML
    private let provider : any MLFeatureProvider

    /// Half output as 2 by 2 matrix of 16-bit floats
    public var h_out: MLMultiArray {
        provider.featureValue(for: "h_out")!.multiArrayValue!
    }

    /// Half output as 2 by 2 matrix of 16-bit floats
    #if (os(macOS) || targetEnvironment(macCatalyst)) && arch(x86_64)
    @available(macOS, unavailable)
    @available(macCatalyst, unavailable)
    #else
    @available(macOS 15.0, *)
    #endif
    public var h_outShapedArray: MLShapedArray<Float16> {
        MLShapedArray<Float16>(h_out)
    }

    /// opt_out as 3 element vector of floats
    public var opt_out: MLMultiArray {
        provider.featureValue(for: "opt_out")!.multiArrayValue!
    }

    /// opt_out as 3 element vector of floats
    public var opt_outShapedArray: MLShapedArray<Float> {
        MLShapedArray<Float>(opt_out)
    }

    public var featureNames: Set<String> {
        provider.featureNames
    }

    public func featureValue(for featureName: String) -> MLFeatureValue? {
        provider.featureValue(for: featureName)
    }

    public init(h_out: MLMultiArray, opt_out: MLMultiArray) {
        self.provider = try! MLDictionaryFeatureProvider(dictionary: ["h_out" : MLFeatureValue(multiArray: h_out), "opt_out" : MLFeatureValue(multiArray: opt_out)])
    }

    public init(features: any MLFeatureProvider) {
        self.provider = features
    }
}


/// Class for model loading and prediction
@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *)
@objc public class Half:NSObject {
    public let model: MLModel

    /// URL of model assuming it was installed in the same bundle as this class
    class var urlOfModelInThisBundle : URL {
        let bundle = Bundle(for: self)
        return bundle.url(forResource: "Half", withExtension:"mlmodelc")!
    }

    /**
        Construct Half instance with an existing MLModel object.

        Usually the application does not use this initializer unless it makes a subclass of Half.
        Such application may want to use `MLModel(contentsOfURL:configuration:)` and `Half.urlOfModelInThisBundle` to create a MLModel object to pass-in.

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
        Construct Half instance with explicit path to mlmodelc file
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
        Construct Half instance asynchronously with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - configuration: the desired model configuration
          - handler: the completion handler to be called when the model loading completes successfully or unsuccessfully
    */
    public class func load(configuration: MLModelConfiguration = MLModelConfiguration(), completionHandler handler: @escaping (Swift.Result<Half, any Error>) -> Void) {
        load(contentsOf: self.urlOfModelInThisBundle, configuration: configuration, completionHandler: handler)
    }

    /**
        Construct Half instance asynchronously with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - configuration: the desired model configuration
    */
    public class func load(configuration: MLModelConfiguration = MLModelConfiguration()) async throws -> Half {
        try await load(contentsOf: self.urlOfModelInThisBundle, configuration: configuration)
    }

    /**
        Construct Half instance asynchronously with URL of the .mlmodelc directory with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - modelURL: the URL to the model
          - configuration: the desired model configuration
          - handler: the completion handler to be called when the model loading completes successfully or unsuccessfully
    */
    public class func load(contentsOf modelURL: URL, configuration: MLModelConfiguration = MLModelConfiguration(), completionHandler handler: @escaping (Swift.Result<Half, any Error>) -> Void) {
        MLModel.load(contentsOf: modelURL, configuration: configuration) { result in
            switch result {
            case .failure(let error):
                handler(.failure(error))
            case .success(let model):
                handler(.success(Half(model: model)))
            }
        }
    }

    /**
        Construct Half instance asynchronously with URL of the .mlmodelc directory with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - modelURL: the URL to the model
          - configuration: the desired model configuration
    */
    public class func load(contentsOf modelURL: URL, configuration: MLModelConfiguration = MLModelConfiguration()) async throws -> Half {
        let model = try await MLModel.load(contentsOf: modelURL, configuration: configuration)
        return Half(model: model)
    }

    /**
        Make a prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as HalfInput

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as HalfOutput
    */
    public func prediction(input: HalfInput) throws -> HalfOutput {
        try prediction(input: input, options: MLPredictionOptions())
    }

    /**
        Make a prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as HalfInput
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as HalfOutput
    */
    public func prediction(input: HalfInput, options: MLPredictionOptions) throws -> HalfOutput {
        let outFeatures = try model.prediction(from: input, options: options)
        return HalfOutput(features: outFeatures)
    }

    /**
        Make an asynchronous prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as HalfInput
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as HalfOutput
    */
    @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
    public func prediction(input: HalfInput, options: MLPredictionOptions = MLPredictionOptions()) async throws -> HalfOutput {
        let outFeatures = try await model.prediction(from: input, options: options)
        return HalfOutput(features: outFeatures)
    }

    /**
        Make a prediction using the convenience interface

        It uses the default function if the model has multiple functions.

        - parameters:
            - h: Half input as 2 by 2 matrix of 16-bit floats
            - opt: Optional with default as optional 3 element vector of floats

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as HalfOutput
    */
    public func prediction(h: MLMultiArray, opt: MLMultiArray?) throws -> HalfOutput {
        let input_ = HalfInput(h: h, opt: opt)
        return try prediction(input: input_)
    }

    /**
        Make a prediction using the convenience interface

        It uses the default function if the model has multiple functions.

        - parameters:
            - h: Half input as 2 by 2 matrix of 16-bit floats
            - opt: Optional with default as optional 3 element vector of floats

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as HalfOutput
    */

    #if (os(macOS) || targetEnvironment(macCatalyst)) && arch(x86_64)
    @available(macOS, unavailable)
    @available(macCatalyst, unavailable)
    #else
    @available(macOS 15.0, *)
    #endif
    public func prediction(h: MLShapedArray<Float16>, opt: MLShapedArray<Float>?) throws -> HalfOutput {
        let input_ = HalfInput(h: h, opt: opt)
        return try prediction(input: input_)
    }

    /**
        Make a batch prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - inputs: the inputs to the prediction as [HalfInput]
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as [HalfOutput]
    */
    public func predictions(inputs: [HalfInput], options: MLPredictionOptions = MLPredictionOptions()) throws -> [HalfOutput] {
        let batchIn = MLArrayBatchProvider(array: inputs)
        let batchOut = try model.predictions(from: batchIn, options: options)
        var results : [HalfOutput] = []
        results.reserveCapacity(inputs.count)
        for i in 0..<batchOut.count {
            let outProvider = batchOut.features(at: i)
            let result =  HalfOutput(features: outProvider)
            results.append(result)
        }
        return results
    }
}
