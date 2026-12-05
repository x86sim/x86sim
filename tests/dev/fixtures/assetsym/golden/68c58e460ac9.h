#import <Foundation/Foundation.h>

#if __has_attribute(swift_private)
#define AC_SWIFT_PRIVATE __attribute__((swift_private))
#else
#define AC_SWIFT_PRIVATE
#endif

/// The resource bundle ID.
static NSString * const ACBundleID AC_SWIFT_PRIVATE = @"com.example.probe";

/// The "1stColor" asset catalog color resource.
static NSString * const ACColorName1StColor AC_SWIFT_PRIVATE = @"1stColor";

/// The "ALLCAPS" asset catalog color resource.
static NSString * const ACColorNameALLCAPS AC_SWIFT_PRIVATE = @"ALLCAPS";

/// The "AccentColor" asset catalog color resource.
static NSString * const ACColorNameAccentColor AC_SWIFT_PRIVATE = @"AccentColor";

/// The "Color" asset catalog color resource.
static NSString * const ACColorNameColor AC_SWIFT_PRIVATE = @"Color";

/// The "Default" asset catalog color resource.
static NSString * const ACColorNameDefault AC_SWIFT_PRIVATE = @"Default";

/// The "HTMLAndCSS" asset catalog color resource.
static NSString * const ACColorNameHTMLAndCSS AC_SWIFT_PRIVATE = @"HTMLAndCSS";

/// The "Type" asset catalog color resource.
static NSString * const ACColorNameType AC_SWIFT_PRIVATE = @"Type";

/// The "URLColor" asset catalog color resource.
static NSString * const ACColorNameURLColor AC_SWIFT_PRIVATE = @"URLColor";

/// The "Ünïcödé" asset catalog color resource.
static NSString * const ACColorNamencd AC_SWIFT_PRIVATE = @"Ünïcödé";

/// The "__under" asset catalog color resource.
static NSString * const ACColorNameUnder AC_SWIFT_PRIVATE = @"__under";

/// The "alpha" asset catalog color resource.
static NSString * const ACColorNameAlpha AC_SWIFT_PRIVATE = @"alpha";

/// The "brand" asset catalog color resource.
static NSString * const ACColorNameBrand AC_SWIFT_PRIVATE = @"brand";

/// The "brand red" asset catalog color resource.
static NSString * const ACColorNameBrandRed AC_SWIFT_PRIVATE = @"brand red";

/// The "brand-blue" asset catalog color resource.
static NSString * const ACColorNameBrandBlue AC_SWIFT_PRIVATE = @"brand-blue";

/// The "class" asset catalog color resource.
static NSString * const ACColorNameClass AC_SWIFT_PRIVATE = @"class";

/// The "emoji😀" asset catalog color resource.
static NSString * const ACColorNameEmoji AC_SWIFT_PRIVATE = @"emoji😀";

/// The "iPhoneTint" asset catalog color resource.
static NSString * const ACColorNameIPhoneTint AC_SWIFT_PRIVATE = @"iPhoneTint";

/// The "init" asset catalog color resource.
static NSString * const ACColorNameInit AC_SWIFT_PRIVATE = @"init";

/// The "my.color" asset catalog color resource.
static NSString * const ACColorNameMyColor AC_SWIFT_PRIVATE = @"my.color";

/// The "onlyColor" asset catalog color resource.
static NSString * const ACColorNameOnlyColor AC_SWIFT_PRIVATE = @"onlyColor";

/// The "plainColor" asset catalog color resource.
static NSString * const ACColorNamePlainColor AC_SWIFT_PRIVATE = @"plainColor";

/// The "red" asset catalog color resource.
static NSString * const ACColorNameRed AC_SWIFT_PRIVATE = @"red";

/// The "second" asset catalog color resource.
static NSString * const ACColorNameSecond AC_SWIFT_PRIVATE = @"second";

/// The "self" asset catalog color resource.
static NSString * const ACColorNameSelf AC_SWIFT_PRIVATE = @"self";

/// The "snake_case_color" asset catalog color resource.
static NSString * const ACColorNameSnakeCaseColor AC_SWIFT_PRIVATE = @"snake_case_color";

/// The "Icons/tint" asset catalog color resource.
static NSString * const ACColorNameIconsTint AC_SWIFT_PRIVATE = @"Icons/tint";

/// The "white space " asset catalog color resource.
static NSString * const ACColorNameWhiteSpace AC_SWIFT_PRIVATE = @"white space ";

/// The "x" asset catalog color resource.
static NSString * const ACColorNameX AC_SWIFT_PRIVATE = @"x";

/// The "Æsir" asset catalog color resource.
static NSString * const ACColorNamesir AC_SWIFT_PRIVATE = @"Æsir";

/// The "123" asset catalog image resource.
static NSString * const ACImageName123 AC_SWIFT_PRIVATE = @"123";

/// The "ABCDefGHI" asset catalog image resource.
static NSString * const ACImageNameABCDefGHI AC_SWIFT_PRIVATE = @"ABCDefGHI";

/// The "HTTPSImage" asset catalog image resource.
static NSString * const ACImageNameHTTPSImage AC_SWIFT_PRIVATE = @"HTTPSImage";

/// The "IDs" asset catalog image resource.
static NSString * const ACImageNameIDs AC_SWIFT_PRIVATE = @"IDs";

/// The "Image" asset catalog image resource.
static NSString * const ACImageNameImage AC_SWIFT_PRIVATE = @"Image";

/// The "PDF2PNG" asset catalog image resource.
static NSString * const ACImageName_PDF_2_PNG AC_SWIFT_PRIVATE = @"PDF2PNG";

/// The "Photo2" asset catalog image resource.
static NSString * const ACImageNamePhoto2 AC_SWIFT_PRIVATE = @"Photo2";

/// The "URL" asset catalog image resource.
static NSString * const ACImageNameURL AC_SWIFT_PRIVATE = @"URL";

/// The "Ünïcödé2" asset catalog image resource.
static NSString * const ACImageNamencd2 AC_SWIFT_PRIVATE = @"Ünïcödé2";

/// The "_private" asset catalog image resource.
static NSString * const ACImageNamePrivate AC_SWIFT_PRIVATE = @"_private";

/// The "a.b.c" asset catalog image resource.
static NSString * const ACImageNameABC AC_SWIFT_PRIVATE = @"a.b.c";

/// The "Icons/arrow" asset catalog image resource.
static NSString * const ACImageNameIconsArrow AC_SWIFT_PRIVATE = @"Icons/arrow";

/// The "brand" asset catalog image resource.
static NSString * const ACImageNameBrand AC_SWIFT_PRIVATE = @"brand";

/// The "camelCase" asset catalog image resource.
static NSString * const ACImageNameCamelCase AC_SWIFT_PRIVATE = @"camelCase";

/// The "Icons/Sub/deep" asset catalog image resource.
static NSString * const ACImageNameIconsSubDeep AC_SWIFT_PRIVATE = @"Icons/Sub/deep";

/// The "default" asset catalog image resource.
static NSString * const ACImageNameDefault AC_SWIFT_PRIVATE = @"default";

/// The "hero" asset catalog image resource.
static NSString * const ACImageNameHero AC_SWIFT_PRIVATE = @"hero";

/// The "iPhoneImage" asset catalog image resource.
static NSString * const ACImageNameIPhoneImage AC_SWIFT_PRIVATE = @"iPhoneImage";

/// The "image-with-dash" asset catalog image resource.
static NSString * const ACImageNameImageWithDash AC_SWIFT_PRIVATE = @"image-with-dash";

/// The "inner" asset catalog image resource.
static NSString * const ACImageNameInner AC_SWIFT_PRIVATE = @"inner";

/// The "photo" asset catalog image resource.
static NSString * const ACImageNamePhoto AC_SWIFT_PRIVATE = @"photo";

#warning The "photo 2" image asset name resolves to the symbol "ACImageNamePhoto2" which already exists. Try renaming the asset.

/// The "red" asset catalog image resource.
static NSString * const ACImageNameRed AC_SWIFT_PRIVATE = @"red";

/// The "system" asset catalog image resource.
static NSString * const ACImageNameSystem AC_SWIFT_PRIVATE = @"system";

/// The "zeta" asset catalog image resource.
static NSString * const ACImageNameZeta AC_SWIFT_PRIVATE = @"zeta";

#undef AC_SWIFT_PRIVATE
