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

/// The "plainColor" asset catalog color resource.
static NSString * const ACColorNamePlainColor AC_SWIFT_PRIVATE = @"plainColor";

/// The "subColor" asset catalog color resource.
static NSString * const ACColorNameSubColor AC_SWIFT_PRIVATE = @"subColor";

/// The "offImage" asset catalog image resource.
static NSString * const ACImageNameOffImage AC_SWIFT_PRIVATE = @"offImage";

/// The "onlyImage" asset catalog image resource.
static NSString * const ACImageNameOnlyImage AC_SWIFT_PRIVATE = @"onlyImage";

/// The "subImage" asset catalog image resource.
static NSString * const ACImageNameSubImage AC_SWIFT_PRIVATE = @"subImage";

#undef AC_SWIFT_PRIVATE
