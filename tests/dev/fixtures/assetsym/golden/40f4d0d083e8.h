#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.example.probe";

/// The "hue" asset catalog color resource.
static NSString * const ACColorNameHue AC_SWIFT_PRIVATE = @"hue";

/// The "pic" asset catalog image resource.
static NSString * const ACImageNamePic AC_SWIFT_PRIVATE = @"pic";

/// The "custom.star.fill" asset catalog image resource.
static NSString * const ACImageNameCustomStarFill AC_SWIFT_PRIVATE = @"custom.star.fill";

/// The "myGlyph" asset catalog image resource.
static NSString * const ACImageNameMyGlyph AC_SWIFT_PRIVATE = @"myGlyph";

#undef AC_SWIFT_PRIVATE
