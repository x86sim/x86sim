//
// ParamsIntent.swift
//
// This file was automatically generated and should not be edited.
//

#if canImport(Intents)

import Intents
import CoreLocation

@available(iOS, introduced: 12.0, deprecated: 12.0, message: "ParamsMode is deprecated. Please use Mode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Mode")
@available(watchOS, introduced: 5.0, deprecated: 5.0, message: "ParamsMode is deprecated. Please use Mode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "Mode")
@objc public enum ParamsMode: Int {
    case `unknown` = 0
    case `fast` = 1
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(ParamsIntent)
public class ParamsIntent: INIntent {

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
    @NSManaged public var pEnum: ParamsMode
    @NSManaged public var pEnumMulti: [Int]
    @NSManaged public var pObject: Thing?
    @NSManaged public var pObjectMulti: [Thing]?
    @NSManaged public var pBare: INObject?
    @NSManaged public var pBareMulti: [INObject]?
    @NSManaged public var pSysItem: INMediaItem?
    @NSManaged public var pSysItemMulti: [INMediaItem]?

}

/*!
 @abstract Protocol to declare support for handling a ParamsIntent. By implementing this protocol, a class can provide logic for resolving, confirming and handling the intent.
 @discussion The minimum requirement for an implementing class is that it should be able to handle the intent. The confirmation method is optional. The handling method is always called last, after confirming the intent.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(ParamsIntentHandling)
public protocol ParamsIntentHandling: NSObjectProtocol {

    @available(*, renamed: "handle(intent:)")
    @objc(handleParams:completion:)
    func handle(intent: ParamsIntent, completion: @escaping (ParamsIntentResponse) -> Swift.Void)
    
    /*!
     @abstract Handling method - Execute the task represented by the ParamsIntent that's passed in
     @discussion Called to actually execute the intent. The app must return a response for this intent.

     @param  intent The input intent
     @param  completion The response handling block takes a ParamsIntentResponse containing the details of the result of having executed the intent

     @see  ParamsIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(handleParams:completion:)
    func handle(intent: ParamsIntent) async -> ParamsIntentResponse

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
    func resolvePDecimal(for intent: ParamsIntent, with completion: @escaping (ParamsPDecimalResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDecimalForParams:withCompletion:)
    func resolvePDecimal(for intent: ParamsIntent) async -> ParamsPDecimalResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDecimalMulti(for:)")
    @objc(resolvePDecimalMultiForParams:withCompletion:)
    func resolvePDecimalMulti(for intent: ParamsIntent, with completion: @escaping ([ParamsPDecimalMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDecimalMultiForParams:withCompletion:)
    func resolvePDecimalMulti(for intent: ParamsIntent) async -> [ParamsPDecimalMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePInteger(for:)")
    @objc(resolvePIntegerForParams:withCompletion:)
    func resolvePInteger(for intent: ParamsIntent, with completion: @escaping (ParamsPIntegerResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePIntegerForParams:withCompletion:)
    func resolvePInteger(for intent: ParamsIntent) async -> ParamsPIntegerResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePIntegerMulti(for:)")
    @objc(resolvePIntegerMultiForParams:withCompletion:)
    func resolvePIntegerMulti(for intent: ParamsIntent, with completion: @escaping ([ParamsPIntegerMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePIntegerMultiForParams:withCompletion:)
    func resolvePIntegerMulti(for intent: ParamsIntent) async -> [ParamsPIntegerMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBoolean(for:)")
    @objc(resolvePBooleanForParams:withCompletion:)
    func resolvePBoolean(for intent: ParamsIntent, with completion: @escaping (INBooleanResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBooleanForParams:withCompletion:)
    func resolvePBoolean(for intent: ParamsIntent) async -> INBooleanResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBooleanMulti(for:)")
    @objc(resolvePBooleanMultiForParams:withCompletion:)
    func resolvePBooleanMulti(for intent: ParamsIntent, with completion: @escaping ([INBooleanResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBooleanMultiForParams:withCompletion:)
    func resolvePBooleanMulti(for intent: ParamsIntent) async -> [INBooleanResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDouble(for:)")
    @objc(resolvePDoubleForParams:withCompletion:)
    func resolvePDouble(for intent: ParamsIntent, with completion: @escaping (INDoubleResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDoubleForParams:withCompletion:)
    func resolvePDouble(for intent: ParamsIntent) async -> INDoubleResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDoubleMulti(for:)")
    @objc(resolvePDoubleMultiForParams:withCompletion:)
    func resolvePDoubleMulti(for intent: ParamsIntent, with completion: @escaping ([INDoubleResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDoubleMultiForParams:withCompletion:)
    func resolvePDoubleMulti(for intent: ParamsIntent) async -> [INDoubleResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePInt32(for:)")
    @objc(resolvePInt32ForParams:withCompletion:)
    func resolvePInt32(for intent: ParamsIntent, with completion: @escaping (INIntegerResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePInt32ForParams:withCompletion:)
    func resolvePInt32(for intent: ParamsIntent) async -> INIntegerResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePInt32Multi(for:)")
    @objc(resolvePInt32MultiForParams:withCompletion:)
    func resolvePInt32Multi(for intent: ParamsIntent, with completion: @escaping ([INIntegerResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePInt32MultiForParams:withCompletion:)
    func resolvePInt32Multi(for intent: ParamsIntent) async -> [INIntegerResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePInt64(for:)")
    @objc(resolvePInt64ForParams:withCompletion:)
    func resolvePInt64(for intent: ParamsIntent, with completion: @escaping (INIntegerResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePInt64ForParams:withCompletion:)
    func resolvePInt64(for intent: ParamsIntent) async -> INIntegerResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePInt64Multi(for:)")
    @objc(resolvePInt64MultiForParams:withCompletion:)
    func resolvePInt64Multi(for intent: ParamsIntent, with completion: @escaping ([INIntegerResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePInt64MultiForParams:withCompletion:)
    func resolvePInt64Multi(for intent: ParamsIntent) async -> [INIntegerResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBool(for:)")
    @objc(resolvePBoolForParams:withCompletion:)
    func resolvePBool(for intent: ParamsIntent, with completion: @escaping (INBooleanResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBoolForParams:withCompletion:)
    func resolvePBool(for intent: ParamsIntent) async -> INBooleanResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBoolMulti(for:)")
    @objc(resolvePBoolMultiForParams:withCompletion:)
    func resolvePBoolMulti(for intent: ParamsIntent, with completion: @escaping ([INBooleanResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBoolMultiForParams:withCompletion:)
    func resolvePBoolMulti(for intent: ParamsIntent) async -> [INBooleanResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePString(for:)")
    @objc(resolvePStringForParams:withCompletion:)
    func resolvePString(for intent: ParamsIntent, with completion: @escaping (INStringResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePStringForParams:withCompletion:)
    func resolvePString(for intent: ParamsIntent) async -> INStringResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePStringMulti(for:)")
    @objc(resolvePStringMultiForParams:withCompletion:)
    func resolvePStringMulti(for intent: ParamsIntent, with completion: @escaping ([INStringResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePStringMultiForParams:withCompletion:)
    func resolvePStringMulti(for intent: ParamsIntent) async -> [INStringResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDictionary(for:)")
    @objc(resolvePDictionaryForParams:withCompletion:)
    func resolvePDictionary(for intent: ParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDictionaryForParams:withCompletion:)
    func resolvePDictionary(for intent: ParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDictionaryMulti(for:)")
    @objc(resolvePDictionaryMultiForParams:withCompletion:)
    func resolvePDictionaryMulti(for intent: ParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDictionaryMultiForParams:withCompletion:)
    func resolvePDictionaryMulti(for intent: ParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePData(for:)")
    @objc(resolvePDataForParams:withCompletion:)
    func resolvePData(for intent: ParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDataForParams:withCompletion:)
    func resolvePData(for intent: ParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDataMulti(for:)")
    @objc(resolvePDataMultiForParams:withCompletion:)
    func resolvePDataMulti(for intent: ParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDataMultiForParams:withCompletion:)
    func resolvePDataMulti(for intent: ParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePFile(for:)")
    @objc(resolvePFileForParams:withCompletion:)
    func resolvePFile(for intent: ParamsIntent, with completion: @escaping (INFileResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePFileForParams:withCompletion:)
    func resolvePFile(for intent: ParamsIntent) async -> INFileResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePFileMulti(for:)")
    @objc(resolvePFileMultiForParams:withCompletion:)
    func resolvePFileMulti(for intent: ParamsIntent, with completion: @escaping ([INFileResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePFileMultiForParams:withCompletion:)
    func resolvePFileMulti(for intent: ParamsIntent) async -> [INFileResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDate(for:)")
    @objc(resolvePDateForParams:withCompletion:)
    func resolvePDate(for intent: ParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateForParams:withCompletion:)
    func resolvePDate(for intent: ParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDateMulti(for:)")
    @objc(resolvePDateMultiForParams:withCompletion:)
    func resolvePDateMulti(for intent: ParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateMultiForParams:withCompletion:)
    func resolvePDateMulti(for intent: ParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDateComponents(for:)")
    @objc(resolvePDateComponentsForParams:withCompletion:)
    func resolvePDateComponents(for intent: ParamsIntent, with completion: @escaping (INDateComponentsResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateComponentsForParams:withCompletion:)
    func resolvePDateComponents(for intent: ParamsIntent) async -> INDateComponentsResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDateComponentsMulti(for:)")
    @objc(resolvePDateComponentsMultiForParams:withCompletion:)
    func resolvePDateComponentsMulti(for intent: ParamsIntent, with completion: @escaping ([INDateComponentsResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateComponentsMultiForParams:withCompletion:)
    func resolvePDateComponentsMulti(for intent: ParamsIntent) async -> [INDateComponentsResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePTimeInterval(for:)")
    @objc(resolvePTimeIntervalForParams:withCompletion:)
    func resolvePTimeInterval(for intent: ParamsIntent, with completion: @escaping (INTimeIntervalResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePTimeIntervalForParams:withCompletion:)
    func resolvePTimeInterval(for intent: ParamsIntent) async -> INTimeIntervalResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePTimeIntervalMulti(for:)")
    @objc(resolvePTimeIntervalMultiForParams:withCompletion:)
    func resolvePTimeIntervalMulti(for intent: ParamsIntent, with completion: @escaping ([INTimeIntervalResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePTimeIntervalMultiForParams:withCompletion:)
    func resolvePTimeIntervalMulti(for intent: ParamsIntent) async -> [INTimeIntervalResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDistance(for:)")
    @objc(resolvePDistanceForParams:withCompletion:)
    func resolvePDistance(for intent: ParamsIntent, with completion: @escaping (ParamsPDistanceResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDistanceForParams:withCompletion:)
    func resolvePDistance(for intent: ParamsIntent) async -> ParamsPDistanceResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDistanceMulti(for:)")
    @objc(resolvePDistanceMultiForParams:withCompletion:)
    func resolvePDistanceMulti(for intent: ParamsIntent, with completion: @escaping ([ParamsPDistanceMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDistanceMultiForParams:withCompletion:)
    func resolvePDistanceMulti(for intent: ParamsIntent) async -> [ParamsPDistanceMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePTemperature(for:)")
    @objc(resolvePTemperatureForParams:withCompletion:)
    func resolvePTemperature(for intent: ParamsIntent, with completion: @escaping (ParamsPTemperatureResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePTemperatureForParams:withCompletion:)
    func resolvePTemperature(for intent: ParamsIntent) async -> ParamsPTemperatureResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePTemperatureMulti(for:)")
    @objc(resolvePTemperatureMultiForParams:withCompletion:)
    func resolvePTemperatureMulti(for intent: ParamsIntent, with completion: @escaping ([ParamsPTemperatureMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePTemperatureMultiForParams:withCompletion:)
    func resolvePTemperatureMulti(for intent: ParamsIntent) async -> [ParamsPTemperatureMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePMass(for:)")
    @objc(resolvePMassForParams:withCompletion:)
    func resolvePMass(for intent: ParamsIntent, with completion: @escaping (ParamsPMassResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePMassForParams:withCompletion:)
    func resolvePMass(for intent: ParamsIntent) async -> ParamsPMassResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePMassMulti(for:)")
    @objc(resolvePMassMultiForParams:withCompletion:)
    func resolvePMassMulti(for intent: ParamsIntent, with completion: @escaping ([ParamsPMassMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePMassMultiForParams:withCompletion:)
    func resolvePMassMulti(for intent: ParamsIntent) async -> [ParamsPMassMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePVolume(for:)")
    @objc(resolvePVolumeForParams:withCompletion:)
    func resolvePVolume(for intent: ParamsIntent, with completion: @escaping (ParamsPVolumeResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePVolumeForParams:withCompletion:)
    func resolvePVolume(for intent: ParamsIntent) async -> ParamsPVolumeResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePVolumeMulti(for:)")
    @objc(resolvePVolumeMultiForParams:withCompletion:)
    func resolvePVolumeMulti(for intent: ParamsIntent, with completion: @escaping ([ParamsPVolumeMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePVolumeMultiForParams:withCompletion:)
    func resolvePVolumeMulti(for intent: ParamsIntent) async -> [ParamsPVolumeMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSpeed(for:)")
    @objc(resolvePSpeedForParams:withCompletion:)
    func resolvePSpeed(for intent: ParamsIntent, with completion: @escaping (ParamsPSpeedResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSpeedForParams:withCompletion:)
    func resolvePSpeed(for intent: ParamsIntent) async -> ParamsPSpeedResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSpeedMulti(for:)")
    @objc(resolvePSpeedMultiForParams:withCompletion:)
    func resolvePSpeedMulti(for intent: ParamsIntent, with completion: @escaping ([ParamsPSpeedMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSpeedMultiForParams:withCompletion:)
    func resolvePSpeedMulti(for intent: ParamsIntent) async -> [ParamsPSpeedMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePEnergy(for:)")
    @objc(resolvePEnergyForParams:withCompletion:)
    func resolvePEnergy(for intent: ParamsIntent, with completion: @escaping (ParamsPEnergyResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePEnergyForParams:withCompletion:)
    func resolvePEnergy(for intent: ParamsIntent) async -> ParamsPEnergyResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePEnergyMulti(for:)")
    @objc(resolvePEnergyMultiForParams:withCompletion:)
    func resolvePEnergyMulti(for intent: ParamsIntent, with completion: @escaping ([ParamsPEnergyMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePEnergyMultiForParams:withCompletion:)
    func resolvePEnergyMulti(for intent: ParamsIntent) async -> [ParamsPEnergyMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDecimalNumber(for:)")
    @objc(resolvePDecimalNumberForParams:withCompletion:)
    func resolvePDecimalNumber(for intent: ParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDecimalNumberForParams:withCompletion:)
    func resolvePDecimalNumber(for intent: ParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDecimalNumberMulti(for:)")
    @objc(resolvePDecimalNumberMultiForParams:withCompletion:)
    func resolvePDecimalNumberMulti(for intent: ParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDecimalNumberMultiForParams:withCompletion:)
    func resolvePDecimalNumberMulti(for intent: ParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePURL(for:)")
    @objc(resolvePURLForParams:withCompletion:)
    func resolvePURL(for intent: ParamsIntent, with completion: @escaping (INURLResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePURLForParams:withCompletion:)
    func resolvePURL(for intent: ParamsIntent) async -> INURLResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePURLMulti(for:)")
    @objc(resolvePURLMultiForParams:withCompletion:)
    func resolvePURLMulti(for intent: ParamsIntent, with completion: @escaping ([INURLResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePURLMultiForParams:withCompletion:)
    func resolvePURLMulti(for intent: ParamsIntent) async -> [INURLResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePUUID(for:)")
    @objc(resolvePUUIDForParams:withCompletion:)
    func resolvePUUID(for intent: ParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePUUIDForParams:withCompletion:)
    func resolvePUUID(for intent: ParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePUUIDMulti(for:)")
    @objc(resolvePUUIDMultiForParams:withCompletion:)
    func resolvePUUIDMulti(for intent: ParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePUUIDMultiForParams:withCompletion:)
    func resolvePUUIDMulti(for intent: ParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePUserActivity(for:)")
    @objc(resolvePUserActivityForParams:withCompletion:)
    func resolvePUserActivity(for intent: ParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePUserActivityForParams:withCompletion:)
    func resolvePUserActivity(for intent: ParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePUserActivityMulti(for:)")
    @objc(resolvePUserActivityMultiForParams:withCompletion:)
    func resolvePUserActivityMulti(for intent: ParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePUserActivityMultiForParams:withCompletion:)
    func resolvePUserActivityMulti(for intent: ParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePRange(for:)")
    @objc(resolvePRangeForParams:withCompletion:)
    func resolvePRange(for intent: ParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePRangeForParams:withCompletion:)
    func resolvePRange(for intent: ParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePRangeMulti(for:)")
    @objc(resolvePRangeMultiForParams:withCompletion:)
    func resolvePRangeMulti(for intent: ParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePRangeMultiForParams:withCompletion:)
    func resolvePRangeMulti(for intent: ParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPlacemark(for:)")
    @objc(resolvePPlacemarkForParams:withCompletion:)
    func resolvePPlacemark(for intent: ParamsIntent, with completion: @escaping (INPlacemarkResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPlacemarkForParams:withCompletion:)
    func resolvePPlacemark(for intent: ParamsIntent) async -> INPlacemarkResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPlacemarkMulti(for:)")
    @objc(resolvePPlacemarkMultiForParams:withCompletion:)
    func resolvePPlacemarkMulti(for intent: ParamsIntent, with completion: @escaping ([INPlacemarkResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPlacemarkMultiForParams:withCompletion:)
    func resolvePPlacemarkMulti(for intent: ParamsIntent) async -> [INPlacemarkResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePLocation(for:)")
    @objc(resolvePLocationForParams:withCompletion:)
    func resolvePLocation(for intent: ParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePLocationForParams:withCompletion:)
    func resolvePLocation(for intent: ParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePLocationMulti(for:)")
    @objc(resolvePLocationMultiForParams:withCompletion:)
    func resolvePLocationMulti(for intent: ParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePLocationMultiForParams:withCompletion:)
    func resolvePLocationMulti(for intent: ParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPerson(for:)")
    @objc(resolvePPersonForParams:withCompletion:)
    func resolvePPerson(for intent: ParamsIntent, with completion: @escaping (INPersonResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPersonForParams:withCompletion:)
    func resolvePPerson(for intent: ParamsIntent) async -> INPersonResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPersonMulti(for:)")
    @objc(resolvePPersonMultiForParams:withCompletion:)
    func resolvePPersonMulti(for intent: ParamsIntent, with completion: @escaping ([INPersonResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPersonMultiForParams:withCompletion:)
    func resolvePPersonMulti(for intent: ParamsIntent) async -> [INPersonResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSpeakableString(for:)")
    @objc(resolvePSpeakableStringForParams:withCompletion:)
    func resolvePSpeakableString(for intent: ParamsIntent, with completion: @escaping (INSpeakableStringResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSpeakableStringForParams:withCompletion:)
    func resolvePSpeakableString(for intent: ParamsIntent) async -> INSpeakableStringResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSpeakableStringMulti(for:)")
    @objc(resolvePSpeakableStringMultiForParams:withCompletion:)
    func resolvePSpeakableStringMulti(for intent: ParamsIntent, with completion: @escaping ([INSpeakableStringResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSpeakableStringMultiForParams:withCompletion:)
    func resolvePSpeakableStringMulti(for intent: ParamsIntent) async -> [INSpeakableStringResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDateComponentsRange(for:)")
    @objc(resolvePDateComponentsRangeForParams:withCompletion:)
    func resolvePDateComponentsRange(for intent: ParamsIntent, with completion: @escaping (INDateComponentsRangeResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateComponentsRangeForParams:withCompletion:)
    func resolvePDateComponentsRange(for intent: ParamsIntent) async -> INDateComponentsRangeResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDateComponentsRangeMulti(for:)")
    @objc(resolvePDateComponentsRangeMultiForParams:withCompletion:)
    func resolvePDateComponentsRangeMulti(for intent: ParamsIntent, with completion: @escaping ([INDateComponentsRangeResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDateComponentsRangeMultiForParams:withCompletion:)
    func resolvePDateComponentsRangeMulti(for intent: ParamsIntent) async -> [INDateComponentsRangeResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePImage(for:)")
    @objc(resolvePImageForParams:withCompletion:)
    func resolvePImage(for intent: ParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePImageForParams:withCompletion:)
    func resolvePImage(for intent: ParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePImageMulti(for:)")
    @objc(resolvePImageMultiForParams:withCompletion:)
    func resolvePImageMulti(for intent: ParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePImageMultiForParams:withCompletion:)
    func resolvePImageMulti(for intent: ParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePConditionalOperator(for:)")
    @objc(resolvePConditionalOperatorForParams:withCompletion:)
    func resolvePConditionalOperator(for intent: ParamsIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePConditionalOperatorForParams:withCompletion:)
    func resolvePConditionalOperator(for intent: ParamsIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePConditionalOperatorMulti(for:)")
    @objc(resolvePConditionalOperatorMultiForParams:withCompletion:)
    func resolvePConditionalOperatorMulti(for intent: ParamsIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePConditionalOperatorMultiForParams:withCompletion:)
    func resolvePConditionalOperatorMulti(for intent: ParamsIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePCurrencyAmount(for:)")
    @objc(resolvePCurrencyAmountForParams:withCompletion:)
    func resolvePCurrencyAmount(for intent: ParamsIntent, with completion: @escaping (ParamsPCurrencyAmountResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePCurrencyAmountForParams:withCompletion:)
    func resolvePCurrencyAmount(for intent: ParamsIntent) async -> ParamsPCurrencyAmountResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePCurrencyAmountMulti(for:)")
    @objc(resolvePCurrencyAmountMultiForParams:withCompletion:)
    func resolvePCurrencyAmountMulti(for intent: ParamsIntent, with completion: @escaping ([ParamsPCurrencyAmountMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePCurrencyAmountMultiForParams:withCompletion:)
    func resolvePCurrencyAmountMulti(for intent: ParamsIntent) async -> [ParamsPCurrencyAmountMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPaymentMethod(for:)")
    @objc(resolvePPaymentMethodForParams:withCompletion:)
    func resolvePPaymentMethod(for intent: ParamsIntent, with completion: @escaping (INPaymentMethodResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPaymentMethodForParams:withCompletion:)
    func resolvePPaymentMethod(for intent: ParamsIntent) async -> INPaymentMethodResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPaymentMethodMulti(for:)")
    @objc(resolvePPaymentMethodMultiForParams:withCompletion:)
    func resolvePPaymentMethodMulti(for intent: ParamsIntent, with completion: @escaping ([INPaymentMethodResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPaymentMethodMultiForParams:withCompletion:)
    func resolvePPaymentMethodMulti(for intent: ParamsIntent) async -> [INPaymentMethodResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePFloat(for:)")
    @objc(resolvePFloatForParams:withCompletion:)
    func resolvePFloat(for intent: ParamsIntent, with completion: @escaping (INStringResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePFloatForParams:withCompletion:)
    func resolvePFloat(for intent: ParamsIntent) async -> INStringResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePFloatMulti(for:)")
    @objc(resolvePFloatMultiForParams:withCompletion:)
    func resolvePFloatMulti(for intent: ParamsIntent, with completion: @escaping ([INStringResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePFloatMultiForParams:withCompletion:)
    func resolvePFloatMulti(for intent: ParamsIntent) async -> [INStringResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDuration(for:)")
    @objc(resolvePDurationForParams:withCompletion:)
    func resolvePDuration(for intent: ParamsIntent, with completion: @escaping (INStringResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDurationForParams:withCompletion:)
    func resolvePDuration(for intent: ParamsIntent) async -> INStringResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDurationMulti(for:)")
    @objc(resolvePDurationMultiForParams:withCompletion:)
    func resolvePDurationMulti(for intent: ParamsIntent, with completion: @escaping ([INStringResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDurationMultiForParams:withCompletion:)
    func resolvePDurationMulti(for intent: ParamsIntent) async -> [INStringResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePEnum(for:)")
    @objc(resolvePEnumForParams:withCompletion:)
    func resolvePEnum(for intent: ParamsIntent, with completion: @escaping (ModeResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePEnumForParams:withCompletion:)
    func resolvePEnum(for intent: ParamsIntent) async -> ModeResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePEnumMulti(for:)")
    @objc(resolvePEnumMultiForParams:withCompletion:)
    func resolvePEnumMulti(for intent: ParamsIntent, with completion: @escaping ([ModeResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePEnumMultiForParams:withCompletion:)
    func resolvePEnumMulti(for intent: ParamsIntent) async -> [ModeResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePObject(for:)")
    @objc(resolvePObjectForParams:withCompletion:)
    func resolvePObject(for intent: ParamsIntent, with completion: @escaping (ThingResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePObjectForParams:withCompletion:)
    func resolvePObject(for intent: ParamsIntent) async -> ThingResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePObjectMulti(for:)")
    @objc(resolvePObjectMultiForParams:withCompletion:)
    func resolvePObjectMulti(for intent: ParamsIntent, with completion: @escaping ([ThingResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePObjectMultiForParams:withCompletion:)
    func resolvePObjectMulti(for intent: ParamsIntent) async -> [ThingResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBare(for:)")
    @objc(resolvePBareForParams:withCompletion:)
    func resolvePBare(for intent: ParamsIntent, with completion: @escaping (INObjectResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBareForParams:withCompletion:)
    func resolvePBare(for intent: ParamsIntent) async -> INObjectResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBareMulti(for:)")
    @objc(resolvePBareMultiForParams:withCompletion:)
    func resolvePBareMulti(for intent: ParamsIntent, with completion: @escaping ([INObjectResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBareMultiForParams:withCompletion:)
    func resolvePBareMulti(for intent: ParamsIntent) async -> [INObjectResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSysItem(for:)")
    @objc(resolvePSysItemForParams:withCompletion:)
    func resolvePSysItem(for intent: ParamsIntent, with completion: @escaping (INMediaItemResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSysItemForParams:withCompletion:)
    func resolvePSysItem(for intent: ParamsIntent) async -> INMediaItemResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSysItemMulti(for:)")
    @objc(resolvePSysItemMultiForParams:withCompletion:)
    func resolvePSysItemMulti(for intent: ParamsIntent, with completion: @escaping ([INMediaItemResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSysItemMultiForParams:withCompletion:)
    func resolvePSysItemMulti(for intent: ParamsIntent) async -> [INMediaItemResolutionResult]

    /*!
     @abstract Dynamic options methods - provide options for the parameter at runtime
     @discussion Called to query dynamic options for the parameter and this intent in its current form.

     @param  intent The input intent
     @param  completion The response block contains options for the parameter
     */
    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPaymentMethodOptionsCollection(for:)")
    @objc(providePPaymentMethodOptionsCollectionForParams:withCompletion:)
    func providePPaymentMethodOptionsCollection(for intent: ParamsIntent, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPaymentMethodOptionsCollectionForParams:withCompletion:)
    func providePPaymentMethodOptionsCollection(for intent: ParamsIntent) async throws -> INObjectCollection<INPaymentMethod>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPaymentMethodMultiOptionsCollection(for:)")
    @objc(providePPaymentMethodMultiOptionsCollectionForParams:withCompletion:)
    func providePPaymentMethodMultiOptionsCollection(for intent: ParamsIntent, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPaymentMethodMultiOptionsCollectionForParams:withCompletion:)
    func providePPaymentMethodMultiOptionsCollection(for intent: ParamsIntent) async throws -> INObjectCollection<INPaymentMethod>

    @available(*, renamed: "confirm(intent:)")
    @objc(confirmParams:completion:)
    optional func confirm(intent: ParamsIntent, completion: @escaping (ParamsIntentResponse) -> Swift.Void)

    /*!
     @abstract Confirmation method - Validate that this intent is ready for the next step (i.e. handling)
     @discussion Called prior to asking the app to handle the intent. The app should return a response object that contains additional information about the intent, which may be relevant for the system to show the user prior to handling. If unimplemented, the system will assume the intent is valid, and will assume there is no additional information relevant to this intent.

     @param  intent The input intent
     @param  completion The response block contains a ParamsIntentResponse containing additional details about the intent that may be relevant for the system to show the user prior to handling.

     @see ParamsIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(confirmParams:completion:)
    optional func confirm(intent: ParamsIntent) async -> ParamsIntentResponse

    /*!
     @abstract Default values for parameters with dynamic options
     @discussion Called to query the parameter default value.
     */
    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPaymentMethodForParams:)
    optional func defaultPPaymentMethod(for intent: ParamsIntent) -> INPaymentMethod?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPaymentMethodMultiForParams:)
    optional func defaultPPaymentMethodMulti(for intent: ParamsIntent) -> [INPaymentMethod]?

    /*!
     @abstract Deprecated dynamic options methods.
     */
    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPaymentMethodOptionsForParams:withCompletion:)
    optional func providePPaymentMethodOptions(for intent: ParamsIntent, with completion: @escaping ([INPaymentMethod]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPaymentMethodMultiOptionsForParams:withCompletion:)
    optional func providePPaymentMethodMultiOptions(for intent: ParamsIntent, with completion: @escaping ([INPaymentMethod]?, Error?) -> Swift.Void)

}

/*!
 @abstract Constants indicating the state of the response.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc public enum ParamsIntentResponseCode: Int {
    case unspecified = 0
    case ready
    case continueInApp
    case inProgress
    case success
    case failure
    case failureRequiringAppLaunch
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(ParamsIntentResponse)
public class ParamsIntentResponse: INIntentResponse {

    /*!
     @abstract The response code indicating your success or failure in confirming or handling the intent.
     */
    @objc public fileprivate(set) var code: ParamsIntentResponseCode = .unspecified

    /*!
     @abstract Initializes the response object with the specified code and user activity object.
     @discussion The app extension has the option of capturing its private state as an NSUserActivity and returning it as the 'currentActivity'. If the app is launched, an NSUserActivity will be passed in with the private state. The NSUserActivity may also be used to query the app's UI extension (if provided) for a view controller representing the current intent handling state. In the case of app launch, the NSUserActivity will have its activityType set to the name of the intent. This intent object will also be available in the NSUserActivity.interaction property.

     @param  code The response code indicating your success or failure in confirming or handling the intent.
     @param  userActivity The user activity object to use when launching your app. Provide an object if you want to add information that is specific to your app. If you specify nil, the system automatically creates a user activity object for you, sets its type to the class name of the intent being handled, and fills it with an INInteraction object containing the intent and your response.
     */
    @objc(initWithCode:userActivity:)
    public convenience init(code: ParamsIntentResponseCode, userActivity: NSUserActivity?) {
        self.init()
        self.code = code
        self.userActivity = userActivity
    }

}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPDecimalUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPDecimalResolutionResult)
public class ParamsPDecimalResolutionResult: INDoubleResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPDecimalUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPDecimalMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPDecimalMultiResolutionResult)
public class ParamsPDecimalMultiResolutionResult: INDoubleResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPDecimalMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPIntegerUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPIntegerResolutionResult)
public class ParamsPIntegerResolutionResult: INIntegerResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPIntegerUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPIntegerMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPIntegerMultiResolutionResult)
public class ParamsPIntegerMultiResolutionResult: INIntegerResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPIntegerMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPDistanceUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPDistanceResolutionResult)
public class ParamsPDistanceResolutionResult: INLengthResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPDistanceUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPDistanceMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPDistanceMultiResolutionResult)
public class ParamsPDistanceMultiResolutionResult: INLengthResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPDistanceMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPTemperatureUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPTemperatureResolutionResult)
public class ParamsPTemperatureResolutionResult: INTemperatureResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPTemperatureUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPTemperatureMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPTemperatureMultiResolutionResult)
public class ParamsPTemperatureMultiResolutionResult: INTemperatureResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPTemperatureMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPMassUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPMassResolutionResult)
public class ParamsPMassResolutionResult: INMassResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPMassUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPMassMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPMassMultiResolutionResult)
public class ParamsPMassMultiResolutionResult: INMassResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPMassMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPVolumeUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPVolumeResolutionResult)
public class ParamsPVolumeResolutionResult: INVolumeResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPVolumeUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPVolumeMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPVolumeMultiResolutionResult)
public class ParamsPVolumeMultiResolutionResult: INVolumeResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPVolumeMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPSpeedUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPSpeedResolutionResult)
public class ParamsPSpeedResolutionResult: INSpeedResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPSpeedUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPSpeedMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPSpeedMultiResolutionResult)
public class ParamsPSpeedMultiResolutionResult: INSpeedResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPSpeedMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPEnergyUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPEnergyResolutionResult)
public class ParamsPEnergyResolutionResult: INEnergyResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPEnergyUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPEnergyMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPEnergyMultiResolutionResult)
public class ParamsPEnergyMultiResolutionResult: INEnergyResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPEnergyMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPCurrencyAmountUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPCurrencyAmountResolutionResult)
public class ParamsPCurrencyAmountResolutionResult: INCurrencyAmountResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPCurrencyAmountUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum ParamsPCurrencyAmountMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(ParamsPCurrencyAmountMultiResolutionResult)
public class ParamsPCurrencyAmountMultiResolutionResult: INCurrencyAmountResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: ParamsPCurrencyAmountMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

#endif
