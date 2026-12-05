//
//  Base+CoreDataProperties.swift
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias BaseCoreDataPropertiesSet = NSSet

extension Base {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Base> {
        return NSFetchRequest<Base>(entityName: "Base")
    }

    @NSManaged nonisolated public var i16: Int16
    @NSManaged nonisolated public var i32: Int32
    @NSManaged nonisolated public var i64: Int64
    @NSManaged nonisolated public var dbl: Double
    @NSManaged nonisolated public var flt: Float
    @NSManaged nonisolated public var b: Bool
    @NSManaged nonisolated public var date: Date?
    @NSManaged nonisolated public var dec: NSDecimalNumber?
    @NSManaged nonisolated public var decS: NSDecimalNumber?
    @NSManaged nonisolated public var uuidS: UUID?
    @NSManaged nonisolated public var uriS: URL?
    @NSManaged nonisolated public var strS: String?
    @NSManaged nonisolated public var binS: Data?
    @NSManaged nonisolated public var tfS: NSObject?

}
