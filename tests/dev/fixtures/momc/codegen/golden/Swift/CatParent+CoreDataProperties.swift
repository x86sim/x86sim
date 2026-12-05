//
//  CatParent+CoreDataProperties.swift
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias CatParentCoreDataPropertiesSet = NSSet

extension CatParent {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CatParent> {
        return NSFetchRequest<CatParent>(entityName: "CatParent")
    }

    @NSManaged nonisolated public var p: String?

}
