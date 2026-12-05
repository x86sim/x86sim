//
//  A+CoreDataProperties.h
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

#import "A+CoreDataClass.h"


NS_ASSUME_NONNULL_BEGIN

@interface A (CoreDataProperties)

+ (NSFetchRequest<A *> *)fetchRequest NS_SWIFT_NAME(fetchRequest());

@property (nullable, nonatomic, retain) T *t;
@property (nullable, nonatomic, retain) Z *z;
@property (nullable, nonatomic, retain) Y *y;
@property (nullable, nonatomic, retain) NSSet<Y *> *y2;
@property (nullable, nonatomic, retain) Own *own;
@property (nullable, nonatomic, retain) Dot *dot;

@end

@interface A (CoreDataGeneratedAccessors)

- (void)addY2Object:(Y *)value;
- (void)removeY2Object:(Y *)value;
- (void)addY2:(NSSet<Y *> *)values;
- (void)removeY2:(NSSet<Y *> *)values;

@end

NS_ASSUME_NONNULL_END
