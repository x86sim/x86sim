//
// OrderIntent.swift
//
// This file was automatically generated and should not be edited.
//

#if canImport(Intents)

import Intents
import CoreLocation

@available(iOS, introduced: 12.0, deprecated: 12.0, message: "OrderZeta is deprecated. Please use Zeta instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Zeta")
@available(watchOS, introduced: 5.0, deprecated: 5.0, message: "OrderZeta is deprecated. Please use Zeta instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Zeta")
@objc public enum OrderZeta: Int {
    case `unknown` = 0
    case `a` = 1
}

@available(iOS, introduced: 12.0, deprecated: 12.0, message: "OrderAlpha is deprecated. Please use Alpha instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Alpha")
@available(watchOS, introduced: 5.0, deprecated: 5.0, message: "OrderAlpha is deprecated. Please use Alpha instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Alpha")
@objc public enum OrderAlpha: Int {
    case `unknown` = 0
    case `a` = 1
}

@available(iOS, introduced: 12.0, deprecated: 12.0, message: "OrderMid is deprecated. Please use Mid instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Mid")
@available(watchOS, introduced: 5.0, deprecated: 5.0, message: "OrderMid is deprecated. Please use Mid instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Mid")
@objc public enum OrderMid: Int {
    case `unknown` = 0
    case `a` = 1
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(OrderIntent)
public class OrderIntent: INIntent {

    @NSManaged public var z: OrderZeta
    @NSManaged public var a: OrderAlpha
    @NSManaged public var pl: CLPlacemark?

}

/*!
 @abstract Protocol to declare support for handling a OrderIntent. By implementing this protocol, a class can provide logic for resolving, confirming and handling the intent.
 @discussion The minimum requirement for an implementing class is that it should be able to handle the intent. The confirmation method is optional. The handling method is always called last, after confirming the intent.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(OrderIntentHandling)
public protocol OrderIntentHandling: NSObjectProtocol {

    @available(*, renamed: "handle(intent:)")
    @objc(handleOrder:completion:)
    func handle(intent: OrderIntent, completion: @escaping (OrderIntentResponse) -> Swift.Void)
    
    /*!
     @abstract Handling method - Execute the task represented by the OrderIntent that's passed in
     @discussion Called to actually execute the intent. The app must return a response for this intent.

     @param  intent The input intent
     @param  completion The response handling block takes a OrderIntentResponse containing the details of the result of having executed the intent

     @see  OrderIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(handleOrder:completion:)
    func handle(intent: OrderIntent) async -> OrderIntentResponse

    /*!
     @abstract Dynamic options methods - provide options for the parameter at runtime
     @discussion Called to query dynamic options for the parameter and this intent in its current form.

     @param  intent The input intent
     @param  completion The response block contains options for the parameter
     */
    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "provideZOptionsCollection(for:)")
    @objc(provideZOptionsCollectionForOrder:withCompletion:)
    func provideZOptionsCollection(for intent: OrderIntent, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(provideZOptionsCollectionForOrder:withCompletion:)
    func provideZOptionsCollection(for intent: OrderIntent) async throws -> INObjectCollection<Int>

    @available(*, renamed: "confirm(intent:)")
    @objc(confirmOrder:completion:)
    optional func confirm(intent: OrderIntent, completion: @escaping (OrderIntentResponse) -> Swift.Void)

    /*!
     @abstract Confirmation method - Validate that this intent is ready for the next step (i.e. handling)
     @discussion Called prior to asking the app to handle the intent. The app should return a response object that contains additional information about the intent, which may be relevant for the system to show the user prior to handling. If unimplemented, the system will assume the intent is valid, and will assume there is no additional information relevant to this intent.

     @param  intent The input intent
     @param  completion The response block contains a OrderIntentResponse containing additional details about the intent that may be relevant for the system to show the user prior to handling.

     @see OrderIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(confirmOrder:completion:)
    optional func confirm(intent: OrderIntent) async -> OrderIntentResponse

    /*!
     @abstract Default values for parameters with dynamic options
     @discussion Called to query the parameter default value.
     */
    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultZForOrder:)
    optional func defaultZ(for intent: OrderIntent) -> OrderZeta?

    /*!
     @abstract Deprecated dynamic options methods.
     */
    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(provideZOptionsForOrder:withCompletion:)
    optional func provideZOptions(for intent: OrderIntent, with completion: @escaping ([Int]?, Error?) -> Swift.Void)

}

/*!
 @abstract Constants indicating the state of the response.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc public enum OrderIntentResponseCode: Int {
    case unspecified = 0
    case ready
    case continueInApp
    case inProgress
    case success
    case failure
    case failureRequiringAppLaunch
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(OrderIntentResponse)
public class OrderIntentResponse: INIntentResponse {

    @NSManaged public var r1: OrderMid
    @NSManaged public var r2: OrderAlpha

    /*!
     @abstract The response code indicating your success or failure in confirming or handling the intent.
     */
    @objc public fileprivate(set) var code: OrderIntentResponseCode = .unspecified

    /*!
     @abstract Initializes the response object with the specified code and user activity object.
     @discussion The app extension has the option of capturing its private state as an NSUserActivity and returning it as the 'currentActivity'. If the app is launched, an NSUserActivity will be passed in with the private state. The NSUserActivity may also be used to query the app's UI extension (if provided) for a view controller representing the current intent handling state. In the case of app launch, the NSUserActivity will have its activityType set to the name of the intent. This intent object will also be available in the NSUserActivity.interaction property.

     @param  code The response code indicating your success or failure in confirming or handling the intent.
     @param  userActivity The user activity object to use when launching your app. Provide an object if you want to add information that is specific to your app. If you specify nil, the system automatically creates a user activity object for you, sets its type to the class name of the intent being handled, and fills it with an INInteraction object containing the intent and your response.
     */
    @objc(initWithCode:userActivity:)
    public convenience init(code: OrderIntentResponseCode, userActivity: NSUserActivity?) {
        self.init()
        self.code = code
        self.userActivity = userActivity
    }

    /*!
     @abstract Initializes and returns the response object with the failure code.
     */
    @objc(failureIntentResponseWithR1:)
    public static func failure(r1: OrderMid) -> OrderIntentResponse {
        let intentResponse = OrderIntentResponse(code: .failure, userActivity: nil)
        intentResponse.r1 = r1
        return intentResponse
    }

}

#endif
