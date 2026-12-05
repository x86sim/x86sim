//
// XYParamsIntent.swift
//
// This file was automatically generated and should not be edited.
//

#if canImport(Intents)

import Intents
import CoreLocation

@available(iOS, introduced: 12.0, deprecated: 12.0, message: "XYParamsMode is deprecated. Please use XYMode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "XYMode")
@available(watchOS, introduced: 5.0, deprecated: 5.0, message: "XYParamsMode is deprecated. Please use XYMode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "XYMode")
@objc internal enum XYParamsMode: Int {
    case `unknown` = 0
    case `fast` = 1
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(XYParamsIntent)
internal class XYParamsIntent: INIntent {

    @NSManaged internal var pDecimal: NSNumber?
    @NSManaged internal var pDecimalMulti: [Double]?
    @NSManaged internal var pInteger: NSNumber?
    @NSManaged internal var pIntegerMulti: [Int]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pBoolean: NSNumber?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pBooleanMulti: [NSNumber]?
    @NSManaged internal var pDouble: Double
    @NSManaged internal var pDoubleMulti: [Double]
    @NSManaged internal var pInt32: Int
    @NSManaged internal var pInt32Multi: [Int]
    @NSManaged internal var pInt64: Integer
    @NSManaged internal var pInt64Multi: [Integer]

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pBool: Bool

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pBoolMulti: [NSNumber]
    @NSManaged internal var pString: String?
    @NSManaged internal var pStringMulti: [String]?
    @NSManaged internal var pDictionary: Dictionary?
    @NSManaged internal var pDictionaryMulti: [Dictionary]?
    @NSManaged internal var pData: Data?
    @NSManaged internal var pDataMulti: [Data]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pFile: INFile?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pFileMulti: [INFile]?
    @NSManaged internal var pDate: Date?
    @NSManaged internal var pDateMulti: [Date]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pDateComponents: DateComponents?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pDateComponentsMulti: [DateComponents]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pTimeInterval: NSNumber?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pTimeIntervalMulti: [NSNumber]?
    @NSManaged internal var pDistance: Measurement<UnitLength>?
    @NSManaged internal var pDistanceMulti: [Measurement<UnitLength>]?
    @NSManaged internal var pTemperature: Measurement<UnitTemperature>?
    @NSManaged internal var pTemperatureMulti: [Measurement<UnitTemperature>]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pMass: Measurement<UnitMass>?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pMassMulti: [Measurement<UnitMass>]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pVolume: Measurement<UnitVolume>?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pVolumeMulti: [Measurement<UnitVolume>]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pSpeed: Measurement<UnitSpeed>?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pSpeedMulti: [Measurement<UnitSpeed>]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pEnergy: Measurement<UnitEnergy>?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged internal var pEnergyMulti: [Measurement<UnitEnergy>]?
    @NSManaged internal var pDecimalNumber: Decimal?
    @NSManaged internal var pDecimalNumberMulti: [Decimal]?
    @NSManaged internal var pURL: URL?
    @NSManaged internal var pURLMulti: [URL]?
    @NSManaged internal var pUUID: UUID?
    @NSManaged internal var pUUIDMulti: [UUID]?
    @NSManaged internal var pUserActivity: UserActivity?
    @NSManaged internal var pUserActivityMulti: [UserActivity]?
    @NSManaged internal var pRange: Range
    @NSManaged internal var pRangeMulti: [NSValue *]
    @NSManaged internal var pPlacemark: CLPlacemark?
    @NSManaged internal var pPlacemarkMulti: [CLPlacemark]?
    @NSManaged internal var pLocation: CLLocation?
    @NSManaged internal var pLocationMulti: [CLLocation]?
    @NSManaged internal var pPerson: INPerson?
    @NSManaged internal var pPersonMulti: [INPerson]?
    @NSManaged internal var pSpeakableString: INSpeakableString?
    @NSManaged internal var pSpeakableStringMulti: [INSpeakableString]?
    @NSManaged internal var pDateComponentsRange: INDateComponentsRange?
    @NSManaged internal var pDateComponentsRangeMulti: [INDateComponentsRange]?
    @NSManaged internal var pImage: INImage?
    @NSManaged internal var pImageMulti: [INImage]?
    @NSManaged internal var pConditionalOperator: INConditionalOperator
    @NSManaged internal var pConditionalOperatorMulti: [NSNumber *]

    @available(iOS 12.0, macOS 12.0, watchOS 5.0, *)
    @NSManaged internal var pCurrencyAmount: INCurrencyAmount?

    @available(iOS 12.0, macOS 12.0, watchOS 5.0, *)
    @NSManaged internal var pCurrencyAmountMulti: [INCurrencyAmount]?
    @NSManaged internal var pPaymentMethod: INPaymentMethod?
    @NSManaged internal var pPaymentMethodMulti: [INPaymentMethod]?
    @NSManaged internal var pFloat: String?
    @NSManaged internal var pFloatMulti: [String]?
    @NSManaged internal var pDuration: String?
    @NSManaged internal var pDurationMulti: [String]?
    @NSManaged internal var pEnum: XYParamsMode
    @NSManaged internal var pEnumMulti: [Int]
    @NSManaged internal var pObject: XYThing?
    @NSManaged internal var pObjectMulti: [XYThing]?
    @NSManaged internal var pBare: INObject?
    @NSManaged internal var pBareMulti: [INObject]?
    @NSManaged internal var pSysItem: INMediaItem?
    @NSManaged internal var pSysItemMulti: [INMediaItem]?

}

/*!
 @abstract Protocol to declare support for handling a XYParamsIntent. By implementing this protocol, a class can provide logic for resolving, confirming and handling the intent.
 @discussion The minimum requirement for an implementing class is that it should be able to handle the intent. The confirmation method is optional. The handling method is always called last, after confirming the intent.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(XYParamsIntentHandling)
internal protocol XYParamsIntentHandling: NSObjectProtocol {

    @available(*, renamed: "handle(intent:)")
    @objc(handleParams:completion:)
    func handle(intent: XYParamsIntent, completion: @escaping (XYParamsIntentResponse) -> Swift.Void)
    
    /*!
     @abstract Handling method - Execute the task represented by the XYParamsIntent that's passed in
     @discussion Called to actually execute the intent. The app must return a response for this intent.

     @param  intent The input intent
     @param  completion The response handling block takes a XYParamsIntentResponse containing the details of the result of having executed the intent

     @see  XYParamsIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(handleParams:completion:)
    func handle(intent: XYParamsIntent) async -> XYParamsIntentResponse

    /*!
     @abstract Resolution methods - Determine if this intent is ready for the next step (confirmation)
     @discussion Called to make sure the app extension is capable of handling this intent in its current form. This method is for validating if the intent needs any further fleshing out.

     @param  intent The input intent
     @param  completion The response block contains an INIntentResolutionResult for the parameter being resolved

     @see INIntentResolutionResult
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDecimal(for:)")
    @objc(resolvePDecimalForParams:withCompletion:)
    func resolvePDecimal(for intent: XYParamsIntent, with completion: @escaping (XYParamsPDecimalResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDecimalForParams:withCompletion:)
    func resolvePDecimal(for intent: XYParamsIntent) async -> XYParamsPDecimalResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDecimalMulti(for:)")
    @objc(resolvePDecimalMultiForParams:withCompletion:)
    func resolvePDecimalMulti(for intent: XYParamsIntent, with completion: @escaping ([XYParamsPDecimalMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDecimalMultiForParams:withCompletion:)
    func resolvePDecimalMulti(for intent: XYParamsIntent) async -> [XYParamsPDecimalMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePInteger(for:)")
    @objc(resolvePIntegerForParams:withCompletion:)
    func resolvePInteger(for intent: XYParamsIntent, with completion: @escaping (XYParamsPIntegerResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePIntegerForParams:withCompletion:)
    func resolvePInteger(for intent: XYParamsIntent) async -> XYParamsPIntegerResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePIntegerMulti(for:)")
    @objc(resolvePIntegerMultiForParams:withCompletion:)
    func resolvePIntegerMulti(for intent: XYParamsIntent, with completion: @escaping ([XYParamsPIntegerMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePIntegerMultiForParams:withCompletion:)
    func resolvePIntegerMulti(for intent: XYParamsIntent) async -> [XYParamsPIntegerMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBoolean(for:)")
    @objc(resolvePBooleanForParams:withCompletion:)
    func resolvePBoolean(for intent: XYParamsIntent, with completion: @escaping (INBooleanResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBooleanForParams:withCompletion:)
    func resolvePBoolean(for intent: XYParamsIntent) async -> INBooleanResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBooleanMulti(for:)")
    @objc(resolvePBooleanMultiForParams:withCompletion:)
    func resolvePBooleanMulti(for intent: XYParamsIntent, with completion: @escaping ([INBooleanResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBooleanMultiForParams:withCompletion:)
    func resolvePBooleanMulti(for intent: XYParamsIntent) async -> [INBooleanResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDouble(for:)")
    @objc(resolvePDoubleForParams:withCompletion:)
    func resolvePDouble(for intent: XYParamsIntent, with completion: @escaping (INDoubleResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDoubleForParams:withCompletion:)
    func resolvePDouble(for intent: XYParamsIntent) async -> INDoubleResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDoubleMulti(for:)")
    @objc(resolvePDoubleMultiForParams:withCompletion:)
    func resolvePDoubleMulti(for intent: XYParamsIntent, with completion: @escaping ([INDoubleResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDoubleMultiForParams:withCompletion:)
    func resolvePDoubleMulti(for intent: XYParamsIntent) async -> [INDoubleResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePInt32(for:)")
    @objc(resolvePInt32ForParams:withCompletion:)
    func resolvePInt32(for intent: XYParamsIntent, with completion: @escaping (INIntegerResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePInt32ForParams:withCompletion:)
    func resolvePInt32(for intent: XYParamsIntent) async -> INIntegerResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePInt32Multi(for:)")
    @objc(resolvePInt32MultiForParams:withCompletion:)
    func resolvePInt32Multi(for intent: XYParamsIntent, with completion: @escaping ([INIntegerResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePInt32MultiForParams:withCompletion:)
    func resolvePInt32Multi(for intent: XYParamsIntent) async -> [INIntegerResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePInt64(for:)")
    @objc(resolvePInt64ForParams:withCompletion:)
    func resolvePInt64(for intent: XYParamsIntent, with completion: @escaping (INIntegerResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePInt64ForParams:withCompletion:)
    func resolvePInt64(for intent: XYParamsIntent) async -> INIntegerResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePInt64Multi(for:)")
    @objc(resolvePInt64MultiForParams:withCompletion:)
    func resolvePInt64Multi(for intent: XYParamsIntent, with completion: @escaping ([INIntegerResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePInt64MultiForParams:withCompletion:)
    func resolvePInt64Multi(for intent: XYParamsIntent) async -> [INIntegerResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBool(for:)")
    @objc(resolvePBoolForParams:withCompletion:)
    func resolvePBool(for intent: XYParamsIntent, with completion: @escaping (INBooleanResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBoolForParams:withCompletion:)
    func resolvePBool(for intent: XYParamsIntent) async -> INBooleanResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBoolMulti(for:)")
    @objc(resolvePBoolMultiForParams:withCompletion:)
    func resolvePBoolMulti(for intent: XYParamsIntent, with completion: @escaping ([INBooleanResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBoolMultiForParams:withCompletion:)
    func resolvePBoolMulti(for intent: XYParamsIntent) async -> [INBooleanResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePString(for:)")
    @objc(resolvePStringForParams:withCompletion:)
    func resolvePString(for intent: XYParamsIntent, with completion: @escaping (INStringResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePStringForParams:withCompletion:)
    func resolvePString(for intent: XYParamsIntent) async -> INStringResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePStringMulti(for:)")
    @objc(resolvePStringMultiForParams:withCompletion:)
    func resolvePStringMulti(for intent: XYParamsIntent, with completion: @escaping ([INStringResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePStringMultiForParams:withCompletion:)
    func resolvePStringMulti(for intent: XYParamsIntent) async -> [INStringResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDictionary(for:)")
    @objc(resolvePDictionaryForParams:withCompletion:)
    func resolvePDictionary(for intent: XYParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDictionaryForParams:withCompletion:)
    func resolvePDictionary(for intent: XYParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDictionaryMulti(for:)")
    @objc(resolvePDictionaryMultiForParams:withCompletion:)
    func resolvePDictionaryMulti(for intent: XYParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDictionaryMultiForParams:withCompletion:)
    func resolvePDictionaryMulti(for intent: XYParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePData(for:)")
    @objc(resolvePDataForParams:withCompletion:)
    func resolvePData(for intent: XYParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDataForParams:withCompletion:)
    func resolvePData(for intent: XYParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDataMulti(for:)")
    @objc(resolvePDataMultiForParams:withCompletion:)
    func resolvePDataMulti(for intent: XYParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDataMultiForParams:withCompletion:)
    func resolvePDataMulti(for intent: XYParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePFile(for:)")
    @objc(resolvePFileForParams:withCompletion:)
    func resolvePFile(for intent: XYParamsIntent, with completion: @escaping (INFileResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePFileForParams:withCompletion:)
    func resolvePFile(for intent: XYParamsIntent) async -> INFileResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePFileMulti(for:)")
    @objc(resolvePFileMultiForParams:withCompletion:)
    func resolvePFileMulti(for intent: XYParamsIntent, with completion: @escaping ([INFileResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePFileMultiForParams:withCompletion:)
    func resolvePFileMulti(for intent: XYParamsIntent) async -> [INFileResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDate(for:)")
    @objc(resolvePDateForParams:withCompletion:)
    func resolvePDate(for intent: XYParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateForParams:withCompletion:)
    func resolvePDate(for intent: XYParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDateMulti(for:)")
    @objc(resolvePDateMultiForParams:withCompletion:)
    func resolvePDateMulti(for intent: XYParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateMultiForParams:withCompletion:)
    func resolvePDateMulti(for intent: XYParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDateComponents(for:)")
    @objc(resolvePDateComponentsForParams:withCompletion:)
    func resolvePDateComponents(for intent: XYParamsIntent, with completion: @escaping (INDateComponentsResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateComponentsForParams:withCompletion:)
    func resolvePDateComponents(for intent: XYParamsIntent) async -> INDateComponentsResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDateComponentsMulti(for:)")
    @objc(resolvePDateComponentsMultiForParams:withCompletion:)
    func resolvePDateComponentsMulti(for intent: XYParamsIntent, with completion: @escaping ([INDateComponentsResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateComponentsMultiForParams:withCompletion:)
    func resolvePDateComponentsMulti(for intent: XYParamsIntent) async -> [INDateComponentsResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePTimeInterval(for:)")
    @objc(resolvePTimeIntervalForParams:withCompletion:)
    func resolvePTimeInterval(for intent: XYParamsIntent, with completion: @escaping (INTimeIntervalResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePTimeIntervalForParams:withCompletion:)
    func resolvePTimeInterval(for intent: XYParamsIntent) async -> INTimeIntervalResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePTimeIntervalMulti(for:)")
    @objc(resolvePTimeIntervalMultiForParams:withCompletion:)
    func resolvePTimeIntervalMulti(for intent: XYParamsIntent, with completion: @escaping ([INTimeIntervalResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePTimeIntervalMultiForParams:withCompletion:)
    func resolvePTimeIntervalMulti(for intent: XYParamsIntent) async -> [INTimeIntervalResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDistance(for:)")
    @objc(resolvePDistanceForParams:withCompletion:)
    func resolvePDistance(for intent: XYParamsIntent, with completion: @escaping (XYParamsPDistanceResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDistanceForParams:withCompletion:)
    func resolvePDistance(for intent: XYParamsIntent) async -> XYParamsPDistanceResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDistanceMulti(for:)")
    @objc(resolvePDistanceMultiForParams:withCompletion:)
    func resolvePDistanceMulti(for intent: XYParamsIntent, with completion: @escaping ([XYParamsPDistanceMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDistanceMultiForParams:withCompletion:)
    func resolvePDistanceMulti(for intent: XYParamsIntent) async -> [XYParamsPDistanceMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePTemperature(for:)")
    @objc(resolvePTemperatureForParams:withCompletion:)
    func resolvePTemperature(for intent: XYParamsIntent, with completion: @escaping (XYParamsPTemperatureResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePTemperatureForParams:withCompletion:)
    func resolvePTemperature(for intent: XYParamsIntent) async -> XYParamsPTemperatureResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePTemperatureMulti(for:)")
    @objc(resolvePTemperatureMultiForParams:withCompletion:)
    func resolvePTemperatureMulti(for intent: XYParamsIntent, with completion: @escaping ([XYParamsPTemperatureMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePTemperatureMultiForParams:withCompletion:)
    func resolvePTemperatureMulti(for intent: XYParamsIntent) async -> [XYParamsPTemperatureMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePMass(for:)")
    @objc(resolvePMassForParams:withCompletion:)
    func resolvePMass(for intent: XYParamsIntent, with completion: @escaping (XYParamsPMassResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePMassForParams:withCompletion:)
    func resolvePMass(for intent: XYParamsIntent) async -> XYParamsPMassResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePMassMulti(for:)")
    @objc(resolvePMassMultiForParams:withCompletion:)
    func resolvePMassMulti(for intent: XYParamsIntent, with completion: @escaping ([XYParamsPMassMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePMassMultiForParams:withCompletion:)
    func resolvePMassMulti(for intent: XYParamsIntent) async -> [XYParamsPMassMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePVolume(for:)")
    @objc(resolvePVolumeForParams:withCompletion:)
    func resolvePVolume(for intent: XYParamsIntent, with completion: @escaping (XYParamsPVolumeResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePVolumeForParams:withCompletion:)
    func resolvePVolume(for intent: XYParamsIntent) async -> XYParamsPVolumeResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePVolumeMulti(for:)")
    @objc(resolvePVolumeMultiForParams:withCompletion:)
    func resolvePVolumeMulti(for intent: XYParamsIntent, with completion: @escaping ([XYParamsPVolumeMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePVolumeMultiForParams:withCompletion:)
    func resolvePVolumeMulti(for intent: XYParamsIntent) async -> [XYParamsPVolumeMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSpeed(for:)")
    @objc(resolvePSpeedForParams:withCompletion:)
    func resolvePSpeed(for intent: XYParamsIntent, with completion: @escaping (XYParamsPSpeedResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSpeedForParams:withCompletion:)
    func resolvePSpeed(for intent: XYParamsIntent) async -> XYParamsPSpeedResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSpeedMulti(for:)")
    @objc(resolvePSpeedMultiForParams:withCompletion:)
    func resolvePSpeedMulti(for intent: XYParamsIntent, with completion: @escaping ([XYParamsPSpeedMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSpeedMultiForParams:withCompletion:)
    func resolvePSpeedMulti(for intent: XYParamsIntent) async -> [XYParamsPSpeedMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePEnergy(for:)")
    @objc(resolvePEnergyForParams:withCompletion:)
    func resolvePEnergy(for intent: XYParamsIntent, with completion: @escaping (XYParamsPEnergyResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePEnergyForParams:withCompletion:)
    func resolvePEnergy(for intent: XYParamsIntent) async -> XYParamsPEnergyResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePEnergyMulti(for:)")
    @objc(resolvePEnergyMultiForParams:withCompletion:)
    func resolvePEnergyMulti(for intent: XYParamsIntent, with completion: @escaping ([XYParamsPEnergyMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePEnergyMultiForParams:withCompletion:)
    func resolvePEnergyMulti(for intent: XYParamsIntent) async -> [XYParamsPEnergyMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDecimalNumber(for:)")
    @objc(resolvePDecimalNumberForParams:withCompletion:)
    func resolvePDecimalNumber(for intent: XYParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDecimalNumberForParams:withCompletion:)
    func resolvePDecimalNumber(for intent: XYParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDecimalNumberMulti(for:)")
    @objc(resolvePDecimalNumberMultiForParams:withCompletion:)
    func resolvePDecimalNumberMulti(for intent: XYParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDecimalNumberMultiForParams:withCompletion:)
    func resolvePDecimalNumberMulti(for intent: XYParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePURL(for:)")
    @objc(resolvePURLForParams:withCompletion:)
    func resolvePURL(for intent: XYParamsIntent, with completion: @escaping (INURLResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePURLForParams:withCompletion:)
    func resolvePURL(for intent: XYParamsIntent) async -> INURLResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePURLMulti(for:)")
    @objc(resolvePURLMultiForParams:withCompletion:)
    func resolvePURLMulti(for intent: XYParamsIntent, with completion: @escaping ([INURLResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePURLMultiForParams:withCompletion:)
    func resolvePURLMulti(for intent: XYParamsIntent) async -> [INURLResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePUUID(for:)")
    @objc(resolvePUUIDForParams:withCompletion:)
    func resolvePUUID(for intent: XYParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePUUIDForParams:withCompletion:)
    func resolvePUUID(for intent: XYParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePUUIDMulti(for:)")
    @objc(resolvePUUIDMultiForParams:withCompletion:)
    func resolvePUUIDMulti(for intent: XYParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePUUIDMultiForParams:withCompletion:)
    func resolvePUUIDMulti(for intent: XYParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePUserActivity(for:)")
    @objc(resolvePUserActivityForParams:withCompletion:)
    func resolvePUserActivity(for intent: XYParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePUserActivityForParams:withCompletion:)
    func resolvePUserActivity(for intent: XYParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePUserActivityMulti(for:)")
    @objc(resolvePUserActivityMultiForParams:withCompletion:)
    func resolvePUserActivityMulti(for intent: XYParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePUserActivityMultiForParams:withCompletion:)
    func resolvePUserActivityMulti(for intent: XYParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePRange(for:)")
    @objc(resolvePRangeForParams:withCompletion:)
    func resolvePRange(for intent: XYParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePRangeForParams:withCompletion:)
    func resolvePRange(for intent: XYParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePRangeMulti(for:)")
    @objc(resolvePRangeMultiForParams:withCompletion:)
    func resolvePRangeMulti(for intent: XYParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePRangeMultiForParams:withCompletion:)
    func resolvePRangeMulti(for intent: XYParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPlacemark(for:)")
    @objc(resolvePPlacemarkForParams:withCompletion:)
    func resolvePPlacemark(for intent: XYParamsIntent, with completion: @escaping (INPlacemarkResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPlacemarkForParams:withCompletion:)
    func resolvePPlacemark(for intent: XYParamsIntent) async -> INPlacemarkResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPlacemarkMulti(for:)")
    @objc(resolvePPlacemarkMultiForParams:withCompletion:)
    func resolvePPlacemarkMulti(for intent: XYParamsIntent, with completion: @escaping ([INPlacemarkResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPlacemarkMultiForParams:withCompletion:)
    func resolvePPlacemarkMulti(for intent: XYParamsIntent) async -> [INPlacemarkResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePLocation(for:)")
    @objc(resolvePLocationForParams:withCompletion:)
    func resolvePLocation(for intent: XYParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePLocationForParams:withCompletion:)
    func resolvePLocation(for intent: XYParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePLocationMulti(for:)")
    @objc(resolvePLocationMultiForParams:withCompletion:)
    func resolvePLocationMulti(for intent: XYParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePLocationMultiForParams:withCompletion:)
    func resolvePLocationMulti(for intent: XYParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPerson(for:)")
    @objc(resolvePPersonForParams:withCompletion:)
    func resolvePPerson(for intent: XYParamsIntent, with completion: @escaping (INPersonResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPersonForParams:withCompletion:)
    func resolvePPerson(for intent: XYParamsIntent) async -> INPersonResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPersonMulti(for:)")
    @objc(resolvePPersonMultiForParams:withCompletion:)
    func resolvePPersonMulti(for intent: XYParamsIntent, with completion: @escaping ([INPersonResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPersonMultiForParams:withCompletion:)
    func resolvePPersonMulti(for intent: XYParamsIntent) async -> [INPersonResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSpeakableString(for:)")
    @objc(resolvePSpeakableStringForParams:withCompletion:)
    func resolvePSpeakableString(for intent: XYParamsIntent, with completion: @escaping (INSpeakableStringResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSpeakableStringForParams:withCompletion:)
    func resolvePSpeakableString(for intent: XYParamsIntent) async -> INSpeakableStringResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSpeakableStringMulti(for:)")
    @objc(resolvePSpeakableStringMultiForParams:withCompletion:)
    func resolvePSpeakableStringMulti(for intent: XYParamsIntent, with completion: @escaping ([INSpeakableStringResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSpeakableStringMultiForParams:withCompletion:)
    func resolvePSpeakableStringMulti(for intent: XYParamsIntent) async -> [INSpeakableStringResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDateComponentsRange(for:)")
    @objc(resolvePDateComponentsRangeForParams:withCompletion:)
    func resolvePDateComponentsRange(for intent: XYParamsIntent, with completion: @escaping (INDateComponentsRangeResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateComponentsRangeForParams:withCompletion:)
    func resolvePDateComponentsRange(for intent: XYParamsIntent) async -> INDateComponentsRangeResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDateComponentsRangeMulti(for:)")
    @objc(resolvePDateComponentsRangeMultiForParams:withCompletion:)
    func resolvePDateComponentsRangeMulti(for intent: XYParamsIntent, with completion: @escaping ([INDateComponentsRangeResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateComponentsRangeMultiForParams:withCompletion:)
    func resolvePDateComponentsRangeMulti(for intent: XYParamsIntent) async -> [INDateComponentsRangeResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePImage(for:)")
    @objc(resolvePImageForParams:withCompletion:)
    func resolvePImage(for intent: XYParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePImageForParams:withCompletion:)
    func resolvePImage(for intent: XYParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePImageMulti(for:)")
    @objc(resolvePImageMultiForParams:withCompletion:)
    func resolvePImageMulti(for intent: XYParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePImageMultiForParams:withCompletion:)
    func resolvePImageMulti(for intent: XYParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePConditionalOperator(for:)")
    @objc(resolvePConditionalOperatorForParams:withCompletion:)
    func resolvePConditionalOperator(for intent: XYParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePConditionalOperatorForParams:withCompletion:)
    func resolvePConditionalOperator(for intent: XYParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePConditionalOperatorMulti(for:)")
    @objc(resolvePConditionalOperatorMultiForParams:withCompletion:)
    func resolvePConditionalOperatorMulti(for intent: XYParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePConditionalOperatorMultiForParams:withCompletion:)
    func resolvePConditionalOperatorMulti(for intent: XYParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePCurrencyAmount(for:)")
    @objc(resolvePCurrencyAmountForParams:withCompletion:)
    func resolvePCurrencyAmount(for intent: XYParamsIntent, with completion: @escaping (XYParamsPCurrencyAmountResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePCurrencyAmountForParams:withCompletion:)
    func resolvePCurrencyAmount(for intent: XYParamsIntent) async -> XYParamsPCurrencyAmountResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePCurrencyAmountMulti(for:)")
    @objc(resolvePCurrencyAmountMultiForParams:withCompletion:)
    func resolvePCurrencyAmountMulti(for intent: XYParamsIntent, with completion: @escaping ([XYParamsPCurrencyAmountMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePCurrencyAmountMultiForParams:withCompletion:)
    func resolvePCurrencyAmountMulti(for intent: XYParamsIntent) async -> [XYParamsPCurrencyAmountMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPaymentMethod(for:)")
    @objc(resolvePPaymentMethodForParams:withCompletion:)
    func resolvePPaymentMethod(for intent: XYParamsIntent, with completion: @escaping (INPaymentMethodResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPaymentMethodForParams:withCompletion:)
    func resolvePPaymentMethod(for intent: XYParamsIntent) async -> INPaymentMethodResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPaymentMethodMulti(for:)")
    @objc(resolvePPaymentMethodMultiForParams:withCompletion:)
    func resolvePPaymentMethodMulti(for intent: XYParamsIntent, with completion: @escaping ([INPaymentMethodResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPaymentMethodMultiForParams:withCompletion:)
    func resolvePPaymentMethodMulti(for intent: XYParamsIntent) async -> [INPaymentMethodResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePFloat(for:)")
    @objc(resolvePFloatForParams:withCompletion:)
    func resolvePFloat(for intent: XYParamsIntent, with completion: @escaping (INStringResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePFloatForParams:withCompletion:)
    func resolvePFloat(for intent: XYParamsIntent) async -> INStringResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePFloatMulti(for:)")
    @objc(resolvePFloatMultiForParams:withCompletion:)
    func resolvePFloatMulti(for intent: XYParamsIntent, with completion: @escaping ([INStringResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePFloatMultiForParams:withCompletion:)
    func resolvePFloatMulti(for intent: XYParamsIntent) async -> [INStringResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDuration(for:)")
    @objc(resolvePDurationForParams:withCompletion:)
    func resolvePDuration(for intent: XYParamsIntent, with completion: @escaping (INStringResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDurationForParams:withCompletion:)
    func resolvePDuration(for intent: XYParamsIntent) async -> INStringResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDurationMulti(for:)")
    @objc(resolvePDurationMultiForParams:withCompletion:)
    func resolvePDurationMulti(for intent: XYParamsIntent, with completion: @escaping ([INStringResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDurationMultiForParams:withCompletion:)
    func resolvePDurationMulti(for intent: XYParamsIntent) async -> [INStringResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePEnum(for:)")
    @objc(resolvePEnumForParams:withCompletion:)
    func resolvePEnum(for intent: XYParamsIntent, with completion: @escaping (XYModeResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePEnumForParams:withCompletion:)
    func resolvePEnum(for intent: XYParamsIntent) async -> XYModeResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePEnumMulti(for:)")
    @objc(resolvePEnumMultiForParams:withCompletion:)
    func resolvePEnumMulti(for intent: XYParamsIntent, with completion: @escaping ([XYModeResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePEnumMultiForParams:withCompletion:)
    func resolvePEnumMulti(for intent: XYParamsIntent) async -> [XYModeResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePObject(for:)")
    @objc(resolvePObjectForParams:withCompletion:)
    func resolvePObject(for intent: XYParamsIntent, with completion: @escaping (XYThingResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePObjectForParams:withCompletion:)
    func resolvePObject(for intent: XYParamsIntent) async -> XYThingResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePObjectMulti(for:)")
    @objc(resolvePObjectMultiForParams:withCompletion:)
    func resolvePObjectMulti(for intent: XYParamsIntent, with completion: @escaping ([XYThingResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePObjectMultiForParams:withCompletion:)
    func resolvePObjectMulti(for intent: XYParamsIntent) async -> [XYThingResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBare(for:)")
    @objc(resolvePBareForParams:withCompletion:)
    func resolvePBare(for intent: XYParamsIntent, with completion: @escaping (INObjectResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBareForParams:withCompletion:)
    func resolvePBare(for intent: XYParamsIntent) async -> INObjectResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBareMulti(for:)")
    @objc(resolvePBareMultiForParams:withCompletion:)
    func resolvePBareMulti(for intent: XYParamsIntent, with completion: @escaping ([INObjectResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBareMultiForParams:withCompletion:)
    func resolvePBareMulti(for intent: XYParamsIntent) async -> [INObjectResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSysItem(for:)")
    @objc(resolvePSysItemForParams:withCompletion:)
    func resolvePSysItem(for intent: XYParamsIntent, with completion: @escaping (INMediaItemResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSysItemForParams:withCompletion:)
    func resolvePSysItem(for intent: XYParamsIntent) async -> INMediaItemResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSysItemMulti(for:)")
    @objc(resolvePSysItemMultiForParams:withCompletion:)
    func resolvePSysItemMulti(for intent: XYParamsIntent, with completion: @escaping ([INMediaItemResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSysItemMultiForParams:withCompletion:)
    func resolvePSysItemMulti(for intent: XYParamsIntent) async -> [INMediaItemResolutionResult]

    /*!
     @abstract Dynamic options methods - provide options for the parameter at runtime
     @discussion Called to query dynamic options for the parameter and this intent in its current form.

     @param  intent The input intent
     @param  completion The response block contains options for the parameter
     */
    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPaymentMethodOptionsCollection(for:)")
    @objc(providePPaymentMethodOptionsCollectionForParams:withCompletion:)
    func providePPaymentMethodOptionsCollection(for intent: XYParamsIntent, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPaymentMethodOptionsCollectionForParams:withCompletion:)
    func providePPaymentMethodOptionsCollection(for intent: XYParamsIntent) async throws -> INObjectCollection<INPaymentMethod>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPaymentMethodMultiOptionsCollection(for:)")
    @objc(providePPaymentMethodMultiOptionsCollectionForParams:withCompletion:)
    func providePPaymentMethodMultiOptionsCollection(for intent: XYParamsIntent, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPaymentMethodMultiOptionsCollectionForParams:withCompletion:)
    func providePPaymentMethodMultiOptionsCollection(for intent: XYParamsIntent) async throws -> INObjectCollection<INPaymentMethod>

    @available(*, renamed: "confirm(intent:)")
    @objc(confirmParams:completion:)
    optional func confirm(intent: XYParamsIntent, completion: @escaping (XYParamsIntentResponse) -> Swift.Void)

    /*!
     @abstract Confirmation method - Validate that this intent is ready for the next step (i.e. handling)
     @discussion Called prior to asking the app to handle the intent. The app should return a response object that contains additional information about the intent, which may be relevant for the system to show the user prior to handling. If unimplemented, the system will assume the intent is valid, and will assume there is no additional information relevant to this intent.

     @param  intent The input intent
     @param  completion The response block contains a XYParamsIntentResponse containing additional details about the intent that may be relevant for the system to show the user prior to handling.

     @see XYParamsIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(confirmParams:completion:)
    optional func confirm(intent: XYParamsIntent) async -> XYParamsIntentResponse

    /*!
     @abstract Default values for parameters with dynamic options
     @discussion Called to query the parameter default value.
     */
    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPaymentMethodForParams:)
    optional func defaultPPaymentMethod(for intent: XYParamsIntent) -> INPaymentMethod?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPaymentMethodMultiForParams:)
    optional func defaultPPaymentMethodMulti(for intent: XYParamsIntent) -> [INPaymentMethod]?

    /*!
     @abstract Deprecated dynamic options methods.
     */
    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPaymentMethodOptionsForParams:withCompletion:)
    optional func providePPaymentMethodOptions(for intent: XYParamsIntent, with completion: @escaping ([INPaymentMethod]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPaymentMethodMultiOptionsForParams:withCompletion:)
    optional func providePPaymentMethodMultiOptions(for intent: XYParamsIntent, with completion: @escaping ([INPaymentMethod]?, Error?) -> Swift.Void)

}

/*!
 @abstract Constants indicating the state of the response.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc internal enum XYParamsIntentResponseCode: Int {
    case unspecified = 0
    case ready
    case continueInApp
    case inProgress
    case success
    case failure
    case failureRequiringAppLaunch
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(XYParamsIntentResponse)
internal class XYParamsIntentResponse: INIntentResponse {

    /*!
     @abstract The response code indicating your success or failure in confirming or handling the intent.
     */
    @objc internal fileprivate(set) var code: XYParamsIntentResponseCode = .unspecified

    /*!
     @abstract Initializes the response object with the specified code and user activity object.
     @discussion The app extension has the option of capturing its private state as an NSUserActivity and returning it as the 'currentActivity'. If the app is launched, an NSUserActivity will be passed in with the private state. The NSUserActivity may also be used to query the app's UI extension (if provided) for a view controller representing the current intent handling state. In the case of app launch, the NSUserActivity will have its activityType set to the name of the intent. This intent object will also be available in the NSUserActivity.interaction property.

     @param  code The response code indicating your success or failure in confirming or handling the intent.
     @param  userActivity The user activity object to use when launching your app. Provide an object if you want to add information that is specific to your app. If you specify nil, the system automatically creates a user activity object for you, sets its type to the class name of the intent being handled, and fills it with an INInteraction object containing the intent and your response.
     */
    @objc(initWithCode:userActivity:)
    internal convenience init(code: XYParamsIntentResponseCode, userActivity: NSUserActivity?) {
        self.init()
        self.code = code
        self.userActivity = userActivity
    }

}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPDecimalUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPDecimalResolutionResult)
internal class XYParamsPDecimalResolutionResult: INDoubleResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPDecimalUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPDecimalMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPDecimalMultiResolutionResult)
internal class XYParamsPDecimalMultiResolutionResult: INDoubleResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPDecimalMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPIntegerUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPIntegerResolutionResult)
internal class XYParamsPIntegerResolutionResult: INIntegerResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPIntegerUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPIntegerMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPIntegerMultiResolutionResult)
internal class XYParamsPIntegerMultiResolutionResult: INIntegerResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPIntegerMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPDistanceUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPDistanceResolutionResult)
internal class XYParamsPDistanceResolutionResult: INLengthResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPDistanceUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPDistanceMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPDistanceMultiResolutionResult)
internal class XYParamsPDistanceMultiResolutionResult: INLengthResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPDistanceMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPTemperatureUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPTemperatureResolutionResult)
internal class XYParamsPTemperatureResolutionResult: INTemperatureResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPTemperatureUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPTemperatureMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPTemperatureMultiResolutionResult)
internal class XYParamsPTemperatureMultiResolutionResult: INTemperatureResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPTemperatureMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPMassUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPMassResolutionResult)
internal class XYParamsPMassResolutionResult: INMassResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPMassUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPMassMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPMassMultiResolutionResult)
internal class XYParamsPMassMultiResolutionResult: INMassResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPMassMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPVolumeUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPVolumeResolutionResult)
internal class XYParamsPVolumeResolutionResult: INVolumeResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPVolumeUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPVolumeMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPVolumeMultiResolutionResult)
internal class XYParamsPVolumeMultiResolutionResult: INVolumeResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPVolumeMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPSpeedUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPSpeedResolutionResult)
internal class XYParamsPSpeedResolutionResult: INSpeedResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPSpeedUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPSpeedMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPSpeedMultiResolutionResult)
internal class XYParamsPSpeedMultiResolutionResult: INSpeedResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPSpeedMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPEnergyUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPEnergyResolutionResult)
internal class XYParamsPEnergyResolutionResult: INEnergyResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPEnergyUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPEnergyMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPEnergyMultiResolutionResult)
internal class XYParamsPEnergyMultiResolutionResult: INEnergyResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPEnergyMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPCurrencyAmountUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPCurrencyAmountResolutionResult)
internal class XYParamsPCurrencyAmountResolutionResult: INCurrencyAmountResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPCurrencyAmountUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc internal enum XYParamsPCurrencyAmountMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYParamsPCurrencyAmountMultiResolutionResult)
internal class XYParamsPCurrencyAmountMultiResolutionResult: INCurrencyAmountResolutionResult {
    @objc(unsupportedForReason:)
    internal class func unsupported(forReason reason: XYParamsPCurrencyAmountMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

#endif
