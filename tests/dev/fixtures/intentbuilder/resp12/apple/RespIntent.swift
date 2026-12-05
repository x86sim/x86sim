//
// RespIntent.swift
//
// This file was automatically generated and should not be edited.
//

#if canImport(Intents)

import Intents
import CoreLocation

@available(iOS, introduced: 12.0, deprecated: 12.0, message: "RespMode is deprecated. Please use Mode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Mode")
@available(watchOS, introduced: 5.0, deprecated: 5.0, message: "RespMode is deprecated. Please use Mode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Mode")
@objc public enum RespMode: Int {
    case `unknown` = 0
    case `fast` = 1
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(RespIntent)
public class RespIntent: INIntent {

}

/*!
 @abstract Protocol to declare support for handling a RespIntent. By implementing this protocol, a class can provide logic for resolving, confirming and handling the intent.
 @discussion The minimum requirement for an implementing class is that it should be able to handle the intent. The confirmation method is optional. The handling method is always called last, after confirming the intent.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(RespIntentHandling)
public protocol RespIntentHandling: NSObjectProtocol {

    @available(*, renamed: "handle(intent:)")
    @objc(handleResp:completion:)
    func handle(intent: RespIntent, completion: @escaping (RespIntentResponse) -> Swift.Void)
    
    /*!
     @abstract Handling method - Execute the task represented by the RespIntent that's passed in
     @discussion Called to actually execute the intent. The app must return a response for this intent.

     @param  intent The input intent
     @param  completion The response handling block takes a RespIntentResponse containing the details of the result of having executed the intent

     @see  RespIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(handleResp:completion:)
    func handle(intent: RespIntent) async -> RespIntentResponse

    @available(*, renamed: "confirm(intent:)")
    @objc(confirmResp:completion:)
    optional func confirm(intent: RespIntent, completion: @escaping (RespIntentResponse) -> Swift.Void)

    /*!
     @abstract Confirmation method - Validate that this intent is ready for the next step (i.e. handling)
     @discussion Called prior to asking the app to handle the intent. The app should return a response object that contains additional information about the intent, which may be relevant for the system to show the user prior to handling. If unimplemented, the system will assume the intent is valid, and will assume there is no additional information relevant to this intent.

     @param  intent The input intent
     @param  completion The response block contains a RespIntentResponse containing additional details about the intent that may be relevant for the system to show the user prior to handling.

     @see RespIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(confirmResp:completion:)
    optional func confirm(intent: RespIntent) async -> RespIntentResponse

}

/*!
 @abstract Constants indicating the state of the response.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc public enum RespIntentResponseCode: Int {
    case unspecified = 0
    case ready
    case continueInApp
    case inProgress
    case success
    case failure
    case failureRequiringAppLaunch
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(RespIntentResponse)
public class RespIntentResponse: INIntentResponse {

    @NSManaged public var pDecimal: NSNumber?
    @NSManaged public var pDecimalMulti: [Double]?
    @NSManaged public var pInteger: NSNumber?
    @NSManaged public var pIntegerMulti: [Int]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pBoolean: NSNumber?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pBooleanMulti: [NSNumber]?
    @NSManaged public var pDouble: Double
    @NSManaged public var pDoubleMulti: [Double]
    @NSManaged public var pInt32: Int
    @NSManaged public var pInt32Multi: [Int]
    @NSManaged public var pInt64: Integer
    @NSManaged public var pInt64Multi: [Integer]

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pBool: Bool

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pBoolMulti: [NSNumber]
    @NSManaged public var pString: String?
    @NSManaged public var pStringMulti: [String]?
    @NSManaged public var pDictionary: Dictionary?
    @NSManaged public var pDictionaryMulti: [Dictionary]?
    @NSManaged public var pData: Data?
    @NSManaged public var pDataMulti: [Data]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pFile: INFile?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pFileMulti: [INFile]?
    @NSManaged public var pDate: Date?
    @NSManaged public var pDateMulti: [Date]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pDateComponents: DateComponents?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pDateComponentsMulti: [DateComponents]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pTimeInterval: NSNumber?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pTimeIntervalMulti: [NSNumber]?
    @NSManaged public var pDistance: Measurement<UnitLength>?
    @NSManaged public var pDistanceMulti: [Measurement<UnitLength>]?
    @NSManaged public var pTemperature: Measurement<UnitTemperature>?
    @NSManaged public var pTemperatureMulti: [Measurement<UnitTemperature>]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pMass: Measurement<UnitMass>?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pMassMulti: [Measurement<UnitMass>]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pVolume: Measurement<UnitVolume>?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pVolumeMulti: [Measurement<UnitVolume>]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pSpeed: Measurement<UnitSpeed>?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pSpeedMulti: [Measurement<UnitSpeed>]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pEnergy: Measurement<UnitEnergy>?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pEnergyMulti: [Measurement<UnitEnergy>]?
    @NSManaged public var pDecimalNumber: Decimal?
    @NSManaged public var pDecimalNumberMulti: [Decimal]?
    @NSManaged public var pURL: URL?
    @NSManaged public var pURLMulti: [URL]?
    @NSManaged public var pUUID: UUID?
    @NSManaged public var pUUIDMulti: [UUID]?
    @NSManaged public var pUserActivity: UserActivity?
    @NSManaged public var pUserActivityMulti: [UserActivity]?
    @NSManaged public var pRange: Range
    @NSManaged public var pRangeMulti: [NSValue *]
    @NSManaged public var pPlacemark: CLPlacemark?
    @NSManaged public var pPlacemarkMulti: [CLPlacemark]?
    @NSManaged public var pLocation: CLLocation?
    @NSManaged public var pLocationMulti: [CLLocation]?
    @NSManaged public var pPerson: INPerson?
    @NSManaged public var pPersonMulti: [INPerson]?
    @NSManaged public var pSpeakableString: INSpeakableString?
    @NSManaged public var pSpeakableStringMulti: [INSpeakableString]?
    @NSManaged public var pDateComponentsRange: INDateComponentsRange?
    @NSManaged public var pDateComponentsRangeMulti: [INDateComponentsRange]?
    @NSManaged public var pImage: INImage?
    @NSManaged public var pImageMulti: [INImage]?
    @NSManaged public var pConditionalOperator: INConditionalOperator
    @NSManaged public var pConditionalOperatorMulti: [NSNumber *]

    @available(iOS 12.0, macOS 12.0, watchOS 5.0, *)
    @NSManaged public var pCurrencyAmount: INCurrencyAmount?

    @available(iOS 12.0, macOS 12.0, watchOS 5.0, *)
    @NSManaged public var pCurrencyAmountMulti: [INCurrencyAmount]?
    @NSManaged public var pPaymentMethod: INPaymentMethod?
    @NSManaged public var pPaymentMethodMulti: [INPaymentMethod]?
    @NSManaged public var pFloat: String?
    @NSManaged public var pFloatMulti: [String]?
    @NSManaged public var pDuration: String?
    @NSManaged public var pDurationMulti: [String]?
    @NSManaged public var pEnum: RespMode
    @NSManaged public var pEnumMulti: [Int]
    @NSManaged public var pObject: Thing?
    @NSManaged public var pObjectMulti: [Thing]?
    @NSManaged public var pBare: INObject?
    @NSManaged public var pBareMulti: [INObject]?
    @NSManaged public var pSysItem: INMediaItem?
    @NSManaged public var pSysItemMulti: [INMediaItem]?

    /*!
     @abstract The response code indicating your success or failure in confirming or handling the intent.
     */
    @objc public fileprivate(set) var code: RespIntentResponseCode = .unspecified

    /*!
     @abstract Initializes the response object with the specified code and user activity object.
     @discussion The app extension has the option of capturing its private state as an NSUserActivity and returning it as the 'currentActivity'. If the app is launched, an NSUserActivity will be passed in with the private state. The NSUserActivity may also be used to query the app's UI extension (if provided) for a view controller representing the current intent handling state. In the case of app launch, the NSUserActivity will have its activityType set to the name of the intent. This intent object will also be available in the NSUserActivity.interaction property.

     @param  code The response code indicating your success or failure in confirming or handling the intent.
     @param  userActivity The user activity object to use when launching your app. Provide an object if you want to add information that is specific to your app. If you specify nil, the system automatically creates a user activity object for you, sets its type to the class name of the intent being handled, and fills it with an INInteraction object containing the intent and your response.
     */
    @objc(initWithCode:userActivity:)
    public convenience init(code: RespIntentResponseCode, userActivity: NSUserActivity?) {
        self.init()
        self.code = code
        self.userActivity = userActivity
    }

}

#endif
