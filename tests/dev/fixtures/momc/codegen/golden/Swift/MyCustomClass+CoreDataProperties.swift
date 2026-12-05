//
//  MyCustomClass+CoreDataProperties.swift
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias MyCustomClassCoreDataPropertiesSet = NSSet

extension MyCustomClass {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<MyCustomClass> {
        return NSFetchRequest<MyCustomClass>(entityName: "Custom")
    }

    @NSManaged nonisolated public var v: Int32

}
