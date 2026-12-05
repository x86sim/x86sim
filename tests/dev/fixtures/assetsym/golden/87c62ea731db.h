#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.example.probe";

/// The "colTv" asset catalog color resource.
static NSString * const ACColorNameColTv AC_SWIFT_PRIVATE = @"colTv";

#warning The "col_tv" color asset name resolves to the symbol "ACColorNameColTv" which already exists. Try renaming the asset.

/// The "col_universal_ipad" asset catalog color resource.
static NSString * const ACColorNameColUniversalIpad AC_SWIFT_PRIVATE = @"col_universal_ipad";

/// The "col_universal_mac" asset catalog color resource.
static NSString * const ACColorNameColUniversalMac AC_SWIFT_PRIVATE = @"col_universal_mac";

/// The "col_universal_watch" asset catalog color resource.
static NSString * const ACColorNameColUniversalWatch AC_SWIFT_PRIVATE = @"col_universal_watch";

/// The "dark" asset catalog image resource.
static NSString * const ACImageNameDark AC_SWIFT_PRIVATE = @"dark";

/// The "img_tv" asset catalog image resource.
static NSString * const ACImageNameImgTv AC_SWIFT_PRIVATE = @"img_tv";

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

/// The "tvOnly" asset catalog image resource.
static NSString * const ACImageNameTvOnly AC_SWIFT_PRIVATE = @"tvOnly";

#undef AC_SWIFT_PRIVATE
