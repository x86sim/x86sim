#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.example.probe";

/// The "colVision" asset catalog color resource.
static NSString * const ACColorNameColVision AC_SWIFT_PRIVATE = @"colVision";

/// The "col_universal_ipad" asset catalog color resource.
static NSString * const ACColorNameColUniversalIpad AC_SWIFT_PRIVATE = @"col_universal_ipad";

/// The "col_universal_mac" asset catalog color resource.
static NSString * const ACColorNameColUniversalMac AC_SWIFT_PRIVATE = @"col_universal_mac";

/// The "col_universal_watch" asset catalog color resource.
static NSString * const ACColorNameColUniversalWatch AC_SWIFT_PRIVATE = @"col_universal_watch";

#warning The "col_vision" color asset name resolves to the symbol "ACColorNameColVision" which already exists. Try renaming the asset.

/// The "dark" asset catalog image resource.
static NSString * const ACImageNameDark AC_SWIFT_PRIVATE = @"dark";

/// The "gamut" asset catalog image resource.
static NSString * const ACImageNameGamut AC_SWIFT_PRIVATE = @"gamut";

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

/// The "visionOnly" asset catalog image resource.
static NSString * const ACImageNameVisionOnly AC_SWIFT_PRIVATE = @"visionOnly";

#undef AC_SWIFT_PRIVATE
