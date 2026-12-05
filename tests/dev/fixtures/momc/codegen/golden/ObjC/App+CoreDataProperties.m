//
//  App+CoreDataProperties.m
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

#import "App+CoreDataProperties.h"

@implementation App (CoreDataProperties)

+ (NSFetchRequest<App *> *)fetchRequest {
	return [NSFetchRequest fetchRequestWithEntityName:@"App"];
}

@dynamic name;
@dynamic id;
@dynamic host;
@dynamic orderHost;

@end
