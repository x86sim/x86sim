//
//  App+CoreDataProperties.h
//  
//
//  Created by Joshua Warren on 12/5/26.
//
//  This file was automatically generated and should not be edited.
//

#import "App.h"


NS_ASSUME_NONNULL_BEGIN

@interface App (CoreDataProperties)

+ (NSFetchRequest<App *> *)fetchRequest NS_SWIFT_NAME(fetchRequest());

@property (nullable, nonatomic, copy) NSString *name;
@property (nullable, nonatomic, copy) NSString *id;
@property (nullable, nonatomic, retain) Host *host;
@property (nullable, nonatomic, retain) Host *orderHost;

@end

NS_ASSUME_NONNULL_END
