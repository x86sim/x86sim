//
//  lower+CoreDataProperties.swift
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData
import Mod2

public typealias lowerCoreDataPropertiesSet = NSSet

extension lower {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<lower> {
        return NSFetchRequest<lower>(entityName: "lower")
    }

    @NSManaged nonisolated public var up: CatDot?
    @NSManaged nonisolated public var zeds: NSSet?

}

// MARK: Generated accessors for zeds
extension lower {

    @objc(addZedsObject:)
    @NSManaged nonisolated public func addToZeds(_ value: Base)

    @objc(removeZedsObject:)
    @NSManaged nonisolated public func removeFromZeds(_ value: Base)

    @objc(addZeds:)
    @NSManaged nonisolated public func addToZeds(_ values: NSSet)

    @objc(removeZeds:)
    @NSManaged nonisolated public func removeFromZeds(_ values: NSSet)

}
