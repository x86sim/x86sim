//
//  SubThing+CoreDataProperties.m
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

#import "SubThing+CoreDataProperties.h"

@implementation SubThing (CoreDataProperties)

+ (NSFetchRequest<SubThing *> *)fetchRequest {
	return [NSFetchRequest fetchRequestWithEntityName:@"Sub"];
}

@dynamic w;
@dynamic kids;

@end
