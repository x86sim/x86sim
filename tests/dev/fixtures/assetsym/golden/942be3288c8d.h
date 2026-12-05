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

/// The "offImage" asset catalog image resource.
static NSString * const ACImageNameOffImage AC_SWIFT_PRIVATE = @"offImage";

/// The "onlyImage" asset catalog image resource.
static NSString * const ACImageNameOnlyImage AC_SWIFT_PRIVATE = @"onlyImage";

#undef AC_SWIFT_PRIVATE
