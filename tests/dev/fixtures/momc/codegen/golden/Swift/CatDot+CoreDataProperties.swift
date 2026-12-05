//
//  CatDot+CoreDataProperties.swift
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias CatDotCoreDataPropertiesSet = NSSet

extension CatDot {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CatDot> {
        return NSFetchRequest<CatDot>(entityName: "CatDot")
    }

    @NSManaged nonisolated public var c: NSString?

}
