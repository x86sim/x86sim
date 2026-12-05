//
// ProbeIntent.swift
//
// This file was automatically generated and should not be edited.
//

#if canImport(Intents)

import Intents
import CoreLocation

@available(iOS, introduced: 12.0, deprecated: 12.0, message: "ProbeMode is deprecated. Please use Mode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Mode")
@available(watchOS, introduced: 5.0, deprecated: 5.0, message: "ProbeMode is deprecated. Please use Mode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Mode")
@objc public enum ProbeMode: Int {
    case `unknown` = 0
    case `fast` = 1
    case `slow` = 5
    case `default` = 0
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(ProbeIntent)
public class ProbeIntent: INIntent {

    @NSManaged public var pS: String?
    @NSManaged public var pSMulti: [String]?
    @NSManaged public var pI: NSNumber?
    @NSManaged public var pIMulti: [Int]?
    @NSManaged public var pO: Thing?
    @NSManaged public var pOMulti: [Thing]?
    @NSManaged public var pB: INObject?
    @NSManaged public var pBMulti: [INObject]?
    @NSManaged public var pE: ProbeMode
    @NSManaged public var pEMulti: [Int]
    @NSManaged public var pP: INPerson?
    @NSManaged public var pPMulti: [INPerson]?

    @available(iOS 12.0, macOS 12.0, watchOS 5.0, *)
    @NSManaged public var pC: INCurrencyAmount?

    @available(iOS 12.0, macOS 12.0, watchOS 5.0, *)
    @NSManaged public var pCMulti: [INCurrencyAmount]?
    @NSManaged public var pL: CLPlacemark?
    @NSManaged public var pLMulti: [CLPlacemark]?
    @NSManaged public var pD: Date?
    @NSManaged public var pDMulti: [Date]?
    @NSManaged public var pU: URL?
    @NSManaged public var pUMulti: [URL]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pF: INFile?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pFMulti: [INFile]?
    @NSManaged public var pPay: INPaymentMethod?
    @NSManaged public var pPayMulti: [INPaymentMethod]?
    @NSManaged public var pDist: Measurement<UnitLength>?
    @NSManaged public var pDistMulti: [Measurement<UnitLength>]?

}

/*!
 @abstract Protocol to declare support for handling a ProbeIntent. By implementing this protocol, a class can provide logic for resolving, confirming and handling the intent.
 @discussion The minimum requirement for an implementing class is that it should be able to handle the intent. The confirmation method is optional. The handling method is always called last, after confirming the intent.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(ProbeIntentHandling)
public protocol ProbeIntentHandling: NSObjectProtocol {

    @available(*, renamed: "handle(intent:)")
    @objc(handleProbe:completion:)
    func handle(intent: ProbeIntent, completion: @escaping (ProbeIntentResponse) -> Swift.Void)
    
    /*!
     @abstract Handling method - Execute the task represented by the ProbeIntent that's passed in
     @discussion Called to actually execute the intent. The app must return a response for this intent.

     @param  intent The input intent
     @param  completion The response handling block takes a ProbeIntentResponse containing the details of the result of having executed the intent

     @see  ProbeIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(handleProbe:completion:)
    func handle(intent: ProbeIntent) async -> ProbeIntentResponse

    /*!
     @abstract Dynamic options methods - provide options for the parameter at runtime
     @discussion Called to query dynamic options for the parameter and this intent in its current form.

     @param  intent The input intent
     @param  completion The response block contains options for the parameter
     */
    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPayOptionsCollection(for:)")
    @objc(providePPayOptionsCollectionForProbe:withCompletion:)
    func providePPayOptionsCollection(for intent: ProbeIntent, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPayOptionsCollectionForProbe:withCompletion:)
    func providePPayOptionsCollection(for intent: ProbeIntent) async throws -> INObjectCollection<INPaymentMethod>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPayMultiOptionsCollection(for:)")
    @objc(providePPayMultiOptionsCollectionForProbe:withCompletion:)
    func providePPayMultiOptionsCollection(for intent: ProbeIntent, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPayMultiOptionsCollectionForProbe:withCompletion:)
    func providePPayMultiOptionsCollection(for intent: ProbeIntent) async throws -> INObjectCollection<INPaymentMethod>

    @available(*, renamed: "confirm(intent:)")
    @objc(confirmProbe:completion:)
    optional func confirm(intent: ProbeIntent, completion: @escaping (ProbeIntentResponse) -> Swift.Void)

    /*!
     @abstract Confirmation method - Validate that this intent is ready for the next step (i.e. handling)
     @discussion Called prior to asking the app to handle the intent. The app should return a response object that contains additional information about the intent, which may be relevant for the system to show the user prior to handling. If unimplemented, the system will assume the intent is valid, and will assume there is no additional information relevant to this intent.

     @param  intent The input intent
     @param  completion The response block contains a ProbeIntentResponse containing additional details about the intent that may be relevant for the system to show the user prior to handling.

     @see ProbeIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(confirmProbe:completion:)
    optional func confirm(intent: ProbeIntent) async -> ProbeIntentResponse

    /*!
     @abstract Default values for parameters with dynamic options
     @discussion Called to query the parameter default value.
     */
    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPayForProbe:)
    optional func defaultPPay(for intent: ProbeIntent) -> INPaymentMethod?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPayMultiForProbe:)
    optional func defaultPPayMulti(for intent: ProbeIntent) -> [INPaymentMethod]?

    /*!
     @abstract Deprecated dynamic options methods.
     */
    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPayOptionsForProbe:withCompletion:)
    optional func providePPayOptions(for intent: ProbeIntent, with completion: @escaping ([INPaymentMethod]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPayMultiOptionsForProbe:withCompletion:)
    optional func providePPayMultiOptions(for intent: ProbeIntent, with completion: @escaping ([INPaymentMethod]?, Error?) -> Swift.Void)

}

/*!
 @abstract Constants indicating the state of the response.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc public enum ProbeIntentResponseCode: Int {
    case unspecified = 0
    case ready
    case continueInApp
    case inProgress
    case success
    case failure
    case failureRequiringAppLaunch
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(ProbeIntentResponse)
public class ProbeIntentResponse: INIntentResponse {

    /*!
     @abstract The response code indicating your success or failure in confirming or handling the intent.
     */
    @objc public fileprivate(set) var code: ProbeIntentResponseCode = .unspecified

    /*!
     @abstract Initializes the response object with the specified code and user activity object.
     @discussion The app extension has the option of capturing its private state as an NSUserActivity and returning it as the 'currentActivity'. If the app is launched, an NSUserActivity will be passed in with the private state. The NSUserActivity may also be used to query the app's UI extension (if provided) for a view controller representing the current intent handling state. In the case of app launch, the NSUserActivity will have its activityType set to the name of the intent. This intent object will also be available in the NSUserActivity.interaction property.

     @param  code The response code indicating your success or failure in confirming or handling the intent.
     @param  userActivity The user activity object to use when launching your app. Provide an object if you want to add information that is specific to your app. If you specify nil, the system automatically creates a user activity object for you, sets its type to the class name of the intent being handled, and fills it with an INInteraction object containing the intent and your response.
     */
    @objc(initWithCode:userActivity:)
    public convenience init(code: ProbeIntentResponseCode, userActivity: NSUserActivity?) {
        self.init()
        self.code = code
        self.userActivity = userActivity
    }

}

#endif
