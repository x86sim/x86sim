#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.example.probe";

/// The "offColor" asset catalog color resource.
static NSString * const ACColorNameOffColor AC_SWIFT_PRIVATE = @"offColor";

/// The "onlyColor" asset catalog color resource.
static NSString * const ACColorNameOnlyColor AC_SWIFT_PRIVATE = @"onlyColor";

/// The "second" asset catalog color resource.
static NSString * const ACColorNameSecond AC_SWIFT_PRIVATE = @"second";

/// The "offImage" asset catalog image resource.
static NSString * const ACImageNameOffImage AC_SWIFT_PRIVATE = @"offImage";

#undef AC_SWIFT_PRIVATE
