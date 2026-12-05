//
// Features.swift
//
// This file was automatically generated and should not be edited.
//

@preconcurrency import CoreML


/// Model Prediction Input Type
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public class FeaturesInput : MLFeatureProvider {

    /// A count as integer value
    public var count: Int64

    /// A scale as double value
    public var scale: Double

    /// text as string value
    public var text: String

    /// A gray image as grayscale (kCVPixelFormatType_OneComponent8) image buffer, 64 pixels wide by 32 pixels high
    public var gray: CVPixelBuffer

    /// A photo as color (kCVPixelFormatType_32BGRA) image buffer, 100 pixels wide by 100 pixels high
    public var photo: CVPixelBuffer

    /// A tensor as 1 × 3 × 8 3-dimensional array of floats
    public var tensor: MLMultiArray

    /// flex as 2 by 4 matrix of doubles
    public var flex: MLMultiArray

    /// Integers as 5 element vector of 32-bit integers
    public var ints: MLMultiArray

    /// A map as dictionary of 64-bit integers to doubles
    public var map: [Int64 : Double]

    /// Words as sequence of strings
    public var words: [String]

    /// Odd name as double value
    public var my_input_2: Double

    public var featureNames: Set<String> { ["count", "scale", "text", "gray", "photo", "tensor", "flex", "ints", "map", "words", "my-input 2"] }

    public func featureValue(for featureName: String) -> MLFeatureValue? {
        if featureName == "count" {
            return MLFeatureValue(int64: count)
        }
        if featureName == "scale" {
            return MLFeatureValue(double: scale)
        }
        if featureName == "text" {
            return MLFeatureValue(string: text)
        }
        if featureName == "gray" {
            return MLFeatureValue(pixelBuffer: gray)
        }
        if featureName == "photo" {
            return MLFeatureValue(pixelBuffer: photo)
        }
        if featureName == "tensor" {
            return MLFeatureValue(multiArray: tensor)
        }
        if featureName == "flex" {
            return MLFeatureValue(multiArray: flex)
        }
        if featureName == "ints" {
            return MLFeatureValue(multiArray: ints)
        }
        if featureName == "map" {
            return try! MLFeatureValue(dictionary: map as [NSObject : NSNumber])
        }
        if featureName == "words" {
            return MLFeatureValue(sequence: MLSequence(strings: words))
        }
        if featureName == "my-input 2" {
            return MLFeatureValue(double: my_input_2)
        }
        return nil
    }

    public init(count: Int64, scale: Double, text: String, gray: CVPixelBuffer, photo: CVPixelBuffer, tensor: MLMultiArray, flex: MLMultiArray, ints: MLMultiArray, map: [Int64 : Double], words: [String], my_input_2: Double) {
        self.count = count
        self.scale = scale
        self.text = text
        self.gray = gray
        self.photo = photo
        self.tensor = tensor
        self.flex = flex
        self.ints = ints
        self.map = map
        self.words = words
        self.my_input_2 = my_input_2
    }

    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
    public convenience init(count: Int64, scale: Double, text: String, gray: CVPixelBuffer, photo: CVPixelBuffer, tensor: MLShapedArray<Float>, flex: MLShapedArray<Double>, ints: MLShapedArray<Int32>, map: [Int64 : Double], words: [String], my_input_2: Double) {
        self.init(count: count, scale: scale, text: text, gray: gray, photo: photo, tensor: MLMultiArray(tensor), flex: MLMultiArray(flex), ints: MLMultiArray(ints), map: map, words: words, my_input_2: my_input_2)
    }

    public convenience init(count: Int64, scale: Double, text: String, grayWith gray: CGImage, photoWith photo: CGImage, tensor: MLMultiArray, flex: MLMultiArray, ints: MLMultiArray, map: [Int64 : Double], words: [String], my_input_2: Double) throws {
        self.init(count: count, scale: scale, text: text, gray: try MLFeatureValue(cgImage: gray, pixelsWide: 64, pixelsHigh: 32, pixelFormatType: kCVPixelFormatType_OneComponent8, options: nil).imageBufferValue!, photo: try MLFeatureValue(cgImage: photo, pixelsWide: 100, pixelsHigh: 100, pixelFormatType: kCVPixelFormatType_32BGRA, options: nil).imageBufferValue!, tensor: tensor, flex: flex, ints: ints, map: map, words: words, my_input_2: my_input_2)
    }

    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
    public convenience init(count: Int64, scale: Double, text: String, grayWith gray: CGImage, photoWith photo: CGImage, tensor: MLShapedArray<Float>, flex: MLShapedArray<Double>, ints: MLShapedArray<Int32>, map: [Int64 : Double], words: [String], my_input_2: Double) throws {
        self.init(count: count, scale: scale, text: text, gray: try MLFeatureValue(cgImage: gray, pixelsWide: 64, pixelsHigh: 32, pixelFormatType: kCVPixelFormatType_OneComponent8, options: nil).imageBufferValue!, photo: try MLFeatureValue(cgImage: photo, pixelsWide: 100, pixelsHigh: 100, pixelFormatType: kCVPixelFormatType_32BGRA, options: nil).imageBufferValue!, tensor: MLMultiArray(tensor), flex: MLMultiArray(flex), ints: MLMultiArray(ints), map: map, words: words, my_input_2: my_input_2)
    }

    public convenience init(count: Int64, scale: Double, text: String, grayAt gray: URL, photoAt photo: URL, tensor: MLMultiArray, flex: MLMultiArray, ints: MLMultiArray, map: [Int64 : Double], words: [String], my_input_2: Double) throws {
        self.init(count: count, scale: scale, text: text, gray: try MLFeatureValue(imageAt: gray, pixelsWide: 64, pixelsHigh: 32, pixelFormatType: kCVPixelFormatType_OneComponent8, options: nil).imageBufferValue!, photo: try MLFeatureValue(imageAt: photo, pixelsWide: 100, pixelsHigh: 100, pixelFormatType: kCVPixelFormatType_32BGRA, options: nil).imageBufferValue!, tensor: tensor, flex: flex, ints: ints, map: map, words: words, my_input_2: my_input_2)
    }

    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
    public convenience init(count: Int64, scale: Double, text: String, grayAt gray: URL, photoAt photo: URL, tensor: MLShapedArray<Float>, flex: MLShapedArray<Double>, ints: MLShapedArray<Int32>, map: [Int64 : Double], words: [String], my_input_2: Double) throws {
        self.init(count: count, scale: scale, text: text, gray: try MLFeatureValue(imageAt: gray, pixelsWide: 64, pixelsHigh: 32, pixelFormatType: kCVPixelFormatType_OneComponent8, options: nil).imageBufferValue!, photo: try MLFeatureValue(imageAt: photo, pixelsWide: 100, pixelsHigh: 100, pixelFormatType: kCVPixelFormatType_32BGRA, options: nil).imageBufferValue!, tensor: MLMultiArray(tensor), flex: MLMultiArray(flex), ints: MLMultiArray(ints), map: map, words: words, my_input_2: my_input_2)
    }

    public func setGray(with gray: CGImage) throws  {
        self.gray = try MLFeatureValue(cgImage: gray, pixelsWide: 64, pixelsHigh: 32, pixelFormatType: kCVPixelFormatType_OneComponent8, options: nil).imageBufferValue!
    }

    public func setPhoto(with photo: CGImage) throws  {
        self.photo = try MLFeatureValue(cgImage: photo, pixelsWide: 100, pixelsHigh: 100, pixelFormatType: kCVPixelFormatType_32BGRA, options: nil).imageBufferValue!
    }

    public func setGray(with gray: URL) throws  {
        self.gray = try MLFeatureValue(imageAt: gray, pixelsWide: 64, pixelsHigh: 32, pixelFormatType: kCVPixelFormatType_OneComponent8, options: nil).imageBufferValue!
    }

    public func setPhoto(with photo: URL) throws  {
        self.photo = try MLFeatureValue(imageAt: photo, pixelsWide: 100, pixelsHigh: 100, pixelFormatType: kCVPixelFormatType_32BGRA, options: nil).imageBufferValue!
    }

}


/// Model Prediction Output Type
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
public class FeaturesOutput : MLFeatureProvider {

    /// Source provided by CoreML
    private let provider : any MLFeatureProvider

    /// An array as 10 element vector of doubles
    public var out_array: MLMultiArray {
        provider.featureValue(for: "out_array")!.multiArrayValue!
    }

    /// An array as 10 element vector of doubles
    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
    public var out_arrayShapedArray: MLShapedArray<Double> {
        MLShapedArray<Double>(out_array)
    }

    /// An image as color (kCVPixelFormatType_32BGRA) image buffer, 32 pixels wide by 32 pixels high
    public var out_image: CVPixelBuffer {
        provider.featureValue(for: "out_image")!.imageBufferValue!
    }

    /// A dictionary as dictionary of strings to doubles
    public var out_dict: [String : Double] {
        provider.featureValue(for: "out_dict")!.dictionaryValue as! [String : Double]
    }

    /// out_int as integer value
    public var out_int: Int64 {
        provider.featureValue(for: "out_int")!.int64Value
    }

    /// A double as double value
    public var out_double: Double {
        provider.featureValue(for: "out_double")!.doubleValue
    }

    /// A string as string value
    public var out_string: String {
        provider.featureValue(for: "out_string")!.stringValue
    }

    /// A sequence as sequence of 64-bit integers
    public var out_seq: [Int64] {
        provider.featureValue(for: "out_seq")!.sequenceValue!.int64Values as! [Int64]
    }

    public var featureNames: Set<String> {
        provider.featureNames
    }

    public func featureValue(for featureName: String) -> MLFeatureValue? {
        provider.featureValue(for: featureName)
    }

    public init(out_array: MLMultiArray, out_image: CVPixelBuffer, out_dict: [String : Double], out_int: Int64, out_double: Double, out_string: String, out_seq: [Int64]) {
        self.provider = try! MLDictionaryFeatureProvider(dictionary: ["out_array" : MLFeatureValue(multiArray: out_array), "out_image" : MLFeatureValue(pixelBuffer: out_image), "out_dict" : MLFeatureValue(dictionary: out_dict as [AnyHashable : NSNumber]), "out_int" : MLFeatureValue(int64: out_int), "out_double" : MLFeatureValue(double: out_double), "out_string" : MLFeatureValue(string: out_string), "out_seq" : MLFeatureValue(sequence: MLSequence(int64s: out_seq as [NSNumber]))])
    }

    public init(features: any MLFeatureProvider) {
        self.provider = features
    }
}


/// Class for model loading and prediction
@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, visionOS 1.0, *)
@objc public class Features:NSObject {
    public let model: MLModel

    /// URL of model assuming it was installed in the same bundle as this class
    class var urlOfModelInThisBundle : URL {
        let bundle = Bundle(for: self)
        return bundle.url(forResource: "Features", withExtension:"mlmodelc")!
    }

    /**
        Construct Features instance with an existing MLModel object.

        Usually the application does not use this initializer unless it makes a subclass of Features.
        Such application may want to use `MLModel(contentsOfURL:configuration:)` and `Features.urlOfModelInThisBundle` to create a MLModel object to pass-in.

        - parameters:
          - model: MLModel object
    */
    init(model: MLModel) {
        self.model = model
    }

    /**
        Construct Features instance by automatically loading the model from the app's bundle.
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
        Construct Features instance with explicit path to mlmodelc file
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
        Construct Features instance asynchronously with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - configuration: the desired model configuration
          - handler: the completion handler to be called when the model loading completes successfully or unsuccessfully
    */
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, visionOS 1.0, *)
    public class func load(configuration: MLModelConfiguration = MLModelConfiguration(), completionHandler handler: @escaping (Swift.Result<Features, any Error>) -> Void) {
        load(contentsOf: self.urlOfModelInThisBundle, configuration: configuration, completionHandler: handler)
    }

    /**
        Construct Features instance asynchronously with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - configuration: the desired model configuration
    */
    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
    public class func load(configuration: MLModelConfiguration = MLModelConfiguration()) async throws -> Features {
        try await load(contentsOf: self.urlOfModelInThisBundle, configuration: configuration)
    }

    /**
        Construct Features instance asynchronously with URL of the .mlmodelc directory with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - modelURL: the URL to the model
          - configuration: the desired model configuration
          - handler: the completion handler to be called when the model loading completes successfully or unsuccessfully
    */
    @available(macOS 11.0, iOS 14.0, tvOS 14.0, watchOS 7.0, visionOS 1.0, *)
    public class func load(contentsOf modelURL: URL, configuration: MLModelConfiguration = MLModelConfiguration(), completionHandler handler: @escaping (Swift.Result<Features, any Error>) -> Void) {
        MLModel.load(contentsOf: modelURL, configuration: configuration) { result in
            switch result {
            case .failure(let error):
                handler(.failure(error))
            case .success(let model):
                handler(.success(Features(model: model)))
            }
        }
    }

    /**
        Construct Features instance asynchronously with URL of the .mlmodelc directory with optional configuration.

        Model loading may take time when the model content is not immediately available (e.g. encrypted model). Use this factory method especially when the caller is on the main thread.

        - parameters:
          - modelURL: the URL to the model
          - configuration: the desired model configuration
    */
    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
    public class func load(contentsOf modelURL: URL, configuration: MLModelConfiguration = MLModelConfiguration()) async throws -> Features {
        let model = try await MLModel.load(contentsOf: modelURL, configuration: configuration)
        return Features(model: model)
    }

    /**
        Make a prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as FeaturesInput

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as FeaturesOutput
    */
    public func prediction(input: FeaturesInput) throws -> FeaturesOutput {
        try prediction(input: input, options: MLPredictionOptions())
    }

    /**
        Make a prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as FeaturesInput
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as FeaturesOutput
    */
    public func prediction(input: FeaturesInput, options: MLPredictionOptions) throws -> FeaturesOutput {
        let outFeatures = try model.prediction(from: input, options: options)
        return FeaturesOutput(features: outFeatures)
    }

    /**
        Make an asynchronous prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - input: the input to the prediction as FeaturesInput
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as FeaturesOutput
    */
    @available(macOS 14.0, iOS 17.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *)
    public func prediction(input: FeaturesInput, options: MLPredictionOptions = MLPredictionOptions()) async throws -> FeaturesOutput {
        let outFeatures = try await model.prediction(from: input, options: options)
        return FeaturesOutput(features: outFeatures)
    }

    /**
        Make a prediction using the convenience interface

        It uses the default function if the model has multiple functions.

        - parameters:
            - count: A count as integer value
            - scale: A scale as double value
            - text: string value
            - gray: A gray image as grayscale (kCVPixelFormatType_OneComponent8) image buffer, 64 pixels wide by 32 pixels high
            - photo: A photo as color (kCVPixelFormatType_32BGRA) image buffer, 100 pixels wide by 100 pixels high
            - tensor: A tensor as 1 × 3 × 8 3-dimensional array of floats
            - flex: 2 by 4 matrix of doubles
            - ints: Integers as 5 element vector of 32-bit integers
            - map: A map as dictionary of 64-bit integers to doubles
            - words: Words as sequence of strings
            - my_input_2: Odd name as double value

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as FeaturesOutput
    */
    public func prediction(count: Int64, scale: Double, text: String, gray: CVPixelBuffer, photo: CVPixelBuffer, tensor: MLMultiArray, flex: MLMultiArray, ints: MLMultiArray, map: [Int64 : Double], words: [String], my_input_2: Double) throws -> FeaturesOutput {
        let input_ = FeaturesInput(count: count, scale: scale, text: text, gray: gray, photo: photo, tensor: tensor, flex: flex, ints: ints, map: map, words: words, my_input_2: my_input_2)
        return try prediction(input: input_)
    }

    /**
        Make a prediction using the convenience interface

        It uses the default function if the model has multiple functions.

        - parameters:
            - count: A count as integer value
            - scale: A scale as double value
            - text: string value
            - gray: A gray image as grayscale (kCVPixelFormatType_OneComponent8) image buffer, 64 pixels wide by 32 pixels high
            - photo: A photo as color (kCVPixelFormatType_32BGRA) image buffer, 100 pixels wide by 100 pixels high
            - tensor: A tensor as 1 × 3 × 8 3-dimensional array of floats
            - flex: 2 by 4 matrix of doubles
            - ints: Integers as 5 element vector of 32-bit integers
            - map: A map as dictionary of 64-bit integers to doubles
            - words: Words as sequence of strings
            - my_input_2: Odd name as double value

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as FeaturesOutput
    */

    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
    public func prediction(count: Int64, scale: Double, text: String, gray: CVPixelBuffer, photo: CVPixelBuffer, tensor: MLShapedArray<Float>, flex: MLShapedArray<Double>, ints: MLShapedArray<Int32>, map: [Int64 : Double], words: [String], my_input_2: Double) throws -> FeaturesOutput {
        let input_ = FeaturesInput(count: count, scale: scale, text: text, gray: gray, photo: photo, tensor: tensor, flex: flex, ints: ints, map: map, words: words, my_input_2: my_input_2)
        return try prediction(input: input_)
    }

    /**
        Make a batch prediction using the structured interface

        It uses the default function if the model has multiple functions.

        - parameters:
           - inputs: the inputs to the prediction as [FeaturesInput]
           - options: prediction options

        - throws: an NSError object that describes the problem

        - returns: the result of the prediction as [FeaturesOutput]
    */
    public func predictions(inputs: [FeaturesInput], options: MLPredictionOptions = MLPredictionOptions()) throws -> [FeaturesOutput] {
        let batchIn = MLArrayBatchProvider(array: inputs)
        let batchOut = try model.predictions(from: batchIn, options: options)
        var results : [FeaturesOutput] = []
        results.reserveCapacity(inputs.count)
        for i in 0..<batchOut.count {
            let outProvider = batchOut.features(at: i)
            let result =  FeaturesOutput(features: outProvider)
            results.append(result)
        }
        return results
    }
}
