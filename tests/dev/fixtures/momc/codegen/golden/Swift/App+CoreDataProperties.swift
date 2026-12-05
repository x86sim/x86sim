//
//  App+CoreDataProperties.swift
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias AppCoreDataPropertiesSet = NSSet

extension App {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<App> {
        return NSFetchRequest<App>(entityName: "App")
    }

    @NSManaged nonisolated public var name: String?
    @NSManaged nonisolated public var id: String?
    @NSManaged nonisolated public var host: Host?
    @NSManaged nonisolated public var orderHost: Host?

}
