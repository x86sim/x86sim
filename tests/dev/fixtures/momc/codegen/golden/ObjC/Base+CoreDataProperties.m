//
//  Base+CoreDataProperties.m
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

#import "Base+CoreDataProperties.h"

@implementation Base (CoreDataProperties)

+ (NSFetchRequest<Base *> *)fetchRequest {
	return [NSFetchRequest fetchRequestWithEntityName:@"Base"];
}

@dynamic i16;
@dynamic i32;
@dynamic i64;
@dynamic dbl;
@dynamic flt;
@dynamic b;
@dynamic date;
@dynamic dec;
@dynamic decS;
@dynamic uuidS;
@dynamic uriS;
@dynamic strS;
@dynamic binS;
@dynamic tfS;

@end
