//
//  MyCustomClass+CoreDataProperties.m
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

#import "MyCustomClass+CoreDataProperties.h"

@implementation MyCustomClass (CoreDataProperties)

+ (NSFetchRequest<MyCustomClass *> *)fetchRequest {
	return [NSFetchRequest fetchRequestWithEntityName:@"Custom"];
}

@dynamic v;

@end
