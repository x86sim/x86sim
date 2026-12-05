#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.example.probe";

/// The "plainColor" asset catalog color resource.
static NSString * const ACColorNamePlainColor AC_SWIFT_PRIVATE = @"plainColor";

/// The "subColor" asset catalog color resource.
static NSString * const ACColorNameSubColor AC_SWIFT_PRIVATE = @"subColor";

/// The "subImage" asset catalog image resource.
static NSString * const ACImageNameSubImage AC_SWIFT_PRIVATE = @"subImage";

#undef AC_SWIFT_PRIVATE
