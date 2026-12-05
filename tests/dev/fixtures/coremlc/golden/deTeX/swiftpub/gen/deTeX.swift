//
// deTeX.swift
//
// This file was automatically generated and should not be edited.
//

@preconcurrency import CoreML


/// Model Prediction Input Type
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public class deTeXInput : MLFeatureProvider {

    /// Input drawing to be classified as color (kCVPixelFormatType_32BGRA) image buffer, 300 pixels wide by 200 pixels high
    public var drawing: CVPixelBuffer

    public var featureNames: Set<String> { ["drawing"] }

    public func featureValue(for featureName: String) -> MLFeatureValue? {
        if featureName == "drawing" {
            return MLFeatureValue(pixelBuffer: drawing)
        }
        return nil
    }

    public init(drawing: CVPixelBuffer) {
        self.drawing = drawing
    }

    public convenience init(drawingWith drawing: CGImage) throws {
        self.init(drawing: try MLFeatureValue(cgImage: drawing, pixelsWide: 300, pixelsHigh: 200, pixelFormatType: kCVPixelFormatType_32ARGB, options: nil).imageBufferValue!)
    }

    public convenience init(drawingAt drawing: URL) throws {
        self.init(drawing: try MLFeatureValue(imageAt: drawing, pixelsWide: 300, pixelsHigh: 200, pixelFormatType: kCVPixelFormatType_32ARGB, options: nil).imageBufferValue!)
    }

    public func setDrawing(with drawing: CGImage) throws  {
        self.drawing = try MLFeatureValue(cgImage: drawing, pixelsWide: 300, pixelsHigh: 200, pixelFormatType: kCVPixelFormatType_32ARGB, options: nil).imageBufferValue!
    }

    public func setDrawing(with drawing: URL) throws  {
        self.drawing = try MLFeatureValue(imageAt: drawing, pixelsWide: 300, pixelsHigh: 200, pixelFormatType: kCVPixelFormatType_32ARGB, options: nil).imageBufferValue!
    }

}


/// Model Prediction Output Type
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public class deTeXOutput : MLFeatureProvider {

    /// Source provided by CoreML
    private let provider : any MLFeatureProvider

    /// Probability scores for each symbol as dictionary of strings to doubles
    public var classLabelProbs: [String : Double] {
        provider.featureValue(for: "classLabelProbs")!.dictionaryValue as! [String : Double]
    }

    /// Most likely symbol as string value
    public var classLabel: String {
        provider.featureValue(for: "classLabel")!.stringValue
    }

    public var featureNames: Set<String> {
        provider.featureNames
    }

    public func featureValue(for featureName: String) -> MLFeatureValue? {
        provider.featureValue(for: featureName)
    }

    public init(classLabelProbs: [String : Double], classLabel: String) {
        self.provider = try! MLDictionaryFeatureProvider(dictionary: ["classLabelProbs" : MLFeatureValue(dictionary: classLabelProbs as [AnyHashable : NSNumber]), "classLabel" : MLFeatureValue(string: classLabel)])
    }

    public init(features: any MLFeatureProvider) {
        self.provider = features
    }
}


/// Class for model loading and prediction
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
@objc public class deTeX:NSObject {
    public let model: MLModel

    /// URL of model assuming it was installed in the same bundle as this class
    class var urlOfModelInThisBundle : URL {
        let bundle = Bundle(for: self)
        return bundle.url(forResource: "deTeX", withExtension:"mlmodelc")!
    }

    /**
        Construct deTeX instance with an existing MLModel object.

        Usually the application does not use this initializer unless it makes a subclass of deTeX.
        Such application may want to use `MLModel(contentsOfURL:configuration:)` and `deTeX.urlOfModelInThisBundle` to create a MLModel object to pass-in.

        - parameters:
          - model: MLModel object
    */
    init(model: MLModel) {
        self.model = model
    }

    /**
        Construct deTeX instance by automatically loading the model from the app's bundle.
    */
    @available(*, deprecated, message: "Use init(configuration:) instead and handle errors appropriately.")
    public convenience override init() {
        try! self.init(contentsOf: type(of:self).urlOfModelInThisBundle)
    }

    /**
        Construct a model with configuration

        - parameters:
           - configuration: the desired model configuration

        - throws: an NSError object that describes the problem
    */
    public convenience init(configuration: MLModelConfiguration) throws {
        try self.init(contentsOf: type(of:self).urlOfModelInThisBundle, configuration: configuration)
    }

    /**
        Construct deTeX instance with explicit path to mlmodelc file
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
        Construct deTeX instance asynchronously with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - configuration: the desired model configuration
          - handler: the completion handler to be called when the model loading completes successfully or unsuccessfully
    */
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, visionOS 1.0, *)
    public class func load(configuration: MLModelConfiguration = MLModelConfiguration(), completionHandler handler: @escaping (Swift.Result<deTeX, any Error>) -> Void) {
        load(contentsOf: self.urlOfModelInThisBundle, configuration: configuration, completionHandler: handler)
    }

    /**
        Construct deTeX instance asynchronously with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - configuration: the desired model configuration
    */
    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
    public class func load(configuration: MLModelConfiguration = MLModelConfiguration()) async throws -> deTeX {
        try await load(contentsOf: self.urlOfModelInThisBundle, configuration: configuration)
    }

    /**
        Construct deTeX instance asynchronously with URL of the .mlmodelc directory with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - modelURL: the URL to the model
          - configuration: the desired model configuration
          - handler: the completion handler to be called when the model loading completes successfully or unsuccessfully
    */
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, visionOS 1.0, *)
    public class func load(contentsOf modelURL: URL, configuration: MLModelConfiguration = MLModelConfiguration(), completionHandler handler: @escaping (Swift.Result<deTeX, any Error>) -> Void) {
        MLModel.load(contentsOf: modelURL, configuration: configuration) { result in
            switch result {
            case .failure(let error):
                handler(.failure(error))
            case .success(let model):
                handler(.success(deTeX(model: model)))
            }
        }
    }

    /**
        Construct deTeX instance asynchronously with URL of the .mlmodelc directory with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - modelURL: the URL to the model
          - configuration: the desired model configuration
    */
    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
    public class func load(contentsOf modelURL: URL, configuration: MLModelConfiguration = MLModelConfiguration()) async throws -> deTeX {
        let model = try await MLModel.load(contentsOf: modelURL, configuration: configuration)
        return deTeX(model: model)
    }

    /**
        Make a prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as deTeXInput

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as deTeXOutput
    */
    public func prediction(input: deTeXInput) throws -> deTeXOutput {
        try prediction(input: input, options: MLPredictionOptions())
    }

    /**
        Make a prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as deTeXInput
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as deTeXOutput
    */
    public func prediction(input: deTeXInput, options: MLPredictionOptions) throws -> deTeXOutput {
        let outFeatures = try model.prediction(from: input, options: options)
        return deTeXOutput(features: outFeatures)
    }

    /**
        Make an asynchronous prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as deTeXInput
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as deTeXOutput
    */
    @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
    public func prediction(input: deTeXInput, options: MLPredictionOptions = MLPredictionOptions()) async throws -> deTeXOutput {
        let outFeatures = try await model.prediction(from: input, options: options)
        return deTeXOutput(features: outFeatures)
    }

    /**
        Make a prediction using the convenience interface

        It uses the default function if the model has multiple functions.

        - parameters:
            - drawing: Input drawing to be classified as color (kCVPixelFormatType_32BGRA) image buffer, 300 pixels wide by 200 pixels high

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as deTeXOutput
    */
    public func prediction(drawing: CVPixelBuffer) throws -> deTeXOutput {
        let input_ = deTeXInput(drawing: drawing)
        return try prediction(input: input_)
    }

    /**
        Make a batch prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - inputs: the inputs to the prediction as [deTeXInput]
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as [deTeXOutput]
    */
    public func predictions(inputs: [deTeXInput], options: MLPredictionOptions = MLPredictionOptions()) throws -> [deTeXOutput] {
        let batchIn = MLArrayBatchProvider(array: inputs)
        let batchOut = try model.predictions(from: batchIn, options: options)
        var results : [deTeXOutput] = []
        results.reserveCapacity(inputs.count)
        for i in 0..<batchOut.count {
            let outProvider = batchOut.features(at: i)
            let result =  deTeXOutput(features: outProvider)
            results.append(result)
        }
        return results
    }
}
