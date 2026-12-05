#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.example.probe";

/// The "colMac" asset catalog color resource.
static NSString * const ACColorNameColMac AC_SWIFT_PRIVATE = @"colMac";

/// The "dark" asset catalog image resource.
static NSString * const ACImageNameDark AC_SWIFT_PRIVATE = @"dark";

/// The "gamut" asset catalog image resource.
static NSString * const ACImageNameGamut AC_SWIFT_PRIVATE = @"gamut";

/// The "macOnly" asset catalog image resource.
static NSString * const ACImageNameMacOnly AC_SWIFT_PRIVATE = @"macOnly";

#undef AC_SWIFT_PRIVATE
