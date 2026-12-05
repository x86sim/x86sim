//
// Thing.swift
//
// This file was automatically generated and should not be edited.
//

#if canImport(Intents)

import Intents
import CoreLocation

@available(iOS 12.0, macOS 11.0, watchOS 5.0, *) @available(tvOS, unavailable)
@objc(Thing)
public class Thing: INObject {

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDecimal: NSNumber?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDecimalMulti: [Double]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pInteger: NSNumber?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pIntegerMulti: [Int]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pBoolean: NSNumber?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pBooleanMulti: [NSNumber]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDouble: Double

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDoubleMulti: [Double]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pInt32: Int

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pInt32Multi: [Int]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pInt64: Integer

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pInt64Multi: [Integer]

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pBool: Bool

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pBoolMulti: [NSNumber]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pString: String?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pStringMulti: [String]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDictionary: Dictionary?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDictionaryMulti: [Dictionary]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pData: Data?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDataMulti: [Data]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pFile: INFile?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pFileMulti: [INFile]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDate: Date?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDateMulti: [Date]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pDateComponents: DateComponents?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pDateComponentsMulti: [DateComponents]?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pTimeInterval: NSNumber?

    @available(iOS 13.0, macOS 10.16, watchOS 6.0, *)
    @NSManaged public var pTimeIntervalMulti: [NSNumber]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDistance: Measurement<UnitLength>?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDistanceMulti: [Measurement<UnitLength>]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pTemperature: Measurement<UnitTemperature>?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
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

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDecimalNumber: Decimal?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDecimalNumberMulti: [Decimal]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pURL: URL?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pURLMulti: [URL]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pUUID: UUID?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pUUIDMulti: [UUID]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pUserActivity: UserActivity?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pUserActivityMulti: [UserActivity]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pRange: Range

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pRangeMulti: [NSValue *]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pPlacemark: CLPlacemark?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pPlacemarkMulti: [CLPlacemark]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pLocation: CLLocation?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pLocationMulti: [CLLocation]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pPerson: INPerson?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pPersonMulti: [INPerson]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pSpeakableString: INSpeakableString?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pSpeakableStringMulti: [INSpeakableString]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDateComponentsRange: INDateComponentsRange?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDateComponentsRangeMulti: [INDateComponentsRange]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pImage: INImage?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pImageMulti: [INImage]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pConditionalOperator: INConditionalOperator

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pConditionalOperatorMulti: [NSNumber *]

    @available(iOS 12.0, macOS 12.0, watchOS 5.0, *)
    @NSManaged public var pCurrencyAmount: INCurrencyAmount?

    @available(iOS 12.0, macOS 12.0, watchOS 5.0, *)
    @NSManaged public var pCurrencyAmountMulti: [INCurrencyAmount]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pPaymentMethod: INPaymentMethod?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pPaymentMethodMulti: [INPaymentMethod]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pFloat: String?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pFloatMulti: [String]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDuration: String?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pDurationMulti: [String]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pEnum: Mode

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pEnumMulti: [Int]

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pObject: Thing?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pObjectMulti: [Thing]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pBare: INObject?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pBareMulti: [INObject]?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pSysItem: INMediaItem?

    @available(iOS 13.0, macOS 11.0, watchOS 6.0, *)
    @NSManaged public var pSysItemMulti: [INMediaItem]?

    override public class var supportsSecureCoding: Bool { true }

}

@available(iOS 13.0, macOS 11.0, watchOS 6.0, *) @available(tvOS, unavailable)
@objc(ThingResolutionResult)
public class ThingResolutionResult: INObjectResolutionResult {

    // This resolution result is for when the app extension wants to tell Siri to proceed, with a given Thing. The resolvedValue can be different than the original Thing. This allows app extensions to apply business logic constraints.
    // Use notRequired() to continue with a 'nil' value.
    @objc(successWithResolvedThing:)
    public class func success(with resolvedObject: Thing) -> Self {
        return super.success(with: resolvedObject)
    }

    // This resolution result is to ask Siri to disambiguate between the provided Thing.
    @objc(disambiguationWithThingsToDisambiguate:)
    public class func disambiguation(with objectsToDisambiguate: [Thing]) -> Self {
        return super.disambiguation(with: objectsToDisambiguate)
    }

    // This resolution result is to ask Siri to confirm if this is the value with which the user wants to continue.
    @objc(confirmationRequiredWithThingToConfirm:)
    public class func confirmationRequired(with objectToConfirm: Thing?) -> Self {
        return super.confirmationRequired(with: objectToConfirm)
    }

    @available(*, unavailable)
    override public class func success(with resolvedObject: INObject) -> Self {
        fatalError()
    }

    @available(*, unavailable)
    override public class func disambiguation(with objectsToDisambiguate: [INObject]) -> Self {
        fatalError()
    }

    @available(*, unavailable)
    override public class func confirmationRequired(with objectToConfirm: INObject?) -> Self {
        fatalError()
    }

}

#endif
