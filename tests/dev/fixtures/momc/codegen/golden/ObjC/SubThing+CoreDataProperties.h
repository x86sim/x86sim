//
//  SubThing+CoreDataProperties.h
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

#import "SubThing+CoreDataClass.h"


NS_ASSUME_NONNULL_BEGIN

@interface SubThing (CoreDataProperties)

+ (NSFetchRequest<SubThing *> *)fetchRequest NS_SWIFT_NAME(fetchRequest());

@property (nullable, nonatomic, copy) NSString *w;
@property (nullable, nonatomic, retain) NSOrderedSet<Host *> *kids;

@end

@interface SubThing (CoreDataGeneratedAccessors)

- (void)insertObject:(Host *)value inKidsAtIndex:(NSUInteger)idx;
- (void)removeObjectFromKidsAtIndex:(NSUInteger)idx;
- (void)insertKids:(NSArray<Host *> *)value atIndexes:(NSIndexSet *)indexes;
- (void)removeKidsAtIndexes:(NSIndexSet *)indexes;
- (void)replaceObjectInKidsAtIndex:(NSUInteger)idx withObject:(Host *)value;
- (void)replaceKidsAtIndexes:(NSIndexSet *)indexes withKids:(NSArray<Host *> *)values;
- (void)addKidsObject:(Host *)value;
- (void)removeKidsObject:(Host *)value;
- (void)addKids:(NSOrderedSet<Host *> *)values;
- (void)removeKids:(NSOrderedSet<Host *> *)values;

@end

NS_ASSUME_NONNULL_END
