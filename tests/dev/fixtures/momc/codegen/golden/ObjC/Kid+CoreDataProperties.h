//
//  Kid+CoreDataProperties.h
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

#import "Kid+CoreDataClass.h"


NS_ASSUME_NONNULL_BEGIN

@interface Kid (CoreDataProperties)

+ (NSFetchRequest<Kid *> *)fetchRequest;

@property (nullable, nonatomic, retain) NSManagedObject *noCls;
@property (nullable, nonatomic, retain) NSSet<Dotted *> *dotted;
@property (nullable, nonatomic, retain) NSSet<Kid *> *xURL;
@property (nullable, nonatomic, retain) NSOrderedSet<Kid *> *_under;

@end

@interface Kid (CoreDataGeneratedAccessors)

- (void)addDottedObject:(Dotted *)value;
- (void)removeDottedObject:(Dotted *)value;
- (void)addDotted:(NSSet<Dotted *> *)values;
- (void)removeDotted:(NSSet<Dotted *> *)values;

- (void)addXURLObject:(Kid *)value;
- (void)removeXURLObject:(Kid *)value;
- (void)addXURL:(NSSet<Kid *> *)values;
- (void)removeXURL:(NSSet<Kid *> *)values;

- (void)insertObject:(Kid *)value in_underAtIndex:(NSUInteger)idx;
- (void)removeObjectFrom_underAtIndex:(NSUInteger)idx;
- (void)insert_under:(NSArray<Kid *> *)value atIndexes:(NSIndexSet *)indexes;
- (void)remove_underAtIndexes:(NSIndexSet *)indexes;
- (void)replaceObjectIn_underAtIndex:(NSUInteger)idx withObject:(Kid *)value;
- (void)replace_underAtIndexes:(NSIndexSet *)indexes with_under:(NSArray<Kid *> *)values;
- (void)add_underObject:(Kid *)value;
- (void)remove_underObject:(Kid *)value;
- (void)add_under:(NSOrderedSet<Kid *> *)values;
- (void)remove_under:(NSOrderedSet<Kid *> *)values;

@end

NS_ASSUME_NONNULL_END
