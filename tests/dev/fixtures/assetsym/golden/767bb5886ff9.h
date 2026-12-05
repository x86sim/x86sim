#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.example.probe";

/// The "col_car" asset catalog color resource.
static NSString * const ACColorNameColCar AC_SWIFT_PRIVATE = @"col_car";

/// The "col_ipad" asset catalog color resource.
static NSString * const ACColorNameColIpad AC_SWIFT_PRIVATE = @"col_ipad";

/// The "col_iphone" asset catalog color resource.
static NSString * const ACColorNameColIphone AC_SWIFT_PRIVATE = @"col_iphone";

/// The "col_iphone_ipad" asset catalog color resource.
static NSString * const ACColorNameColIphoneIpad AC_SWIFT_PRIVATE = @"col_iphone_ipad";

/// The "col_universal_ipad" asset catalog color resource.
static NSString * const ACColorNameColUniversalIpad AC_SWIFT_PRIVATE = @"col_universal_ipad";

/// The "col_universal_mac" asset catalog color resource.
static NSString * const ACColorNameColUniversalMac AC_SWIFT_PRIVATE = @"col_universal_mac";

/// The "col_universal_watch" asset catalog color resource.
static NSString * const ACColorNameColUniversalWatch AC_SWIFT_PRIVATE = @"col_universal_watch";

/// The "img_ipad" asset catalog image resource.
static NSString * const ACImageNameImgIpad AC_SWIFT_PRIVATE = @"img_ipad";

/// The "img_iphone" asset catalog image resource.
static NSString * const ACImageNameImgIphone AC_SWIFT_PRIVATE = @"img_iphone";

/// The "img_iphone_ipad" asset catalog image resource.
static NSString * const ACImageNameImgIphoneIpad AC_SWIFT_PRIVATE = @"img_iphone_ipad";

/// The "img_universal_ipad" asset catalog image resource.
static NSString * const ACImageNameImgUniversalIpad AC_SWIFT_PRIVATE = @"img_universal_ipad";

/// The "img_universal_mac" asset catalog image resource.
static NSString * const ACImageNameImgUniversalMac AC_SWIFT_PRIVATE = @"img_universal_mac";

/// The "img_universal_watch" asset catalog image resource.
static NSString * const ACImageNameImgUniversalWatch AC_SWIFT_PRIVATE = @"img_universal_watch";

/// The "mem" asset catalog image resource.
static NSString * const ACImageNameMem AC_SWIFT_PRIVATE = @"mem";

/// The "odr" asset catalog image resource.
static NSString * const ACImageNameOdr AC_SWIFT_PRIVATE = @"odr";

#undef AC_SWIFT_PRIVATE
