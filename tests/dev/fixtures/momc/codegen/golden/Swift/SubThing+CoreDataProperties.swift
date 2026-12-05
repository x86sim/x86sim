//
//  SubThing+CoreDataProperties.swift
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias SubThingCoreDataPropertiesSet = NSSet

extension SubThing {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<SubThing> {
        return NSFetchRequest<SubThing>(entityName: "Sub")
    }

    @NSManaged nonisolated public var w: String?
    @NSManaged nonisolated public var kids: NSOrderedSet?

}

// MARK: Generated accessors for kids
extension SubThing {

    @objc(insertObject:inKidsAtIndex:)
    @NSManaged nonisolated public func insertIntoKids(_ value: Host, at idx: Int)

    @objc(removeObjectFromKidsAtIndex:)
    @NSManaged nonisolated public func removeFromKids(at idx: Int)

    @objc(insertKids:atIndexes:)
    @NSManaged nonisolated public func insertIntoKids(_ values: [Host], at indexes: NSIndexSet)

    @objc(removeKidsAtIndexes:)
    @NSManaged nonisolated public func removeFromKids(at indexes: NSIndexSet)

    @objc(replaceObjectInKidsAtIndex:withObject:)
    @NSManaged nonisolated public func replaceKids(at idx: Int, with value: Host)

    @objc(replaceKidsAtIndexes:withKids:)
    @NSManaged nonisolated public func replaceKids(at indexes: NSIndexSet, with values: [Host])

    @objc(addKidsObject:)
    @NSManaged nonisolated public func addToKids(_ value: Host)

    @objc(removeKidsObject:)
    @NSManaged nonisolated public func removeFromKids(_ value: Host)

    @objc(addKids:)
    @NSManaged nonisolated public func addToKids(_ values: NSOrderedSet)

    @objc(removeKids:)
    @NSManaged nonisolated public func removeFromKids(_ values: NSOrderedSet)

}
