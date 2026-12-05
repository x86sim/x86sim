#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.example.probe";

/// The "alpha" asset catalog color resource.
static NSString * const ACColorNameAlpha AC_SWIFT_PRIVATE = @"alpha";

/// The "onlyColor" asset catalog color resource.
static NSString * const ACColorNameOnlyColor AC_SWIFT_PRIVATE = @"onlyColor";

/// The "second" asset catalog color resource.
static NSString * const ACColorNameSecond AC_SWIFT_PRIVATE = @"second";

/// The "Icons/arrow" asset catalog image resource.
static NSString * const ACImageNameIconsArrow AC_SWIFT_PRIVATE = @"Icons/arrow";

/// The "zeta" asset catalog image resource.
static NSString * const ACImageNameZeta AC_SWIFT_PRIVATE = @"zeta";

#undef AC_SWIFT_PRIVATE
