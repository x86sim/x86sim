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
    @available(*, renamed: "providePSOptions(for:searchTerm:)")
    @objc(providePSOptionsForProbe:searchTerm:withCompletion:)
    func providePSOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSString>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePSOptionsForProbe:searchTerm:withCompletion:)
    func providePSOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSString>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePSMultiOptions(for:searchTerm:)")
    @objc(providePSMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePSMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSString>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePSMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePSMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSString>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePIOptions(for:searchTerm:)")
    @objc(providePIOptionsForProbe:searchTerm:withCompletion:)
    func providePIOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePIOptionsForProbe:searchTerm:withCompletion:)
    func providePIOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePIMultiOptions(for:searchTerm:)")
    @objc(providePIMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePIMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePIMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePIMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePOOptions(for:searchTerm:)")
    @objc(providePOOptionsForProbe:searchTerm:withCompletion:)
    func providePOOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Thing>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePOOptionsForProbe:searchTerm:withCompletion:)
    func providePOOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Thing>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePOMultiOptions(for:searchTerm:)")
    @objc(providePOMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePOMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Thing>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePOMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePOMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Thing>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePBOptions(for:searchTerm:)")
    @objc(providePBOptionsForProbe:searchTerm:withCompletion:)
    func providePBOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INObject>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePBOptionsForProbe:searchTerm:withCompletion:)
    func providePBOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INObject>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePBMultiOptions(for:searchTerm:)")
    @objc(providePBMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePBMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INObject>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePBMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePBMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INObject>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePEOptions(for:searchTerm:)")
    @objc(providePEOptionsForProbe:searchTerm:withCompletion:)
    func providePEOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePEOptionsForProbe:searchTerm:withCompletion:)
    func providePEOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePEMultiOptions(for:searchTerm:)")
    @objc(providePEMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePEMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Int>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePEMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePEMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Int>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPOptions(for:searchTerm:)")
    @objc(providePPOptionsForProbe:searchTerm:withCompletion:)
    func providePPOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INPerson>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPOptionsForProbe:searchTerm:withCompletion:)
    func providePPOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INPerson>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPMultiOptions(for:searchTerm:)")
    @objc(providePPMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePPMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INPerson>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePPMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INPerson>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePCOptions(for:searchTerm:)")
    @objc(providePCOptionsForProbe:searchTerm:withCompletion:)
    func providePCOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INCurrencyAmount>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePCOptionsForProbe:searchTerm:withCompletion:)
    func providePCOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INCurrencyAmount>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePCMultiOptions(for:searchTerm:)")
    @objc(providePCMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePCMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INCurrencyAmount>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePCMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePCMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INCurrencyAmount>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePLOptions(for:searchTerm:)")
    @objc(providePLOptionsForProbe:searchTerm:withCompletion:)
    func providePLOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<CLPlacemark>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePLOptionsForProbe:searchTerm:withCompletion:)
    func providePLOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<CLPlacemark>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePLMultiOptions(for:searchTerm:)")
    @objc(providePLMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePLMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<CLPlacemark>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePLMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePLMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<CLPlacemark>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDOptions(for:searchTerm:)")
    @objc(providePDOptionsForProbe:searchTerm:withCompletion:)
    func providePDOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Date>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDOptionsForProbe:searchTerm:withCompletion:)
    func providePDOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Date>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDMultiOptions(for:searchTerm:)")
    @objc(providePDMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePDMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<Date>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePDMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<Date>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePUOptions(for:searchTerm:)")
    @objc(providePUOptionsForProbe:searchTerm:withCompletion:)
    func providePUOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSURL>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePUOptionsForProbe:searchTerm:withCompletion:)
    func providePUOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSURL>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePUMultiOptions(for:searchTerm:)")
    @objc(providePUMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePUMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSURL>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePUMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePUMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSURL>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePFOptions(for:searchTerm:)")
    @objc(providePFOptionsForProbe:searchTerm:withCompletion:)
    func providePFOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INFile>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePFOptionsForProbe:searchTerm:withCompletion:)
    func providePFOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INFile>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePFMultiOptions(for:searchTerm:)")
    @objc(providePFMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePFMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INFile>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePFMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePFMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INFile>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPayOptions(for:searchTerm:)")
    @objc(providePPayOptionsForProbe:searchTerm:withCompletion:)
    func providePPayOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPayOptionsForProbe:searchTerm:withCompletion:)
    func providePPayOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INPaymentMethod>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePPayMultiOptions(for:searchTerm:)")
    @objc(providePPayMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePPayMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<INPaymentMethod>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePPayMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePPayMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<INPaymentMethod>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDistOptions(for:searchTerm:)")
    @objc(providePDistOptionsForProbe:searchTerm:withCompletion:)
    func providePDistOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSMeasurement>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDistOptionsForProbe:searchTerm:withCompletion:)
    func providePDistOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSMeasurement>

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @available(*, renamed: "providePDistMultiOptions(for:searchTerm:)")
    @objc(providePDistMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePDistMultiOptions(for intent: ProbeIntent, searchTerm: String?, with completion: @escaping (INObjectCollection<NSMeasurement>?, Error?) -> Swift.Void)

    @available(iOS 14.0, macOS 11.0, watchOS 7.0, *)
    @objc(providePDistMultiOptionsForProbe:searchTerm:withCompletion:)
    func providePDistMultiOptions(for intent: ProbeIntent, searchTerm: String?) async throws -> INObjectCollection<NSMeasurement>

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
