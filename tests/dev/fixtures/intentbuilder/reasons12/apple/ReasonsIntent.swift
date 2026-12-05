//
// ReasonsIntent.swift
//
// This file was automatically generated and should not be edited.
//

#if canImport(Intents)

import Intents

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(ReasonsIntent)
public class ReasonsIntent: INIntent {

    @NSManaged public var s: String?
    @NSManaged public var sm: [String]?
    @NSManaged public var i: NSNumber?
    @NSManaged public var i2: NSNumber?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var b: NSNumber?
    @NSManaged public var o: Thing?
    @NSManaged public var e: Mode
    @NSManaged public var d: Date?
    @NSManaged public var dist: Measurement<UnitLength>?
    @NSManaged public var nores: String?

}

/*!
 @abstract Protocol to declare support for handling a ReasonsIntent. By implementing this protocol, a class can provide logic for resolving, confirming and handling the intent.
 @discussion The minimum requirement for an implementing class is that it should be able to handle the intent. The confirmation method is optional. The handling method is always called last, after confirming the intent.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(ReasonsIntentHandling)
public protocol ReasonsIntentHandling: NSObjectProtocol {

    @available(*, renamed: "handle(intent:)")
    @objc(handleReasons:completion:)
    func handle(intent: ReasonsIntent, completion: @escaping (ReasonsIntentResponse) -> Swift.Void)
    
    /*!
     @abstract Handling method - Execute the task represented by the ReasonsIntent that's passed in
     @discussion Called to actually execute the intent. The app must return a response for this intent.

     @param  intent The input intent
     @param  completion The response handling block takes a ReasonsIntentResponse containing the details of the result of having executed the intent

     @see  ReasonsIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(handleReasons:completion:)
    func handle(intent: ReasonsIntent) async -> ReasonsIntentResponse

    /*!
     @abstract Resolution methods - Determine if this intent is ready for the next step (confirmation)
     @discussion Called to make sure the app extension is capable of handling this intent in its current form. This method is for validating if the intent needs any further fleshing out.

     @param  intent The input intent
     @param  completion The response block contains an INIntentResolutionResult for the parameter being resolved

     @see INIntentResolutionResult
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolveS(for:)")
    @objc(resolveSForReasons:withCompletion:)
    func resolveS(for intent: ReasonsIntent, with completion: @escaping (ReasonsSResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolveSForReasons:withCompletion:)
    func resolveS(for intent: ReasonsIntent) async -> ReasonsSResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolveSm(for:)")
    @objc(resolveSmForReasons:withCompletion:)
    func resolveSm(for intent: ReasonsIntent, with completion: @escaping ([ReasonsSmResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolveSmForReasons:withCompletion:)
    func resolveSm(for intent: ReasonsIntent) async -> [ReasonsSmResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolveI(for:)")
    @objc(resolveIForReasons:withCompletion:)
    func resolveI(for intent: ReasonsIntent, with completion: @escaping (ReasonsIResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolveIForReasons:withCompletion:)
    func resolveI(for intent: ReasonsIntent) async -> ReasonsIResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolveI2(for:)")
    @objc(resolveI2ForReasons:withCompletion:)
    func resolveI2(for intent: ReasonsIntent, with completion: @escaping (ReasonsI2ResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolveI2ForReasons:withCompletion:)
    func resolveI2(for intent: ReasonsIntent) async -> ReasonsI2ResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolveB(for:)")
    @objc(resolveBForReasons:withCompletion:)
    func resolveB(for intent: ReasonsIntent, with completion: @escaping (ReasonsBResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolveBForReasons:withCompletion:)
    func resolveB(for intent: ReasonsIntent) async -> ReasonsBResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolveO(for:)")
    @objc(resolveOForReasons:withCompletion:)
    func resolveO(for intent: ReasonsIntent, with completion: @escaping (ReasonsOResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolveOForReasons:withCompletion:)
    func resolveO(for intent: ReasonsIntent) async -> ReasonsOResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolveE(for:)")
    @objc(resolveEForReasons:withCompletion:)
    func resolveE(for intent: ReasonsIntent, with completion: @escaping (ReasonsEResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolveEForReasons:withCompletion:)
    func resolveE(for intent: ReasonsIntent) async -> ReasonsEResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolveD(for:)")
    @objc(resolveDForReasons:withCompletion:)
    func resolveD(for intent: ReasonsIntent, with completion: @escaping (ReasonsDResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolveDForReasons:withCompletion:)
    func resolveD(for intent: ReasonsIntent) async -> ReasonsDResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolveDist(for:)")
    @objc(resolveDistForReasons:withCompletion:)
    func resolveDist(for intent: ReasonsIntent, with completion: @escaping (ReasonsDistResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolveDistForReasons:withCompletion:)
    func resolveDist(for intent: ReasonsIntent) async -> ReasonsDistResolutionResult

    @available(*, renamed: "confirm(intent:)")
    @objc(confirmReasons:completion:)
    optional func confirm(intent: ReasonsIntent, completion: @escaping (ReasonsIntentResponse) -> Swift.Void)

    /*!
     @abstract Confirmation method - Validate that this intent is ready for the next step (i.e. handling)
     @discussion Called prior to asking the app to handle the intent. The app should return a response object that contains additional information about the intent, which may be relevant for the system to show the user prior to handling. If unimplemented, the system will assume the intent is valid, and will assume there is no additional information relevant to this intent.

     @param  intent The input intent
     @param  completion The response block contains a ReasonsIntentResponse containing additional details about the intent that may be relevant for the system to show the user prior to handling.

     @see ReasonsIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(confirmReasons:completion:)
    optional func confirm(intent: ReasonsIntent) async -> ReasonsIntentResponse

}

/*!
 @abstract Constants indicating the state of the response.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc public enum ReasonsIntentResponseCode: Int {
    case unspecified = 0
    case ready
    case continueInApp
    case inProgress
    case success
    case failure
    case failureRequiringAppLaunch
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(ReasonsIntentResponse)
public class ReasonsIntentResponse: INIntentResponse {

    /*!
     @abstract The response code indicating your success or failure in confirming or handling the intent.
     */
    @objc public fileprivate(set) var code: ReasonsIntentResponseCode = .unspecified

    /*!
     @abstract Initializes the response object with the specified code and user activity object.
     @discussion The app extension has the option of capturing its private state as an NSUserActivity and returning it as the 'currentActivity'. If the app is launched, an NSUserActivity will be passed in with the private state. The NSUserActivity may also be used to query the app's UI extension (if provided) for a view controller representing the current intent handling state. In the case of app launch, the NSUserActivity will have its activityType set to the name of the intent. This intent object will also be available in the NSUserActivity.interaction property.

     @param  code The response code indicating your success or failure in confirming or handling the intent.
     @param  userActivity The user activity object to use when launching your app. Provide an object if you want to add information that is specific to your app. If you specify nil, the system automatically creates a user activity object for you, sets its type to the class name of the intent being handled, and fills it with an INInteraction object containing the intent and your response.
     */
    @objc(initWithCode:userActivity:)
    public convenience init(code: ReasonsIntentResponseCode, userActivity: NSUserActivity?) {
        self.init()
        self.code = code
        self.userActivity = userActivity
    }

}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ReasonsSUnsupportedReason: Int {
    case tooLong = 1
    case bad
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ReasonsSResolutionResult)
public class ReasonsSResolutionResult: INStringResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ReasonsSUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ReasonsSmUnsupportedReason: Int {
    case one = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ReasonsSmResolutionResult)
public class ReasonsSmResolutionResult: INStringResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ReasonsSmUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ReasonsIUnsupportedReason: Int {
    case greaterThanMaximumValue = 1
    case lessThanMinimumValue
    case custom1
    case negativeNumbersNotSupported
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ReasonsIResolutionResult)
public class ReasonsIResolutionResult: INIntegerResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ReasonsIUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ReasonsI2UnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ReasonsI2ResolutionResult)
public class ReasonsI2ResolutionResult: INIntegerResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ReasonsI2UnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ReasonsBUnsupportedReason: Int {
    case nope = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ReasonsBResolutionResult)
public class ReasonsBResolutionResult: INBooleanResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ReasonsBUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ReasonsOUnsupportedReason: Int {
    case gone = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ReasonsOResolutionResult)
public class ReasonsOResolutionResult: ThingResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ReasonsOUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ReasonsEUnsupportedReason: Int {
    case never = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ReasonsEResolutionResult)
public class ReasonsEResolutionResult: ModeResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ReasonsEUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ReasonsDUnsupportedReason: Int {
    case past = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ReasonsDResolutionResult)
public class ReasonsDResolutionResult: (null) {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ReasonsDUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ReasonsDistUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case far
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ReasonsDistResolutionResult)
public class ReasonsDistResolutionResult: INLengthResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ReasonsDistUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

#endif
