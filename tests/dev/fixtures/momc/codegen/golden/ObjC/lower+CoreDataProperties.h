//
//  lower+CoreDataProperties.h
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

#import "lower+CoreDataClass.h"


NS_ASSUME_NONNULL_BEGIN

@interface lower (CoreDataProperties)

+ (NSFetchRequest<lower *> *)fetchRequest NS_SWIFT_NAME(fetchRequest());

@property (nullable, nonatomic, retain) CatDot *up;
@property (nullable, nonatomic, retain) NSSet<Base *> *zeds;

@end

@interface lower (CoreDataGeneratedAccessors)

- (void)addZedsObject:(Base *)value;
- (void)removeZedsObject:(Base *)value;
- (void)addZeds:(NSSet<Base *> *)values;
- (void)removeZeds:(NSSet<Base *> *)values;

@end

NS_ASSUME_NONNULL_END
