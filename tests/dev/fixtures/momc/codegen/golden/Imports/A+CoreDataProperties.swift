//
//  A+CoreDataProperties.swift
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData
import Bm
import Mymod
import Tm
import Zm

public typealias ACoreDataPropertiesSet = NSSet

extension A {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<A> {
        return NSFetchRequest<A>(entityName: "A")
    }

    @NSManaged nonisolated public var t: T?
    @NSManaged nonisolated public var z: Z?
    @NSManaged nonisolated public var y: Y?
    @NSManaged nonisolated public var y2: NSSet?
    @NSManaged nonisolated public var own: Own?
    @NSManaged nonisolated public var dot: Dot?

}

// MARK: Generated accessors for y2
extension A {

    @objc(addY2Object:)
    @NSManaged nonisolated public func addToY2(_ value: Y)

    @objc(removeY2Object:)
    @NSManaged nonisolated public func removeFromY2(_ value: Y)

    @objc(addY2:)
    @NSManaged nonisolated public func addToY2(_ values: NSSet)

    @objc(removeY2:)
    @NSManaged nonisolated public func removeFromY2(_ values: NSSet)

}
