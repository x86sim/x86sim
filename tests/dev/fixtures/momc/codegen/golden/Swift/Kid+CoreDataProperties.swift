//
//  Kid+CoreDataProperties.swift
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData
import Mod

public typealias KidCoreDataPropertiesSet = NSSet

extension Kid {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Kid> {
        return NSFetchRequest<Kid>(entityName: "Kid")
    }

    @NSManaged nonisolated public var noCls: NSManagedObject?
    @NSManaged nonisolated public var dotted: NSSet?
    @NSManaged nonisolated public var xURL: NSSet?
    @NSManaged nonisolated public var _under: NSOrderedSet?

}

// MARK: Generated accessors for dotted
extension Kid {

    @objc(addDottedObject:)
    @NSManaged nonisolated public func addToDotted(_ value: Dotted)

    @objc(removeDottedObject:)
    @NSManaged nonisolated public func removeFromDotted(_ value: Dotted)

    @objc(addDotted:)
    @NSManaged nonisolated public func addToDotted(_ values: NSSet)

    @objc(removeDotted:)
    @NSManaged nonisolated public func removeFromDotted(_ values: NSSet)

}

// MARK: Generated accessors for xURL
extension Kid {

    @objc(addXURLObject:)
    @NSManaged nonisolated public func addToXURL(_ value: Kid)

    @objc(removeXURLObject:)
    @NSManaged nonisolated public func removeFromXURL(_ value: Kid)

    @objc(addXURL:)
    @NSManaged nonisolated public func addToXURL(_ values: NSSet)

    @objc(removeXURL:)
    @NSManaged nonisolated public func removeFromXURL(_ values: NSSet)

}

// MARK: Generated accessors for _under
extension Kid {

    @objc(insertObject:in_underAtIndex:)
    @NSManaged nonisolated public func insertInto_under(_ value: Kid, at idx: Int)

    @objc(removeObjectFrom_underAtIndex:)
    @NSManaged nonisolated public func removeFrom_under(at idx: Int)

    @objc(insert_under:atIndexes:)
    @NSManaged nonisolated public func insertInto_under(_ values: [Kid], at indexes: NSIndexSet)

    @objc(remove_underAtIndexes:)
    @NSManaged nonisolated public func removeFrom_under(at indexes: NSIndexSet)

    @objc(replaceObjectIn_underAtIndex:withObject:)
    @NSManaged nonisolated public func replace_under(at idx: Int, with value: Kid)

    @objc(replace_underAtIndexes:with_under:)
    @NSManaged nonisolated public func replace_under(at indexes: NSIndexSet, with values: [Kid])

    @objc(add_underObject:)
    @NSManaged nonisolated public func addTo_under(_ value: Kid)

    @objc(remove_underObject:)
    @NSManaged nonisolated public func removeFrom_under(_ value: Kid)

    @objc(add_under:)
    @NSManaged nonisolated public func addTo_under(_ values: NSOrderedSet)

    @objc(remove_under:)
    @NSManaged nonisolated public func removeFrom_under(_ values: NSOrderedSet)

}
