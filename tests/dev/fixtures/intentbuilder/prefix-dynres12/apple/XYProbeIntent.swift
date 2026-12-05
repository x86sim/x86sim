//
// XYProbeIntent.swift
//
// This file was automatically generated and should not be edited.
//

#if canImport(Intents)

import Intents
import CoreLocation

@available(iOS, introduced: 12.0, deprecated: 12.0, message: "XYProbeMode is deprecated. Please use XYMode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "XYMode")
@available(watchOS, introduced: 5.0, deprecated: 5.0, message: "XYProbeMode is deprecated. Please use XYMode instead. You can update this by tapping the warning icon next to this enum in the Intent Definition file", renamed: "XYMode")
@objc public enum XYProbeMode: Int {
    case `unknown` = 0
    case `fast` = 1
    case `slow` = 5
    case `default` = 0
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(XYProbeIntent)
public class XYProbeIntent: INIntent {

    @NSManaged public var pS: String?
    @NSManaged public var pSMulti: [String]?
    @NSManaged public var pI: NSNumber?
    @NSManaged public var pIMulti: [Int]?
    @NSManaged public var pO: XYThing?
    @NSManaged public var pOMulti: [XYThing]?
    @NSManaged public var pB: INObject?
    @NSManaged public var pBMulti: [INObject]?
    @NSManaged public var pE: XYProbeMode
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
 @abstract Protocol to declare support for handling a XYProbeIntent. By implementing this protocol, a class can provide logic for resolving, confirming and handling the intent.
 @discussion The minimum requirement for an implementing class is that it should be able to handle the intent. The confirmation method is optional. The handling method is always called last, after confirming the intent.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(XYProbeIntentHandling)
public protocol XYProbeIntentHandling: NSObjectProtocol {

    @available(*, renamed: "handle(intent:)")
    @objc(handleProbe:completion:)
    func handle(intent: XYProbeIntent, completion: @escaping (XYProbeIntentResponse) -> Swift.Void)
    
    /*!
     @abstract Handling method - Execute the task represented by the XYProbeIntent that's passed in
     @discussion Called to actually execute the intent. The app must return a response for this intent.

     @param  intent The input intent
     @param  completion The response handling block takes a XYProbeIntentResponse containing the details of the result of having executed the intent

     @see  XYProbeIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(handleProbe:completion:)
    func handle(intent: XYProbeIntent) async -> XYProbeIntentResponse

    /*!
     @abstract Resolution methods - Determine if this intent is ready for the next step (confirmation)
     @discussion Called to make sure the app extension is capable of handling this intent in its current form. This method is for validating if the intent needs any further fleshing out.

     @param  intent The input intent
     @param  completion The response block contains an INIntentResolutionResult for the parameter being resolved

     @see INIntentResolutionResult
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePS(for:)")
    @objc(resolvePSForProbe:withCompletion:)
    func resolvePS(for intent: XYProbeIntent, with completion: @escaping (INStringResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSForProbe:withCompletion:)
    func resolvePS(for intent: XYProbeIntent) async -> INStringResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePSMulti(for:)")
    @objc(resolvePSMultiForProbe:withCompletion:)
    func resolvePSMulti(for intent: XYProbeIntent, with completion: @escaping ([INStringResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePSMultiForProbe:withCompletion:)
    func resolvePSMulti(for intent: XYProbeIntent) async -> [INStringResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePI(for:)")
    @objc(resolvePIForProbe:withCompletion:)
    func resolvePI(for intent: XYProbeIntent, with completion: @escaping (XYProbePIResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePIForProbe:withCompletion:)
    func resolvePI(for intent: XYProbeIntent) async -> XYProbePIResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePIMulti(for:)")
    @objc(resolvePIMultiForProbe:withCompletion:)
    func resolvePIMulti(for intent: XYProbeIntent, with completion: @escaping ([XYProbePIMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePIMultiForProbe:withCompletion:)
    func resolvePIMulti(for intent: XYProbeIntent) async -> [XYProbePIMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePO(for:)")
    @objc(resolvePOForProbe:withCompletion:)
    func resolvePO(for intent: XYProbeIntent, with completion: @escaping (XYThingResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePOForProbe:withCompletion:)
    func resolvePO(for intent: XYProbeIntent) async -> XYThingResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePOMulti(for:)")
    @objc(resolvePOMultiForProbe:withCompletion:)
    func resolvePOMulti(for intent: XYProbeIntent, with completion: @escaping ([XYThingResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePOMultiForProbe:withCompletion:)
    func resolvePOMulti(for intent: XYProbeIntent) async -> [XYThingResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePB(for:)")
    @objc(resolvePBForProbe:withCompletion:)
    func resolvePB(for intent: XYProbeIntent, with completion: @escaping (INObjectResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBForProbe:withCompletion:)
    func resolvePB(for intent: XYProbeIntent) async -> INObjectResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePBMulti(for:)")
    @objc(resolvePBMultiForProbe:withCompletion:)
    func resolvePBMulti(for intent: XYProbeIntent, with completion: @escaping ([INObjectResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePBMultiForProbe:withCompletion:)
    func resolvePBMulti(for intent: XYProbeIntent) async -> [INObjectResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePE(for:)")
    @objc(resolvePEForProbe:withCompletion:)
    func resolvePE(for intent: XYProbeIntent, with completion: @escaping (XYModeResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePEForProbe:withCompletion:)
    func resolvePE(for intent: XYProbeIntent) async -> XYModeResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePEMulti(for:)")
    @objc(resolvePEMultiForProbe:withCompletion:)
    func resolvePEMulti(for intent: XYProbeIntent, with completion: @escaping ([XYModeResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePEMultiForProbe:withCompletion:)
    func resolvePEMulti(for intent: XYProbeIntent) async -> [XYModeResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePP(for:)")
    @objc(resolvePPForProbe:withCompletion:)
    func resolvePP(for intent: XYProbeIntent, with completion: @escaping (INPersonResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPForProbe:withCompletion:)
    func resolvePP(for intent: XYProbeIntent) async -> INPersonResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPMulti(for:)")
    @objc(resolvePPMultiForProbe:withCompletion:)
    func resolvePPMulti(for intent: XYProbeIntent, with completion: @escaping ([INPersonResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPMultiForProbe:withCompletion:)
    func resolvePPMulti(for intent: XYProbeIntent) async -> [INPersonResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePC(for:)")
    @objc(resolvePCForProbe:withCompletion:)
    func resolvePC(for intent: XYProbeIntent, with completion: @escaping (XYProbePCResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePCForProbe:withCompletion:)
    func resolvePC(for intent: XYProbeIntent) async -> XYProbePCResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePCMulti(for:)")
    @objc(resolvePCMultiForProbe:withCompletion:)
    func resolvePCMulti(for intent: XYProbeIntent, with completion: @escaping ([XYProbePCMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePCMultiForProbe:withCompletion:)
    func resolvePCMulti(for intent: XYProbeIntent) async -> [XYProbePCMultiResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePL(for:)")
    @objc(resolvePLForProbe:withCompletion:)
    func resolvePL(for intent: XYProbeIntent, with completion: @escaping (INPlacemarkResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePLForProbe:withCompletion:)
    func resolvePL(for intent: XYProbeIntent) async -> INPlacemarkResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePLMulti(for:)")
    @objc(resolvePLMultiForProbe:withCompletion:)
    func resolvePLMulti(for intent: XYProbeIntent, with completion: @escaping ([INPlacemarkResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePLMultiForProbe:withCompletion:)
    func resolvePLMulti(for intent: XYProbeIntent) async -> [INPlacemarkResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePD(for:)")
    @objc(resolvePDForProbe:withCompletion:)
    func resolvePD(for intent: XYProbeIntent, with completion: @escaping ((null)) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDForProbe:withCompletion:)
    func resolvePD(for intent: XYProbeIntent) async -> (null)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDMulti(for:)")
    @objc(resolvePDMultiForProbe:withCompletion:)
    func resolvePDMulti(for intent: XYProbeIntent, with completion: @escaping ([(null)]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDMultiForProbe:withCompletion:)
    func resolvePDMulti(for intent: XYProbeIntent) async -> [(null)]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePU(for:)")
    @objc(resolvePUForProbe:withCompletion:)
    func resolvePU(for intent: XYProbeIntent, with completion: @escaping (INURLResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePUForProbe:withCompletion:)
    func resolvePU(for intent: XYProbeIntent) async -> INURLResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePUMulti(for:)")
    @objc(resolvePUMultiForProbe:withCompletion:)
    func resolvePUMulti(for intent: XYProbeIntent, with completion: @escaping ([INURLResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePUMultiForProbe:withCompletion:)
    func resolvePUMulti(for intent: XYProbeIntent) async -> [INURLResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePF(for:)")
    @objc(resolvePFForProbe:withCompletion:)
    func resolvePF(for intent: XYProbeIntent, with completion: @escaping (INFileResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePFForProbe:withCompletion:)
    func resolvePF(for intent: XYProbeIntent) async -> INFileResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePFMulti(for:)")
    @objc(resolvePFMultiForProbe:withCompletion:)
    func resolvePFMulti(for intent: XYProbeIntent, with completion: @escaping ([INFileResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePFMultiForProbe:withCompletion:)
    func resolvePFMulti(for intent: XYProbeIntent) async -> [INFileResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPay(for:)")
    @objc(resolvePPayForProbe:withCompletion:)
    func resolvePPay(for intent: XYProbeIntent, with completion: @escaping (INPaymentMethodResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPayForProbe:withCompletion:)
    func resolvePPay(for intent: XYProbeIntent) async -> INPaymentMethodResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePPayMulti(for:)")
    @objc(resolvePPayMultiForProbe:withCompletion:)
    func resolvePPayMulti(for intent: XYProbeIntent, with completion: @escaping ([INPaymentMethodResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePPayMultiForProbe:withCompletion:)
    func resolvePPayMulti(for intent: XYProbeIntent) async -> [INPaymentMethodResolutionResult]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDist(for:)")
    @objc(resolvePDistForProbe:withCompletion:)
    func resolvePDist(for intent: XYProbeIntent, with completion: @escaping (XYProbePDistResolutionResult) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDistForProbe:withCompletion:)
    func resolvePDist(for intent: XYProbeIntent) async -> XYProbePDistResolutionResult

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @available(*, renamed: "resolvePDistMulti(for:)")
    @objc(resolvePDistMultiForProbe:withCompletion:)
    func resolvePDistMulti(for intent: XYProbeIntent, with completion: @escaping ([XYProbePDistMultiResolutionResult]) -> Swift.Void)

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(resolvePDistMultiForProbe:withCompletion:)
    func resolvePDistMulti(for intent: XYProbeIntent) async -> [XYProbePDistMultiResolutionResult]

    /*!
     @abstract Dynamic options methods - provide options for the parameter at runtime
     @discussion Called to query dynamic options for the parameter and this intent in its current form.

     @param  intent The input intent
     @param  completion The response block contains options for the parameter
     */
    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePSOptionsCollection(for:)")
    @objc(providePSOptionsCollectionForProbe:withCompletion:)
    func providePSOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<NSString>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePSOptionsCollectionForProbe:withCompletion:)
    func providePSOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<NSString>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePSMultiOptionsCollection(for:)")
    @objc(providePSMultiOptionsCollectionForProbe:withCompletion:)
    func providePSMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<NSString>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePSMultiOptionsCollectionForProbe:withCompletion:)
    func providePSMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<NSString>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePIOptionsCollection(for:)")
    @objc(providePIOptionsCollectionForProbe:withCompletion:)
    func providePIOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePIOptionsCollectionForProbe:withCompletion:)
    func providePIOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePIMultiOptionsCollection(for:)")
    @objc(providePIMultiOptionsCollectionForProbe:withCompletion:)
    func providePIMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePIMultiOptionsCollectionForProbe:withCompletion:)
    func providePIMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePOOptionsCollection(for:)")
    @objc(providePOOptionsCollectionForProbe:withCompletion:)
    func providePOOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<XYThing>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePOOptionsCollectionForProbe:withCompletion:)
    func providePOOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<XYThing>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePOMultiOptionsCollection(for:)")
    @objc(providePOMultiOptionsCollectionForProbe:withCompletion:)
    func providePOMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<XYThing>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePOMultiOptionsCollectionForProbe:withCompletion:)
    func providePOMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<XYThing>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePBOptionsCollection(for:)")
    @objc(providePBOptionsCollectionForProbe:withCompletion:)
    func providePBOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<INObject>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePBOptionsCollectionForProbe:withCompletion:)
    func providePBOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<INObject>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePBMultiOptionsCollection(for:)")
    @objc(providePBMultiOptionsCollectionForProbe:withCompletion:)
    func providePBMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<INObject>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePBMultiOptionsCollectionForProbe:withCompletion:)
    func providePBMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<INObject>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePEOptionsCollection(for:)")
    @objc(providePEOptionsCollectionForProbe:withCompletion:)
    func providePEOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePEOptionsCollectionForProbe:withCompletion:)
    func providePEOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePEMultiOptionsCollection(for:)")
    @objc(providePEMultiOptionsCollectionForProbe:withCompletion:)
    func providePEMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePEMultiOptionsCollectionForProbe:withCompletion:)
    func providePEMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPOptionsCollection(for:)")
    @objc(providePPOptionsCollectionForProbe:withCompletion:)
    func providePPOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<INPerson>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPOptionsCollectionForProbe:withCompletion:)
    func providePPOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<INPerson>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPMultiOptionsCollection(for:)")
    @objc(providePPMultiOptionsCollectionForProbe:withCompletion:)
    func providePPMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<INPerson>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPMultiOptionsCollectionForProbe:withCompletion:)
    func providePPMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<INPerson>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePCOptionsCollection(for:)")
    @objc(providePCOptionsCollectionForProbe:withCompletion:)
    func providePCOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<INCurrencyAmount>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePCOptionsCollectionForProbe:withCompletion:)
    func providePCOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<INCurrencyAmount>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePCMultiOptionsCollection(for:)")
    @objc(providePCMultiOptionsCollectionForProbe:withCompletion:)
    func providePCMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<INCurrencyAmount>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePCMultiOptionsCollectionForProbe:withCompletion:)
    func providePCMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<INCurrencyAmount>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePLOptionsCollection(for:)")
    @objc(providePLOptionsCollectionForProbe:withCompletion:)
    func providePLOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<CLPlacemark>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePLOptionsCollectionForProbe:withCompletion:)
    func providePLOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<CLPlacemark>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePLMultiOptionsCollection(for:)")
    @objc(providePLMultiOptionsCollectionForProbe:withCompletion:)
    func providePLMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<CLPlacemark>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePLMultiOptionsCollectionForProbe:withCompletion:)
    func providePLMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<CLPlacemark>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDOptionsCollection(for:)")
    @objc(providePDOptionsCollectionForProbe:withCompletion:)
    func providePDOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<Date>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDOptionsCollectionForProbe:withCompletion:)
    func providePDOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<Date>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDMultiOptionsCollection(for:)")
    @objc(providePDMultiOptionsCollectionForProbe:withCompletion:)
    func providePDMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<Date>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDMultiOptionsCollectionForProbe:withCompletion:)
    func providePDMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<Date>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePUOptionsCollection(for:)")
    @objc(providePUOptionsCollectionForProbe:withCompletion:)
    func providePUOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<NSURL>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePUOptionsCollectionForProbe:withCompletion:)
    func providePUOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<NSURL>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePUMultiOptionsCollection(for:)")
    @objc(providePUMultiOptionsCollectionForProbe:withCompletion:)
    func providePUMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<NSURL>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePUMultiOptionsCollectionForProbe:withCompletion:)
    func providePUMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<NSURL>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePFOptionsCollection(for:)")
    @objc(providePFOptionsCollectionForProbe:withCompletion:)
    func providePFOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<INFile>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePFOptionsCollectionForProbe:withCompletion:)
    func providePFOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<INFile>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePFMultiOptionsCollection(for:)")
    @objc(providePFMultiOptionsCollectionForProbe:withCompletion:)
    func providePFMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<INFile>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePFMultiOptionsCollectionForProbe:withCompletion:)
    func providePFMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<INFile>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPayOptionsCollection(for:)")
    @objc(providePPayOptionsCollectionForProbe:withCompletion:)
    func providePPayOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPayOptionsCollectionForProbe:withCompletion:)
    func providePPayOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<INPaymentMethod>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPayMultiOptionsCollection(for:)")
    @objc(providePPayMultiOptionsCollectionForProbe:withCompletion:)
    func providePPayMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPayMultiOptionsCollectionForProbe:withCompletion:)
    func providePPayMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<INPaymentMethod>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDistOptionsCollection(for:)")
    @objc(providePDistOptionsCollectionForProbe:withCompletion:)
    func providePDistOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<NSMeasurement>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDistOptionsCollectionForProbe:withCompletion:)
    func providePDistOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<NSMeasurement>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDistMultiOptionsCollection(for:)")
    @objc(providePDistMultiOptionsCollectionForProbe:withCompletion:)
    func providePDistMultiOptionsCollection(for intent: XYProbeIntent, with completion: @escaping (INObjectCollection<NSMeasurement>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDistMultiOptionsCollectionForProbe:withCompletion:)
    func providePDistMultiOptionsCollection(for intent: XYProbeIntent) async throws -> INObjectCollection<NSMeasurement>

    @available(*, renamed: "confirm(intent:)")
    @objc(confirmProbe:completion:)
    optional func confirm(intent: XYProbeIntent, completion: @escaping (XYProbeIntentResponse) -> Swift.Void)

    /*!
     @abstract Confirmation method - Validate that this intent is ready for the next step (i.e. handling)
     @discussion Called prior to asking the app to handle the intent. The app should return a response object that contains additional information about the intent, which may be relevant for the system to show the user prior to handling. If unimplemented, the system will assume the intent is valid, and will assume there is no additional information relevant to this intent.

     @param  intent The input intent
     @param  completion The response block contains a XYProbeIntentResponse containing additional details about the intent that may be relevant for the system to show the user prior to handling.

     @see XYProbeIntentResponse
     */
    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @objc(confirmProbe:completion:)
    optional func confirm(intent: XYProbeIntent) async -> XYProbeIntentResponse

    /*!
     @abstract Default values for parameters with dynamic options
     @discussion Called to query the parameter default value.
     */
    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPSForProbe:)
    optional func defaultPS(for intent: XYProbeIntent) -> String?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPSMultiForProbe:)
    optional func defaultPSMulti(for intent: XYProbeIntent) -> [String]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPIForProbe:)
    optional func defaultPI(for intent: XYProbeIntent) -> NSNumber?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPIMultiForProbe:)
    optional func defaultPIMulti(for intent: XYProbeIntent) -> [Int]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPOForProbe:)
    optional func defaultPO(for intent: XYProbeIntent) -> XYThing?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPOMultiForProbe:)
    optional func defaultPOMulti(for intent: XYProbeIntent) -> [XYThing]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPBForProbe:)
    optional func defaultPB(for intent: XYProbeIntent) -> INObject?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPBMultiForProbe:)
    optional func defaultPBMulti(for intent: XYProbeIntent) -> [INObject]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPEForProbe:)
    optional func defaultPE(for intent: XYProbeIntent) -> XYProbeMode?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPEMultiForProbe:)
    optional func defaultPEMulti(for intent: XYProbeIntent) -> [Int]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPForProbe:)
    optional func defaultPP(for intent: XYProbeIntent) -> INPerson?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPMultiForProbe:)
    optional func defaultPPMulti(for intent: XYProbeIntent) -> [INPerson]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPCForProbe:)
    optional func defaultPC(for intent: XYProbeIntent) -> INCurrencyAmount?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPCMultiForProbe:)
    optional func defaultPCMulti(for intent: XYProbeIntent) -> [INCurrencyAmount]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPLForProbe:)
    optional func defaultPL(for intent: XYProbeIntent) -> CLPlacemark?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPLMultiForProbe:)
    optional func defaultPLMulti(for intent: XYProbeIntent) -> [CLPlacemark]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPDForProbe:)
    optional func defaultPD(for intent: XYProbeIntent) -> Date?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPDMultiForProbe:)
    optional func defaultPDMulti(for intent: XYProbeIntent) -> [Date]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPUForProbe:)
    optional func defaultPU(for intent: XYProbeIntent) -> URL?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPUMultiForProbe:)
    optional func defaultPUMulti(for intent: XYProbeIntent) -> [URL]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPFForProbe:)
    optional func defaultPF(for intent: XYProbeIntent) -> INFile?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPFMultiForProbe:)
    optional func defaultPFMulti(for intent: XYProbeIntent) -> [INFile]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPayForProbe:)
    optional func defaultPPay(for intent: XYProbeIntent) -> INPaymentMethod?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPayMultiForProbe:)
    optional func defaultPPayMulti(for intent: XYProbeIntent) -> [INPaymentMethod]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPDistForProbe:)
    optional func defaultPDist(for intent: XYProbeIntent) -> Measurement<UnitLength>?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPDistMultiForProbe:)
    optional func defaultPDistMulti(for intent: XYProbeIntent) -> [Measurement<UnitLength>]?

    /*!
     @abstract Deprecated dynamic options methods.
     */
    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePSOptionsForProbe:withCompletion:)
    optional func providePSOptions(for intent: XYProbeIntent, with completion: @escaping ([String]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePSMultiOptionsForProbe:withCompletion:)
    optional func providePSMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([String]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePIOptionsForProbe:withCompletion:)
    optional func providePIOptions(for intent: XYProbeIntent, with completion: @escaping ([Int]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePIMultiOptionsForProbe:withCompletion:)
    optional func providePIMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([Int]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePOOptionsForProbe:withCompletion:)
    optional func providePOOptions(for intent: XYProbeIntent, with completion: @escaping ([XYThing]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePOMultiOptionsForProbe:withCompletion:)
    optional func providePOMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([XYThing]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePBOptionsForProbe:withCompletion:)
    optional func providePBOptions(for intent: XYProbeIntent, with completion: @escaping ([INObject]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePBMultiOptionsForProbe:withCompletion:)
    optional func providePBMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([INObject]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePEOptionsForProbe:withCompletion:)
    optional func providePEOptions(for intent: XYProbeIntent, with completion: @escaping ([Int]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePEMultiOptionsForProbe:withCompletion:)
    optional func providePEMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([Int]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPOptionsForProbe:withCompletion:)
    optional func providePPOptions(for intent: XYProbeIntent, with completion: @escaping ([INPerson]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPMultiOptionsForProbe:withCompletion:)
    optional func providePPMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([INPerson]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePCOptionsForProbe:withCompletion:)
    optional func providePCOptions(for intent: XYProbeIntent, with completion: @escaping ([INCurrencyAmount]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePCMultiOptionsForProbe:withCompletion:)
    optional func providePCMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([INCurrencyAmount]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePLOptionsForProbe:withCompletion:)
    optional func providePLOptions(for intent: XYProbeIntent, with completion: @escaping ([CLPlacemark]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePLMultiOptionsForProbe:withCompletion:)
    optional func providePLMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([CLPlacemark]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePDOptionsForProbe:withCompletion:)
    optional func providePDOptions(for intent: XYProbeIntent, with completion: @escaping ([Date]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePDMultiOptionsForProbe:withCompletion:)
    optional func providePDMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([Date]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePUOptionsForProbe:withCompletion:)
    optional func providePUOptions(for intent: XYProbeIntent, with completion: @escaping ([URL]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePUMultiOptionsForProbe:withCompletion:)
    optional func providePUMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([URL]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePFOptionsForProbe:withCompletion:)
    optional func providePFOptions(for intent: XYProbeIntent, with completion: @escaping ([INFile]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePFMultiOptionsForProbe:withCompletion:)
    optional func providePFMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([INFile]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPayOptionsForProbe:withCompletion:)
    optional func providePPayOptions(for intent: XYProbeIntent, with completion: @escaping ([INPaymentMethod]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPayMultiOptionsForProbe:withCompletion:)
    optional func providePPayMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([INPaymentMethod]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePDistOptionsForProbe:withCompletion:)
    optional func providePDistOptions(for intent: XYProbeIntent, with completion: @escaping ([Measurement<UnitLength>]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePDistMultiOptionsForProbe:withCompletion:)
    optional func providePDistMultiOptions(for intent: XYProbeIntent, with completion: @escaping ([Measurement<UnitLength>]?, Error?) -> Swift.Void)

}

/*!
 @abstract Constants indicating the state of the response.
 */
@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc public enum XYProbeIntentResponseCode: Int {
    case unspecified = 0
    case ready
    case continueInApp
    case inProgress
    case success
    case failure
    case failureRequiringAppLaunch
}

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(XYProbeIntentResponse)
public class XYProbeIntentResponse: INIntentResponse {

    /*!
     @abstract The response code indicating your success or failure in confirming or handling the intent.
     */
    @objc public fileprivate(set) var code: XYProbeIntentResponseCode = .unspecified

    /*!
     @abstract Initializes the response object with the specified code and user activity object.
     @discussion The app extension has the option of capturing its private state as an NSUserActivity and returning it as the 'currentActivity'. If the app is launched, an NSUserActivity will be passed in with the private state. The NSUserActivity may also be used to query the app's UI extension (if provided) for a view controller representing the current intent handling state. In the case of app launch, the NSUserActivity will have its activityType set to the name of the intent. This intent object will also be available in the NSUserActivity.interaction property.

     @param  code The response code indicating your success or failure in confirming or handling the intent.
     @param  userActivity The user activity object to use when launching your app. Provide an object if you want to add information that is specific to your app. If you specify nil, the system automatically creates a user activity object for you, sets its type to the class name of the intent being handled, and fills it with an INInteraction object containing the intent and your response.
     */
    @objc(initWithCode:userActivity:)
    public convenience init(code: XYProbeIntentResponseCode, userActivity: NSUserActivity?) {
        self.init()
        self.code = code
        self.userActivity = userActivity
    }

}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum XYProbePIUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYProbePIResolutionResult)
public class XYProbePIResolutionResult: INIntegerResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: XYProbePIUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum XYProbePIMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYProbePIMultiResolutionResult)
public class XYProbePIMultiResolutionResult: INIntegerResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: XYProbePIMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum XYProbePCUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYProbePCResolutionResult)
public class XYProbePCResolutionResult: INCurrencyAmountResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: XYProbePCUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum XYProbePCMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
    case greaterThanMaximumValue
    case lessThanMinimumValue
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYProbePCMultiResolutionResult)
public class XYProbePCMultiResolutionResult: INCurrencyAmountResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: XYProbePCMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum XYProbePDistUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYProbePDistResolutionResult)
public class XYProbePDistResolutionResult: INLengthResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: XYProbePDistUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc public enum XYProbePDistMultiUnsupportedReason: Int {
    case negativeNumbersNotSupported = 1
}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
@objc(XYProbePDistMultiResolutionResult)
public class XYProbePDistMultiResolutionResult: INLengthResolutionResult {
    @objc(unsupportedForReason:)
    public class func unsupported(forReason reason: XYProbePDistMultiUnsupportedReason) -> Self {
        return __unsupported(withReason: reason.rawValue)
    }
}

#endif
