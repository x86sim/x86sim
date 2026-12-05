//
// CodesIntent.swift
//
// This file was automatically generated and should not be edited.
//

#if canImport(Intents)

import Intents

@available(iOS, introduced: 12.0, deprecated: 12.0, message: "CodesMode is deprecated. Please use Mode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Mode")
@available(watchOS, introduced: 5.0, deprecated: 5.0, message: "CodesMode is deprecated. Please use Mode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Mode")
@objc public enum CodesMode: Int {
    case `unknown` = 0
    case `fast` = 1
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(CodesIntent)
public class CodesIntent: INIntent {

}

/*!
 @abstract Protocol to declare support for handling a CodesIntent. By implementing this protocol, a class can provide logic for resolving, confirming and handling the intent.
 @discussion The minimum requirement for an implementing class is that it should be able to handle the intent. The confirmation method is optional. The handling method is always called last, after confirming the intent.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(CodesIntentHandling)
public protocol CodesIntentHandling: NSObjectProtocol {

    @available(*, renamed: "handle(intent:)")
    @objc(handleCodes:completion:)
    func handle(intent: CodesIntent, completion: @escaping (CodesIntentResponse) -> Swift.Void)
    
    /*!
     @abstract Handling method - Execute the task represented by the CodesIntent that's passed in
     @discussion Called to actually execute the intent. The app must return a response for this intent.

     @param  intent The input intent
     @param  completion The response handling block takes a CodesIntentResponse containing the details of the result of having executed the intent

     @see  CodesIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(handleCodes:completion:)
    func handle(intent: CodesIntent) async -> CodesIntentResponse

    @available(*, renamed: "confirm(intent:)")
    @objc(confirmCodes:completion:)
    optional func confirm(intent: CodesIntent, completion: @escaping (CodesIntentResponse) -> Swift.Void)

    /*!
     @abstract Confirmation method - Validate that this intent is ready for the next step (i.e. handling)
     @discussion Called prior to asking the app to handle the intent. The app should return a response object that contains additional information about the intent, which may be relevant for the system to show the user prior to handling. If unimplemented, the system will assume the intent is valid, and will assume there is no additional information relevant to this intent.

     @param  intent The input intent
     @param  completion The response block contains a CodesIntentResponse containing additional details about the intent that may be relevant for the system to show the user prior to handling.

     @see CodesIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(confirmCodes:completion:)
    optional func confirm(intent: CodesIntent) async -> CodesIntentResponse

}

/*!
 @abstract Constants indicating the state of the response.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc public enum CodesIntentResponseCode: Int {
    case unspecified = 0
    case ready
    case continueInApp
    case inProgress
    case success
    case failure
    case failureRequiringAppLaunch
    case customOk = 100
    case customFail
    case customPlain
    case customSame
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(CodesIntentResponse)
public class CodesIntentResponse: INIntentResponse {

    @NSManaged public var reason: String?
    @NSManaged public var count: NSNumber?
    @NSManaged public var mode: CodesMode
    @NSManaged public var thing: Thing?
    @NSManaged public var names: [String]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var flag: NSNumber?

    /*!
     @abstract The response code indicating your success or failure in confirming or handling the intent.
     */
    @objc public fileprivate(set) var code: CodesIntentResponseCode = .unspecified

    /*!
     @abstract Initializes the response object with the specified code and user activity object.
     @discussion The app extension has the option of capturing its private state as an NSUserActivity and returning it as the 'currentActivity'. If the app is launched, an NSUserActivity will be passed in with the private state. The NSUserActivity may also be used to query the app's UI extension (if provided) for a view controller representing the current intent handling state. In the case of app launch, the NSUserActivity will have its activityType set to the name of the intent. This intent object will also be available in the NSUserActivity.interaction property.

     @param  code The response code indicating your success or failure in confirming or handling the intent.
     @param  userActivity The user activity object to use when launching your app. Provide an object if you want to add information that is specific to your app. If you specify nil, the system automatically creates a user activity object for you, sets its type to the class name of the intent being handled, and fills it with an INInteraction object containing the intent and your response.
     */
    @objc(initWithCode:userActivity:)
    public convenience init(code: CodesIntentResponseCode, userActivity: NSUserActivity?) {
        self.init()
        self.code = code
        self.userActivity = userActivity
    }

    /*!
     @abstract Initializes and returns the response object with the ready code.
     */
    @objc(readyIntentResponseWithReason:)
    public static func ready(reason: String) -> CodesIntentResponse {
        let intentResponse = CodesIntentResponse(code: .ready, userActivity: nil)
        intentResponse.reason = reason
        return intentResponse
    }

    /*!
     @abstract Initializes and returns the response object with the continueInApp code.
     */
    @objc(continueInAppIntentResponseWithReason:)
    public static func continueInApp(reason: String) -> CodesIntentResponse {
        let intentResponse = CodesIntentResponse(code: .continueInApp, userActivity: nil)
        intentResponse.reason = reason
        return intentResponse
    }

    /*!
     @abstract Initializes and returns the response object with the inProgress code.
     */
    @objc(inProgressIntentResponseWithCount:)
    public static func inProgress(count: NSNumber) -> CodesIntentResponse {
        let intentResponse = CodesIntentResponse(code: .inProgress, userActivity: nil)
        intentResponse.count = count
        return intentResponse
    }

    /*!
     @abstract Initializes and returns the response object with the success code.
     */
    @objc(successIntentResponseWithCount:thing:)
    public static func success(count: NSNumber, thing: Thing) -> CodesIntentResponse {
        let intentResponse = CodesIntentResponse(code: .success, userActivity: nil)
        intentResponse.count = count
        intentResponse.thing = thing
        return intentResponse
    }

    /*!
     @abstract Initializes and returns the response object with the failure code.
     */
    @objc(failureIntentResponseWithReason:)
    public static func failure(reason: String) -> CodesIntentResponse {
        let intentResponse = CodesIntentResponse(code: .failure, userActivity: nil)
        intentResponse.reason = reason
        return intentResponse
    }

    /*!
     @abstract Initializes and returns the response object with the failureRequiringAppLaunch code.
     */
    @objc(failureRequiringAppLaunchIntentResponseWithReason:)
    public static func failureRequiringAppLaunch(reason: String) -> CodesIntentResponse {
        let intentResponse = CodesIntentResponse(code: .failureRequiringAppLaunch, userActivity: nil)
        intentResponse.reason = reason
        return intentResponse
    }

    /*!
     @abstract Initializes and returns the response object with the customOk code.
     */
    @objc(customOkIntentResponseWithNames:mode:)
    public static func customOk(names: [String], mode: CodesMode) -> CodesIntentResponse {
        let intentResponse = CodesIntentResponse(code: .customOk, userActivity: nil)
        intentResponse.names = names
        intentResponse.mode = mode
        return intentResponse
    }

    /*!
     @abstract Initializes and returns the response object with the customFail code.
     */
    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @objc(customFailIntentResponseWithReason:count:flag:)
    public static func customFail(reason: String, count: NSNumber, flag: NSNumber) -> CodesIntentResponse {
        let intentResponse = CodesIntentResponse(code: .customFail, userActivity: nil)
        intentResponse.reason = reason
        intentResponse.count = count
        intentResponse.flag = flag
        return intentResponse
    }

    /*!
     @abstract Initializes and returns the response object with the customSame code.
     */
    @objc(customSameIntentResponseWithReason:)
    public static func customSame(reason: String) -> CodesIntentResponse {
        let intentResponse = CodesIntentResponse(code: .customSame, userActivity: nil)
        intentResponse.reason = reason
        return intentResponse
    }

}

#endif
