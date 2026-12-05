//
//  Mod+CoreDataProperties.swift
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias ModCoreDataPropertiesSet = NSSet

extension Mod {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Mod> {
        return NSFetchRequest<Mod>(entityName: "Mod")
    }

    @NSManaged nonisolated public var z: String?

}
