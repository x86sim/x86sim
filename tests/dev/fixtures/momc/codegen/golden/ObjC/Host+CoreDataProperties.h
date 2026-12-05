//
//  Host+CoreDataProperties.h
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

#import "Host+CoreDataClass.h"


NS_ASSUME_NONNULL_BEGIN

@interface Host (CoreDataProperties)

+ (NSFetchRequest<Host *> *)fetchRequest;

@property (nullable, nonatomic, copy) NSString *s;
@property (nullable, nonatomic, copy) NSString *sReq;
@property (nonatomic) int16_t i16;
@property (nonatomic) int16_t i16o;
@property (nullable, nonatomic, copy) NSNumber *i16n;
@property (nonatomic) int32_t i32;
@property (nullable, nonatomic, copy) NSNumber *i32n;
@property (nonatomic) int64_t i64;
@property (nonatomic) int64_t i64n;
@property (nullable, nonatomic, copy) NSDecimalNumber *dec;
@property (nonatomic) double dbl;
@property (nullable, nonatomic, copy) NSNumber *dbln;
@property (nonatomic) float flt;
@property (nullable, nonatomic, copy) NSNumber *fltn;
@property (nonatomic) BOOL b;
@property (nullable, nonatomic, copy) NSNumber *bn;
@property (nullable, nonatomic, copy) NSDate *date;
@property (nonatomic) NSTimeInterval dateS;
@property (nullable, nonatomic, retain) NSData *bin;
@property (nullable, nonatomic, copy) NSUUID *uuid;
@property (nullable, nonatomic, copy) NSURL *uri;
@property (nullable, nonatomic, retain) NSObject *tf;
@property (nullable, nonatomic, retain) NSArray *tfc;
@property (nullable, nonatomic, retain) [String] *tfs;
@property (nullable, nonatomic, retain) NSDictionary<NSString *, id> *tfp;
@property (nullable, nonatomic, copy) NSString *tr;
@property (nullable, nonatomic, retain) NSSet<App *> *apps;
@property (nullable, nonatomic, retain) NSOrderedSet<App *> *ordered;
@property (nullable, nonatomic, retain) App *best;
@property (nullable, nonatomic, retain) MyCustomClass *reqOne;
@property (nullable, nonatomic, retain) NSSet<MyCustomClass *> *customs;

@end

@interface Host (CoreDataGeneratedAccessors)

- (void)addAppsObject:(App *)value;
- (void)removeAppsObject:(App *)value;
- (void)addApps:(NSSet<App *> *)values;
- (void)removeApps:(NSSet<App *> *)values;

- (void)insertObject:(App *)value inOrderedAtIndex:(NSUInteger)idx;
- (void)removeObjectFromOrderedAtIndex:(NSUInteger)idx;
- (void)insertOrdered:(NSArray<App *> *)value atIndexes:(NSIndexSet *)indexes;
- (void)removeOrderedAtIndexes:(NSIndexSet *)indexes;
- (void)replaceObjectInOrderedAtIndex:(NSUInteger)idx withObject:(App *)value;
- (void)replaceOrderedAtIndexes:(NSIndexSet *)indexes withOrdered:(NSArray<App *> *)values;
- (void)addOrderedObject:(App *)value;
- (void)removeOrderedObject:(App *)value;
- (void)addOrdered:(NSOrderedSet<App *> *)values;
- (void)removeOrdered:(NSOrderedSet<App *> *)values;

- (void)addCustomsObject:(MyCustomClass *)value;
- (void)removeCustomsObject:(MyCustomClass *)value;
- (void)addCustoms:(NSSet<MyCustomClass *> *)values;
- (void)removeCustoms:(NSSet<MyCustomClass *> *)values;

@end

NS_ASSUME_NONNULL_END
