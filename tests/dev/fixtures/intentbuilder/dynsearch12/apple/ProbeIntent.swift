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
     @param  searchTerm The search term
     @param  completion The response block contains options for the parameter
     */
    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePSOptionsCollection(for:searchTerm:)")
    @objc(providePSOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePSOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSString>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePSOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePSOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSString>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePSMultiOptionsCollection(for:searchTerm:)")
    @objc(providePSMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePSMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSString>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePSMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePSMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSString>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePIOptionsCollection(for:searchTerm:)")
    @objc(providePIOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePIOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePIOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePIOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePIMultiOptionsCollection(for:searchTerm:)")
    @objc(providePIMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePIMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePIMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePIMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePOOptionsCollection(for:searchTerm:)")
    @objc(providePOOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePOOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Thing>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePOOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePOOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Thing>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePOMultiOptionsCollection(for:searchTerm:)")
    @objc(providePOMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePOMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Thing>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePOMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePOMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Thing>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePBOptionsCollection(for:searchTerm:)")
    @objc(providePBOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePBOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INObject>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePBOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePBOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INObject>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePBMultiOptionsCollection(for:searchTerm:)")
    @objc(providePBMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePBMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INObject>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePBMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePBMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INObject>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePEOptionsCollection(for:searchTerm:)")
    @objc(providePEOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePEOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePEOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePEOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePEMultiOptionsCollection(for:searchTerm:)")
    @objc(providePEMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePEMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePEMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePEMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPOptionsCollection(for:searchTerm:)")
    @objc(providePPOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePPOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INPerson>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePPOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INPerson>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPMultiOptionsCollection(for:searchTerm:)")
    @objc(providePPMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePPMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INPerson>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePPMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INPerson>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePCOptionsCollection(for:searchTerm:)")
    @objc(providePCOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePCOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INCurrencyAmount>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePCOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePCOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INCurrencyAmount>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePCMultiOptionsCollection(for:searchTerm:)")
    @objc(providePCMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePCMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INCurrencyAmount>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePCMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePCMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INCurrencyAmount>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePLOptionsCollection(for:searchTerm:)")
    @objc(providePLOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePLOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<CLPlacemark>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePLOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePLOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<CLPlacemark>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePLMultiOptionsCollection(for:searchTerm:)")
    @objc(providePLMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePLMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<CLPlacemark>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePLMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePLMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<CLPlacemark>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDOptionsCollection(for:searchTerm:)")
    @objc(providePDOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePDOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Date>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePDOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Date>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDMultiOptionsCollection(for:searchTerm:)")
    @objc(providePDMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePDMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Date>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePDMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Date>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePUOptionsCollection(for:searchTerm:)")
    @objc(providePUOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePUOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSURL>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePUOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePUOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSURL>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePUMultiOptionsCollection(for:searchTerm:)")
    @objc(providePUMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePUMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSURL>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePUMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePUMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSURL>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePFOptionsCollection(for:searchTerm:)")
    @objc(providePFOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePFOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INFile>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePFOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePFOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INFile>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePFMultiOptionsCollection(for:searchTerm:)")
    @objc(providePFMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePFMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INFile>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePFMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePFMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INFile>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPayOptionsCollection(for:searchTerm:)")
    @objc(providePPayOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePPayOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPayOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePPayOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INPaymentMethod>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPayMultiOptionsCollection(for:searchTerm:)")
    @objc(providePPayMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePPayMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPayMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePPayMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INPaymentMethod>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDistOptionsCollection(for:searchTerm:)")
    @objc(providePDistOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePDistOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSMeasurement>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDistOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePDistOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSMeasurement>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDistMultiOptionsCollection(for:searchTerm:)")
    @objc(providePDistMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePDistMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSMeasurement>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDistMultiOptionsCollectionForProbe:searchTerm:withCompletion:)
    func providePDistMultiOptionsCollection(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSMeasurement>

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
    @objc(defaultPSForProbe:)
    optional func defaultPS(for intent: ProbeIntent) -> String?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPSMultiForProbe:)
    optional func defaultPSMulti(for intent: ProbeIntent) -> [String]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPIForProbe:)
    optional func defaultPI(for intent: ProbeIntent) -> NSNumber?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPIMultiForProbe:)
    optional func defaultPIMulti(for intent: ProbeIntent) -> [Int]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPOForProbe:)
    optional func defaultPO(for intent: ProbeIntent) -> Thing?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPOMultiForProbe:)
    optional func defaultPOMulti(for intent: ProbeIntent) -> [Thing]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPBForProbe:)
    optional func defaultPB(for intent: ProbeIntent) -> INObject?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPBMultiForProbe:)
    optional func defaultPBMulti(for intent: ProbeIntent) -> [INObject]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPEForProbe:)
    optional func defaultPE(for intent: ProbeIntent) -> ProbeMode?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPEMultiForProbe:)
    optional func defaultPEMulti(for intent: ProbeIntent) -> [Int]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPForProbe:)
    optional func defaultPP(for intent: ProbeIntent) -> INPerson?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPMultiForProbe:)
    optional func defaultPPMulti(for intent: ProbeIntent) -> [INPerson]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPCForProbe:)
    optional func defaultPC(for intent: ProbeIntent) -> INCurrencyAmount?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPCMultiForProbe:)
    optional func defaultPCMulti(for intent: ProbeIntent) -> [INCurrencyAmount]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPLForProbe:)
    optional func defaultPL(for intent: ProbeIntent) -> CLPlacemark?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPLMultiForProbe:)
    optional func defaultPLMulti(for intent: ProbeIntent) -> [CLPlacemark]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPDForProbe:)
    optional func defaultPD(for intent: ProbeIntent) -> Date?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPDMultiForProbe:)
    optional func defaultPDMulti(for intent: ProbeIntent) -> [Date]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPUForProbe:)
    optional func defaultPU(for intent: ProbeIntent) -> URL?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPUMultiForProbe:)
    optional func defaultPUMulti(for intent: ProbeIntent) -> [URL]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPFForProbe:)
    optional func defaultPF(for intent: ProbeIntent) -> INFile?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPFMultiForProbe:)
    optional func defaultPFMulti(for intent: ProbeIntent) -> [INFile]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPayForProbe:)
    optional func defaultPPay(for intent: ProbeIntent) -> INPaymentMethod?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPPayMultiForProbe:)
    optional func defaultPPayMulti(for intent: ProbeIntent) -> [INPaymentMethod]?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPDistForProbe:)
    optional func defaultPDist(for intent: ProbeIntent) -> Measurement<UnitLength>?

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(defaultPDistMultiForProbe:)
    optional func defaultPDistMulti(for intent: ProbeIntent) -> [Measurement<UnitLength>]?

    /*!
     @abstract Deprecated dynamic options methods.
     */
    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePSOptionsForProbe:withCompletion:)
    optional func providePSOptions(for intent: ProbeIntent, with completion: @escaping ([String]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePSMultiOptionsForProbe:withCompletion:)
    optional func providePSMultiOptions(for intent: ProbeIntent, with completion: @escaping ([String]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePIOptionsForProbe:withCompletion:)
    optional func providePIOptions(for intent: ProbeIntent, with completion: @escaping ([Int]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePIMultiOptionsForProbe:withCompletion:)
    optional func providePIMultiOptions(for intent: ProbeIntent, with completion: @escaping ([Int]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePOOptionsForProbe:withCompletion:)
    optional func providePOOptions(for intent: ProbeIntent, with completion: @escaping ([Thing]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePOMultiOptionsForProbe:withCompletion:)
    optional func providePOMultiOptions(for intent: ProbeIntent, with completion: @escaping ([Thing]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePBOptionsForProbe:withCompletion:)
    optional func providePBOptions(for intent: ProbeIntent, with completion: @escaping ([INObject]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePBMultiOptionsForProbe:withCompletion:)
    optional func providePBMultiOptions(for intent: ProbeIntent, with completion: @escaping ([INObject]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePEOptionsForProbe:withCompletion:)
    optional func providePEOptions(for intent: ProbeIntent, with completion: @escaping ([Int]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePEMultiOptionsForProbe:withCompletion:)
    optional func providePEMultiOptions(for intent: ProbeIntent, with completion: @escaping ([Int]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPOptionsForProbe:withCompletion:)
    optional func providePPOptions(for intent: ProbeIntent, with completion: @escaping ([INPerson]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPMultiOptionsForProbe:withCompletion:)
    optional func providePPMultiOptions(for intent: ProbeIntent, with completion: @escaping ([INPerson]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePCOptionsForProbe:withCompletion:)
    optional func providePCOptions(for intent: ProbeIntent, with completion: @escaping ([INCurrencyAmount]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePCMultiOptionsForProbe:withCompletion:)
    optional func providePCMultiOptions(for intent: ProbeIntent, with completion: @escaping ([INCurrencyAmount]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePLOptionsForProbe:withCompletion:)
    optional func providePLOptions(for intent: ProbeIntent, with completion: @escaping ([CLPlacemark]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePLMultiOptionsForProbe:withCompletion:)
    optional func providePLMultiOptions(for intent: ProbeIntent, with completion: @escaping ([CLPlacemark]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePDOptionsForProbe:withCompletion:)
    optional func providePDOptions(for intent: ProbeIntent, with completion: @escaping ([Date]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePDMultiOptionsForProbe:withCompletion:)
    optional func providePDMultiOptions(for intent: ProbeIntent, with completion: @escaping ([Date]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePUOptionsForProbe:withCompletion:)
    optional func providePUOptions(for intent: ProbeIntent, with completion: @escaping ([URL]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePUMultiOptionsForProbe:withCompletion:)
    optional func providePUMultiOptions(for intent: ProbeIntent, with completion: @escaping ([URL]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePFOptionsForProbe:withCompletion:)
    optional func providePFOptions(for intent: ProbeIntent, with completion: @escaping ([INFile]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePFMultiOptionsForProbe:withCompletion:)
    optional func providePFMultiOptions(for intent: ProbeIntent, with completion: @escaping ([INFile]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPayOptionsForProbe:withCompletion:)
    optional func providePPayOptions(for intent: ProbeIntent, with completion: @escaping ([INPaymentMethod]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePPayMultiOptionsForProbe:withCompletion:)
    optional func providePPayMultiOptions(for intent: ProbeIntent, with completion: @escaping ([INPaymentMethod]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePDistOptionsForProbe:withCompletion:)
    optional func providePDistOptions(for intent: ProbeIntent, with completion: @escaping ([Measurement<UnitLength>]?, Error?) -> Swift.Void)

    @available(iOS, introduced: 13.0, deprecated: 14.0, message: "")
    @available(watchOS, introduced: 6.0, deprecated: 7.0, message: "")
    @objc(providePDistMultiOptionsForProbe:withCompletion:)
    optional func providePDistMultiOptions(for intent: ProbeIntent, with completion: @escaping ([Measurement<UnitLength>]?, Error?) -> Swift.Void)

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
