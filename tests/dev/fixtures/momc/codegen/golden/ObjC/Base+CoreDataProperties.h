//
//  Base+CoreDataProperties.h
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

#import "Base.h"


NS_ASSUME_NONNULL_BEGIN

@interface Base (CoreDataProperties)

+ (NSFetchRequest<Base *> *)fetchRequest;

@property (nonatomic) int16_t i16;
@property (nonatomic) int32_t i32;
@property (nonatomic) int64_t i64;
@property (nonatomic) double dbl;
@property (nonatomic) float flt;
@property (nonatomic) BOOL b;
@property (nullable, nonatomic, copy) NSDate *date;
@property (nullable, nonatomic, copy) NSDecimalNumber *dec;
@property (nullable, nonatomic, copy) NSDecimalNumber *decS;
@property (nullable, nonatomic, copy) NSUUID *uuidS;
@property (nullable, nonatomic, copy) NSURL *uriS;
@property (nullable, nonatomic, copy) NSString *strS;
@property (nullable, nonatomic, retain) NSData *binS;
@property (nullable, nonatomic, retain) NSObject *tfS;

@end

NS_ASSUME_NONNULL_END
