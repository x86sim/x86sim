#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The "gamut" asset catalog image resource.
static NSString * const ACImageNameGamut AC_SWIFT_PRIVATE = @"gamut";

/// The "watchOnly" asset catalog image resource.
static NSString * const ACImageNameWatchOnly AC_SWIFT_PRIVATE = @"watchOnly";

#undef AC_SWIFT_PRIVATE
