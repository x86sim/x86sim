#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.example.probe";

/// The "Pic" asset catalog color resource.
static NSString * const ACColorNamePic AC_SWIFT_PRIVATE = @"Pic";

/// The "my space-ns/c" asset catalog color resource.
static NSString * const ACColorNameMySpaceNsC AC_SWIFT_PRIVATE = @"my space-ns/c";

/// The "Colors/red" asset catalog color resource.
static NSString * const ACColorNameColorsRed AC_SWIFT_PRIVATE = @"Colors/red";

/// The "Colors/redColor" asset catalog color resource.
static NSString * const ACColorNameColorsRedColor AC_SWIFT_PRIVATE = @"Colors/redColor";

/// The "stack/Front/Content" asset catalog image resource.
static NSString * const ACImageNameStackFrontContent AC_SWIFT_PRIVATE = @"stack/Front/Content";

/// The "Type/a" asset catalog image resource.
static NSString * const ACImageNameTypeA AC_SWIFT_PRIVATE = @"Type/a";

/// The "my space-ns/b" asset catalog image resource.
static NSString * const ACImageNameMySpaceNsB AC_SWIFT_PRIVATE = @"my space-ns/b";

/// The "123ns/d" asset catalog image resource.
static NSString * const ACImageName123NsD AC_SWIFT_PRIVATE = @"123ns/d";

/// The "_/e" asset catalog image resource.
static NSString * const ACImageNameE AC_SWIFT_PRIVATE = @"_/e";

/// The "class/f" asset catalog image resource.
static NSString * const ACImageNameClassF AC_SWIFT_PRIVATE = @"class/f";

/// The "Self/g" asset catalog image resource.
static NSString * const ACImageNameSelfG AC_SWIFT_PRIVATE = @"Self/g";

/// The "pic/h" asset catalog image resource.
static NSString * const ACImageNamePicH AC_SWIFT_PRIVATE = @"pic/h";

/// The "lower/i" asset catalog image resource.
static NSString * const ACImageNameLowerI AC_SWIFT_PRIVATE = @"lower/i";

/// The "ALLCAPS/j" asset catalog image resource.
static NSString * const ACImageNameALLCAPSJ AC_SWIFT_PRIVATE = @"ALLCAPS/j";

/// The "ImageImage/k" asset catalog image resource.
static NSString * const ACImageNameImageImageK AC_SWIFT_PRIVATE = @"ImageImage/k";

/// The "pic" asset catalog image resource.
static NSString * const ACImageNamePic AC_SWIFT_PRIVATE = @"pic";

#warning The "pic" image asset name resolves to the symbol "ACImageNamePic" which already exists. Try renaming the asset.

#undef AC_SWIFT_PRIVATE
