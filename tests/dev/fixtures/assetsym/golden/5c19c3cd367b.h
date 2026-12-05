#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The "car2" asset catalog image resource.
static NSString * const ACImageNameCar2 AC_SWIFT_PRIVATE = @"car2";

/// The "car3" asset catalog image resource.
static NSString * const ACImageNameCar3 AC_SWIFT_PRIVATE = @"car3";

/// The "dark" asset catalog image resource.
static NSString * const ACImageNameDark AC_SWIFT_PRIVATE = @"dark";

/// The "gamut" asset catalog image resource.
static NSString * const ACImageNameGamut AC_SWIFT_PRIVATE = @"gamut";

/// The "iphone2" asset catalog image resource.
static NSString * const ACImageNameIphone2 AC_SWIFT_PRIVATE = @"iphone2";

#undef AC_SWIFT_PRIVATE
