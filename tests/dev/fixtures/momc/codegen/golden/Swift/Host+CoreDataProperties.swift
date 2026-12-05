//
//  Host+CoreDataProperties.swift
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias HostCoreDataPropertiesSet = NSSet

extension Host {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Host> {
        return NSFetchRequest<Host>(entityName: "Host")
    }

    @NSManaged nonisolated public var s: String?
    @NSManaged nonisolated public var sReq: String?
    @NSManaged nonisolated public var i16: Int16
    @NSManaged nonisolated public var i16o: Int16
    @NSManaged nonisolated public var i16n: NSNumber?
    @NSManaged nonisolated public var i32: Int32
    @NSManaged nonisolated public var i32n: NSNumber?
    @NSManaged nonisolated public var i64: Int64
    @NSManaged nonisolated public var i64n: Int64
    @NSManaged nonisolated public var dec: NSDecimalNumber?
    @NSManaged nonisolated public var dbl: Double
    @NSManaged nonisolated public var dbln: NSNumber?
    @NSManaged nonisolated public var flt: Float
    @NSManaged nonisolated public var fltn: NSNumber?
    @NSManaged nonisolated public var b: Bool
    @NSManaged nonisolated public var bn: NSNumber?
    @NSManaged nonisolated public var date: Date?
    @NSManaged nonisolated public var dateS: TimeInterval
    @NSManaged nonisolated public var bin: Data?
    @NSManaged nonisolated public var uuid: UUID?
    @NSManaged nonisolated public var uri: URL?
    @NSManaged nonisolated public var tf: NSObject?
    @NSManaged nonisolated public var tfc: NSArray?
    @NSManaged nonisolated public var tfs: [String]?
    @NSManaged nonisolated public var tfp: NSDictionary<NSString *, id>?
    @NSManaged nonisolated public var tr: String?
    @NSManaged nonisolated public var apps: NSSet?
    @NSManaged nonisolated public var ordered: NSOrderedSet?
    @NSManaged nonisolated public var best: App?
    @NSManaged nonisolated public var reqOne: MyCustomClass?
    @NSManaged nonisolated public var customs: NSSet?

}

// MARK: Generated accessors for apps
extension Host {

    @objc(addAppsObject:)
    @NSManaged nonisolated public func addToApps(_ value: App)

    @objc(removeAppsObject:)
    @NSManaged nonisolated public func removeFromApps(_ value: App)

    @objc(addApps:)
    @NSManaged nonisolated public func addToApps(_ values: NSSet)

    @objc(removeApps:)
    @NSManaged nonisolated public func removeFromApps(_ values: NSSet)

}

// MARK: Generated accessors for ordered
extension Host {

    @objc(insertObject:inOrderedAtIndex:)
    @NSManaged nonisolated public func insertIntoOrdered(_ value: App, at idx: Int)

    @objc(removeObjectFromOrderedAtIndex:)
    @NSManaged nonisolated public func removeFromOrdered(at idx: Int)

    @objc(insertOrdered:atIndexes:)
    @NSManaged nonisolated public func insertIntoOrdered(_ values: [App], at indexes: NSIndexSet)

    @objc(removeOrderedAtIndexes:)
    @NSManaged nonisolated public func removeFromOrdered(at indexes: NSIndexSet)

    @objc(replaceObjectInOrderedAtIndex:withObject:)
    @NSManaged nonisolated public func replaceOrdered(at idx: Int, with value: App)

    @objc(replaceOrderedAtIndexes:withOrdered:)
    @NSManaged nonisolated public func replaceOrdered(at indexes: NSIndexSet, with values: [App])

    @objc(addOrderedObject:)
    @NSManaged nonisolated public func addToOrdered(_ value: App)

    @objc(removeOrderedObject:)
    @NSManaged nonisolated public func removeFromOrdered(_ value: App)

    @objc(addOrdered:)
    @NSManaged nonisolated public func addToOrdered(_ values: NSOrderedSet)

    @objc(removeOrdered:)
    @NSManaged nonisolated public func removeFromOrdered(_ values: NSOrderedSet)

}

// MARK: Generated accessors for customs
extension Host {

    @objc(addCustomsObject:)
    @NSManaged nonisolated public func addToCustoms(_ value: MyCustomClass)

    @objc(removeCustomsObject:)
    @NSManaged nonisolated public func removeFromCustoms(_ value: MyCustomClass)

    @objc(addCustoms:)
    @NSManaged nonisolated public func addToCustoms(_ values: NSSet)

    @objc(removeCustoms:)
    @NSManaged nonisolated public func removeFromCustoms(_ values: NSSet)

}
