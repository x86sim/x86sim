import Foundation
#if canImport(DeveloperToolsSupport)
import DeveloperToolsSupport
#endif

#if SWIFT_PACKAGE
private let resourceBundle = Foundation.Bundle.module
#else
private class ResourceBundleClass {}
private let resourceBundle = Foundation.Bundle(for: ResourceBundleClass.self)
#endif

// MARK: - Color Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ColorResource {

    /// The "-lead" asset catalog color resource.
    static let lead = DeveloperToolsSupport.ColorResource(name: "-lead", bundle: resourceBundle)

    /// The "12abc" asset catalog color resource.
    static let _12Abc = DeveloperToolsSupport.ColorResource(name: "12abc", bundle: resourceBundle)

    /// The "1A" asset catalog color resource.
    static let _1_A = DeveloperToolsSupport.ColorResource(name: "1A", bundle: resourceBundle)

    /// The "1AB" asset catalog color resource.
    static let _1_AB = DeveloperToolsSupport.ColorResource(name: "1AB", bundle: resourceBundle)

    /// The "2PDF" asset catalog color resource.
    static let _2_PDF = DeveloperToolsSupport.ColorResource(name: "2PDF", bundle: resourceBundle)

    /// The "3D" asset catalog color resource.
    static let _3_D = DeveloperToolsSupport.ColorResource(name: "3D", bundle: resourceBundle)

    /// The "3DModel" asset catalog color resource.
    static let _3DModel = DeveloperToolsSupport.ColorResource(name: "3DModel", bundle: resourceBundle)

    /// The "4K" asset catalog color resource.
    static let _4_K = DeveloperToolsSupport.ColorResource(name: "4K", bundle: resourceBundle)

    /// The "A1" asset catalog color resource.
    static let A_1 = DeveloperToolsSupport.ColorResource(name: "A1", bundle: resourceBundle)

    /// The "AB1" asset catalog color resource.
    static let AB_1 = DeveloperToolsSupport.ColorResource(name: "AB1", bundle: resourceBundle)

    /// The "AB12CD34" asset catalog color resource.
    static let AB_12_CD_34 = DeveloperToolsSupport.ColorResource(name: "AB12CD34", bundle: resourceBundle)

    /// The "AB1C" asset catalog color resource.
    static let AB_1_C = DeveloperToolsSupport.ColorResource(name: "AB1C", bundle: resourceBundle)

    /// The "AB1cd" asset catalog color resource.
    static let ab1Cd = DeveloperToolsSupport.ColorResource(name: "AB1cd", bundle: resourceBundle)

    /// The "ABC1def" asset catalog color resource.
    static let abc1Def = DeveloperToolsSupport.ColorResource(name: "ABC1def", bundle: resourceBundle)

    /// The "ABCdef" asset catalog color resource.
    static let abCdef = DeveloperToolsSupport.ColorResource(name: "ABCdef", bundle: resourceBundle)

    /// The "Any" asset catalog color resource.
    static let any = DeveloperToolsSupport.ColorResource(name: "Any", bundle: resourceBundle)

    /// The "BlueColor" asset catalog color resource.
    static let blue = DeveloperToolsSupport.ColorResource(name: "BlueColor", bundle: resourceBundle)

    /// The "ColorColor" asset catalog color resource.
    static let color = DeveloperToolsSupport.ColorResource(name: "ColorColor", bundle: resourceBundle)

    /// The "HD Image" asset catalog color resource.
    static let HD = DeveloperToolsSupport.ColorResource(name: "HD Image", bundle: resourceBundle)

    #warning("The \"HD-Image\" color asset name resolves to the symbol \"HD\" which already exists. Try renaming the asset.")

    /// The "HTTP2Server" asset catalog color resource.
    static let http2Server = DeveloperToolsSupport.ColorResource(name: "HTTP2Server", bundle: resourceBundle)

    /// The "MP3" asset catalog color resource.
    static let MP_3 = DeveloperToolsSupport.ColorResource(name: "MP3", bundle: resourceBundle)

    /// The "MP3Player" asset catalog color resource.
    static let mp3Player = DeveloperToolsSupport.ColorResource(name: "MP3Player", bundle: resourceBundle)

    /// The "MiXeD cAsE" asset catalog color resource.
    static let miXeDCAsE = DeveloperToolsSupport.ColorResource(name: "MiXeD cAsE", bundle: resourceBundle)

    /// The "Model3D" asset catalog color resource.
    static let model3D = DeveloperToolsSupport.ColorResource(name: "Model3D", bundle: resourceBundle)

    /// The "NSImage" asset catalog color resource.
    static let NS = DeveloperToolsSupport.ColorResource(name: "NSImage", bundle: resourceBundle)

    /// The "OKButton" asset catalog color resource.
    static let okButton = DeveloperToolsSupport.ColorResource(name: "OKButton", bundle: resourceBundle)

    /// The "PDF2" asset catalog color resource.
    static let PDF_2 = DeveloperToolsSupport.ColorResource(name: "PDF2", bundle: resourceBundle)

    /// The "PNG2pdf" asset catalog color resource.
    static let png2Pdf = DeveloperToolsSupport.ColorResource(name: "PNG2pdf", bundle: resourceBundle)

    /// The "Protocol" asset catalog color resource.
    static let `protocol` = DeveloperToolsSupport.ColorResource(name: "Protocol", bundle: resourceBundle)

    /// The "SCREAMING_SNAKE" asset catalog color resource.
    static let SCREAMING_SNAKE = DeveloperToolsSupport.ColorResource(name: "SCREAMING_SNAKE", bundle: resourceBundle)

    /// The "Self" asset catalog color resource.
    static let `self` = DeveloperToolsSupport.ColorResource(name: "Self", bundle: resourceBundle)

    /// The "Title Case Name" asset catalog color resource.
    static let titleCaseName = DeveloperToolsSupport.ColorResource(name: "Title Case Name", bundle: resourceBundle)

    /// The "Type2" asset catalog color resource.
    static let type2 = DeveloperToolsSupport.ColorResource(name: "Type2", bundle: resourceBundle)

    /// The "UIColor" asset catalog color resource.
    static let UI = DeveloperToolsSupport.ColorResource(name: "UIColor", bundle: resourceBundle)

    /// The "Version2Beta" asset catalog color resource.
    static let version2Beta = DeveloperToolsSupport.ColorResource(name: "Version2Beta", bundle: resourceBundle)

    #warning("The \"_\" color asset name resolves to an empty symbol. Try renaming the asset.")

    /// The "a" asset catalog color resource.
    static let a = DeveloperToolsSupport.ColorResource(name: "a", bundle: resourceBundle)

    /// The "a  b" asset catalog color resource.
    static let aB = DeveloperToolsSupport.ColorResource(name: "a  b", bundle: resourceBundle)

    /// The "a12" asset catalog color resource.
    static let a12 = DeveloperToolsSupport.ColorResource(name: "a12", bundle: resourceBundle)

    /// The "a1B" asset catalog color resource.
    static let a1B = DeveloperToolsSupport.ColorResource(name: "a1B", bundle: resourceBundle)

    /// The "a1b2" asset catalog color resource.
    static let a1B2 = DeveloperToolsSupport.ColorResource(name: "a1b2", bundle: resourceBundle)

    #warning("The \"aB\" color asset name resolves to the symbol \"aB\" which already exists. Try renaming the asset.")

    /// The "aBC" asset catalog color resource.
    static let aBC = DeveloperToolsSupport.ColorResource(name: "aBC", bundle: resourceBundle)

    #warning("The \"a__b\" color asset name resolves to the symbol \"aB\" which already exists. Try renaming the asset.")

    /// The "abcDEFghi" asset catalog color resource.
    static let abcDEFghi = DeveloperToolsSupport.ColorResource(name: "abcDEFghi", bundle: resourceBundle)

    /// The "abc_DEF" asset catalog color resource.
    static let abcDEF = DeveloperToolsSupport.ColorResource(name: "abc_DEF", bundle: resourceBundle)

    /// The "actor" asset catalog color resource.
    static let actor = DeveloperToolsSupport.ColorResource(name: "actor", bundle: resourceBundle)

    /// The "arm64e" asset catalog color resource.
    static let arm64E = DeveloperToolsSupport.ColorResource(name: "arm64e", bundle: resourceBundle)

    /// The "as" asset catalog color resource.
    static let `as` = DeveloperToolsSupport.ColorResource(name: "as", bundle: resourceBundle)

    /// The "associatedtype" asset catalog color resource.
    static let `associatedtype` = DeveloperToolsSupport.ColorResource(name: "associatedtype", bundle: resourceBundle)

    /// The "async" asset catalog color resource.
    static let async = DeveloperToolsSupport.ColorResource(name: "async", bundle: resourceBundle)

    /// The "await" asset catalog color resource.
    static let await = DeveloperToolsSupport.ColorResource(name: "await", bundle: resourceBundle)

    #warning("The \"blueImage\" color asset name resolves to the symbol \"blue\" which already exists. Try renaming the asset.")

    /// The "borrowing" asset catalog color resource.
    static let borrowing = DeveloperToolsSupport.ColorResource(name: "borrowing", bundle: resourceBundle)

    /// The "break" asset catalog color resource.
    static let `break` = DeveloperToolsSupport.ColorResource(name: "break", bundle: resourceBundle)

    /// The "camel_Case_Name" asset catalog color resource.
    static let camelCaseName = DeveloperToolsSupport.ColorResource(name: "camel_Case_Name", bundle: resourceBundle)

    /// The "case" asset catalog color resource.
    static let `case` = DeveloperToolsSupport.ColorResource(name: "case", bundle: resourceBundle)

    /// The "catch" asset catalog color resource.
    static let `catch` = DeveloperToolsSupport.ColorResource(name: "catch", bundle: resourceBundle)

    /// The "consume" asset catalog color resource.
    static let consume = DeveloperToolsSupport.ColorResource(name: "consume", bundle: resourceBundle)

    /// The "consuming" asset catalog color resource.
    static let consuming = DeveloperToolsSupport.ColorResource(name: "consuming", bundle: resourceBundle)

    /// The "continue" asset catalog color resource.
    static let `continue` = DeveloperToolsSupport.ColorResource(name: "continue", bundle: resourceBundle)

    /// The "convenience" asset catalog color resource.
    static let convenience = DeveloperToolsSupport.ColorResource(name: "convenience", bundle: resourceBundle)

    /// The "copy" asset catalog color resource.
    static let copy = DeveloperToolsSupport.ColorResource(name: "copy", bundle: resourceBundle)

    /// The "defer" asset catalog color resource.
    static let `defer` = DeveloperToolsSupport.ColorResource(name: "defer", bundle: resourceBundle)

    /// The "deinit" asset catalog color resource.
    static let `deinit` = DeveloperToolsSupport.ColorResource(name: "deinit", bundle: resourceBundle)

    /// The "didSet" asset catalog color resource.
    static let didSet = DeveloperToolsSupport.ColorResource(name: "didSet", bundle: resourceBundle)

    /// The "do" asset catalog color resource.
    static let `do` = DeveloperToolsSupport.ColorResource(name: "do", bundle: resourceBundle)

    /// The "dynamic" asset catalog color resource.
    static let dynamic = DeveloperToolsSupport.ColorResource(name: "dynamic", bundle: resourceBundle)

    /// The "else" asset catalog color resource.
    static let `else` = DeveloperToolsSupport.ColorResource(name: "else", bundle: resourceBundle)

    /// The "enum" asset catalog color resource.
    static let `enum` = DeveloperToolsSupport.ColorResource(name: "enum", bundle: resourceBundle)

    /// The "extension" asset catalog color resource.
    static let `extension` = DeveloperToolsSupport.ColorResource(name: "extension", bundle: resourceBundle)

    /// The "fallthrough" asset catalog color resource.
    static let `fallthrough` = DeveloperToolsSupport.ColorResource(name: "fallthrough", bundle: resourceBundle)

    /// The "false" asset catalog color resource.
    static let `false` = DeveloperToolsSupport.ColorResource(name: "false", bundle: resourceBundle)

    /// The "fileprivate" asset catalog color resource.
    static let `fileprivate` = DeveloperToolsSupport.ColorResource(name: "fileprivate", bundle: resourceBundle)

    /// The "final" asset catalog color resource.
    static let final = DeveloperToolsSupport.ColorResource(name: "final", bundle: resourceBundle)

    /// The "for" asset catalog color resource.
    static let `for` = DeveloperToolsSupport.ColorResource(name: "for", bundle: resourceBundle)

    /// The "func" asset catalog color resource.
    static let `func` = DeveloperToolsSupport.ColorResource(name: "func", bundle: resourceBundle)

    /// The "get" asset catalog color resource.
    static let get = DeveloperToolsSupport.ColorResource(name: "get", bundle: resourceBundle)

    /// The "guard" asset catalog color resource.
    static let `guard` = DeveloperToolsSupport.ColorResource(name: "guard", bundle: resourceBundle)

    /// The "iOS17" asset catalog color resource.
    static let iOS17 = DeveloperToolsSupport.ColorResource(name: "iOS17", bundle: resourceBundle)

    /// The "iOS17Icon" asset catalog color resource.
    static let iOS17Icon = DeveloperToolsSupport.ColorResource(name: "iOS17Icon", bundle: resourceBundle)

    /// The "iPad" asset catalog color resource.
    static let iPad = DeveloperToolsSupport.ColorResource(name: "iPad", bundle: resourceBundle)

    /// The "iPadPro" asset catalog color resource.
    static let iPadPro = DeveloperToolsSupport.ColorResource(name: "iPadPro", bundle: resourceBundle)

    /// The "iPadPro12" asset catalog color resource.
    static let iPadPro12 = DeveloperToolsSupport.ColorResource(name: "iPadPro12", bundle: resourceBundle)

    /// The "if" asset catalog color resource.
    static let `if` = DeveloperToolsSupport.ColorResource(name: "if", bundle: resourceBundle)

    /// The "imageImage" asset catalog color resource.
    static let image = DeveloperToolsSupport.ColorResource(name: "imageImage", bundle: resourceBundle)

    /// The "import" asset catalog color resource.
    static let `import` = DeveloperToolsSupport.ColorResource(name: "import", bundle: resourceBundle)

    /// The "in" asset catalog color resource.
    static let `in` = DeveloperToolsSupport.ColorResource(name: "in", bundle: resourceBundle)

    /// The "indirect" asset catalog color resource.
    static let indirect = DeveloperToolsSupport.ColorResource(name: "indirect", bundle: resourceBundle)

    /// The "infix" asset catalog color resource.
    static let infix = DeveloperToolsSupport.ColorResource(name: "infix", bundle: resourceBundle)

    /// The "inout" asset catalog color resource.
    static let `inout` = DeveloperToolsSupport.ColorResource(name: "inout", bundle: resourceBundle)

    /// The "internal" asset catalog color resource.
    static let `internal` = DeveloperToolsSupport.ColorResource(name: "internal", bundle: resourceBundle)

    /// The "is" asset catalog color resource.
    static let `is` = DeveloperToolsSupport.ColorResource(name: "is", bundle: resourceBundle)

    /// The "kebab-case-name" asset catalog color resource.
    static let kebabCaseName = DeveloperToolsSupport.ColorResource(name: "kebab-case-name", bundle: resourceBundle)

    /// The "lazy" asset catalog color resource.
    static let lazy = DeveloperToolsSupport.ColorResource(name: "lazy", bundle: resourceBundle)

    /// The "let" asset catalog color resource.
    static let `let` = DeveloperToolsSupport.ColorResource(name: "let", bundle: resourceBundle)

    /// The "lower case name" asset catalog color resource.
    static let lowerCaseName = DeveloperToolsSupport.ColorResource(name: "lower case name", bundle: resourceBundle)

    /// The "macOS" asset catalog color resource.
    static let macOS = DeveloperToolsSupport.ColorResource(name: "macOS", bundle: resourceBundle)

    /// The "macro" asset catalog color resource.
    static let macro = DeveloperToolsSupport.ColorResource(name: "macro", bundle: resourceBundle)

    /// The "mutating" asset catalog color resource.
    static let mutating = DeveloperToolsSupport.ColorResource(name: "mutating", bundle: resourceBundle)

    /// The "name 1 name 2" asset catalog color resource.
    static let name1Name2 = DeveloperToolsSupport.ColorResource(name: "name 1 name 2", bundle: resourceBundle)

    #warning("The \"name1Name2\" color asset name resolves to the symbol \"name1Name2\" which already exists. Try renaming the asset.")

    /// The "nil" asset catalog color resource.
    static let `nil` = DeveloperToolsSupport.ColorResource(name: "nil", bundle: resourceBundle)

    /// The "none" asset catalog color resource.
    static let none = DeveloperToolsSupport.ColorResource(name: "none", bundle: resourceBundle)

    /// The "open" asset catalog color resource.
    static let open = DeveloperToolsSupport.ColorResource(name: "open", bundle: resourceBundle)

    /// The "operator" asset catalog color resource.
    static let `operator` = DeveloperToolsSupport.ColorResource(name: "operator", bundle: resourceBundle)

    /// The "optional" asset catalog color resource.
    static let optional = DeveloperToolsSupport.ColorResource(name: "optional", bundle: resourceBundle)

    /// The "override" asset catalog color resource.
    static let override = DeveloperToolsSupport.ColorResource(name: "override", bundle: resourceBundle)

    /// The "package" asset catalog color resource.
    static let package = DeveloperToolsSupport.ColorResource(name: "package", bundle: resourceBundle)

    /// The "pdf2png" asset catalog color resource.
    static let pdf2Png = DeveloperToolsSupport.ColorResource(name: "pdf2png", bundle: resourceBundle)

    /// The "photoImage" asset catalog color resource.
    static let photo = DeveloperToolsSupport.ColorResource(name: "photoImage", bundle: resourceBundle)

    /// The "postfix" asset catalog color resource.
    static let postfix = DeveloperToolsSupport.ColorResource(name: "postfix", bundle: resourceBundle)

    /// The "precedencegroup" asset catalog color resource.
    static let `precedencegroup` = DeveloperToolsSupport.ColorResource(name: "precedencegroup", bundle: resourceBundle)

    /// The "prefix" asset catalog color resource.
    static let prefix = DeveloperToolsSupport.ColorResource(name: "prefix", bundle: resourceBundle)

    /// The "public" asset catalog color resource.
    static let `public` = DeveloperToolsSupport.ColorResource(name: "public", bundle: resourceBundle)

    /// The "redColour" asset catalog color resource.
    static let redColour = DeveloperToolsSupport.ColorResource(name: "redColour", bundle: resourceBundle)

    /// The "repeat" asset catalog color resource.
    static let `repeat` = DeveloperToolsSupport.ColorResource(name: "repeat", bundle: resourceBundle)

    /// The "required" asset catalog color resource.
    static let required = DeveloperToolsSupport.ColorResource(name: "required", bundle: resourceBundle)

    /// The "resourceBundle" asset catalog color resource.
    static let resourceBundle = DeveloperToolsSupport.ColorResource(name: "resourceBundle", bundle: resourceBundle)

    /// The "rethrows" asset catalog color resource.
    static let `rethrows` = DeveloperToolsSupport.ColorResource(name: "rethrows", bundle: resourceBundle)

    /// The "return" asset catalog color resource.
    static let `return` = DeveloperToolsSupport.ColorResource(name: "return", bundle: resourceBundle)

    /// The "set" asset catalog color resource.
    static let set = DeveloperToolsSupport.ColorResource(name: "set", bundle: resourceBundle)

    /// The "some" asset catalog color resource.
    static let some = DeveloperToolsSupport.ColorResource(name: "some", bundle: resourceBundle)

    /// The "static" asset catalog color resource.
    static let `static` = DeveloperToolsSupport.ColorResource(name: "static", bundle: resourceBundle)

    /// The "struct" asset catalog color resource.
    static let `struct` = DeveloperToolsSupport.ColorResource(name: "struct", bundle: resourceBundle)

    /// The "subscript" asset catalog color resource.
    static let `subscript` = DeveloperToolsSupport.ColorResource(name: "subscript", bundle: resourceBundle)

    /// The "super" asset catalog color resource.
    static let `super` = DeveloperToolsSupport.ColorResource(name: "super", bundle: resourceBundle)

    /// The "switch" asset catalog color resource.
    static let `switch` = DeveloperToolsSupport.ColorResource(name: "switch", bundle: resourceBundle)

    /// The "throw" asset catalog color resource.
    static let `throw` = DeveloperToolsSupport.ColorResource(name: "throw", bundle: resourceBundle)

    /// The "throws" asset catalog color resource.
    static let `throws` = DeveloperToolsSupport.ColorResource(name: "throws", bundle: resourceBundle)

    /// The "trail-" asset catalog color resource.
    static let trail = DeveloperToolsSupport.ColorResource(name: "trail-", bundle: resourceBundle)

    /// The "true" asset catalog color resource.
    static let `true` = DeveloperToolsSupport.ColorResource(name: "true", bundle: resourceBundle)

    /// The "try" asset catalog color resource.
    static let `try` = DeveloperToolsSupport.ColorResource(name: "try", bundle: resourceBundle)

    /// The "tvOS" asset catalog color resource.
    static let tvOS = DeveloperToolsSupport.ColorResource(name: "tvOS", bundle: resourceBundle)

    /// The "typealias" asset catalog color resource.
    static let `typealias` = DeveloperToolsSupport.ColorResource(name: "typealias", bundle: resourceBundle)

    /// The "unowned" asset catalog color resource.
    static let unowned = DeveloperToolsSupport.ColorResource(name: "unowned", bundle: resourceBundle)

    /// The "v2" asset catalog color resource.
    static let v2 = DeveloperToolsSupport.ColorResource(name: "v2", bundle: resourceBundle)

    /// The "var" asset catalog color resource.
    static let `var` = DeveloperToolsSupport.ColorResource(name: "var", bundle: resourceBundle)

    /// The "watchOS" asset catalog color resource.
    static let watchOS = DeveloperToolsSupport.ColorResource(name: "watchOS", bundle: resourceBundle)

    /// The "weak" asset catalog color resource.
    static let weak = DeveloperToolsSupport.ColorResource(name: "weak", bundle: resourceBundle)

    /// The "where" asset catalog color resource.
    static let `where` = DeveloperToolsSupport.ColorResource(name: "where", bundle: resourceBundle)

    /// The "while" asset catalog color resource.
    static let `while` = DeveloperToolsSupport.ColorResource(name: "while", bundle: resourceBundle)

    /// The "willSet" asset catalog color resource.
    static let willSet = DeveloperToolsSupport.ColorResource(name: "willSet", bundle: resourceBundle)

    /// The "x2y" asset catalog color resource.
    static let x2Y = DeveloperToolsSupport.ColorResource(name: "x2y", bundle: resourceBundle)

    /// The "x86_64" asset catalog color resource.
    static let x8664 = DeveloperToolsSupport.ColorResource(name: "x86_64", bundle: resourceBundle)

}

// MARK: - Image Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ImageResource {

    /// The "-lead" asset catalog image resource.
    static let lead = DeveloperToolsSupport.ImageResource(name: "-lead", bundle: resourceBundle)

    /// The "12abc" asset catalog image resource.
    static let _12Abc = DeveloperToolsSupport.ImageResource(name: "12abc", bundle: resourceBundle)

    /// The "1A" asset catalog image resource.
    static let _1_A = DeveloperToolsSupport.ImageResource(name: "1A", bundle: resourceBundle)

    /// The "1AB" asset catalog image resource.
    static let _1_AB = DeveloperToolsSupport.ImageResource(name: "1AB", bundle: resourceBundle)

    /// The "2PDF" asset catalog image resource.
    static let _2_PDF = DeveloperToolsSupport.ImageResource(name: "2PDF", bundle: resourceBundle)

    /// The "3D" asset catalog image resource.
    static let _3_D = DeveloperToolsSupport.ImageResource(name: "3D", bundle: resourceBundle)

    /// The "3DModel" asset catalog image resource.
    static let _3DModel = DeveloperToolsSupport.ImageResource(name: "3DModel", bundle: resourceBundle)

    /// The "4K" asset catalog image resource.
    static let _4_K = DeveloperToolsSupport.ImageResource(name: "4K", bundle: resourceBundle)

    /// The "A1" asset catalog image resource.
    static let A_1 = DeveloperToolsSupport.ImageResource(name: "A1", bundle: resourceBundle)

    /// The "AB1" asset catalog image resource.
    static let AB_1 = DeveloperToolsSupport.ImageResource(name: "AB1", bundle: resourceBundle)

    /// The "AB12CD34" asset catalog image resource.
    static let AB_12_CD_34 = DeveloperToolsSupport.ImageResource(name: "AB12CD34", bundle: resourceBundle)

    /// The "AB1C" asset catalog image resource.
    static let AB_1_C = DeveloperToolsSupport.ImageResource(name: "AB1C", bundle: resourceBundle)

    /// The "AB1cd" asset catalog image resource.
    static let ab1Cd = DeveloperToolsSupport.ImageResource(name: "AB1cd", bundle: resourceBundle)

    /// The "ABC1def" asset catalog image resource.
    static let abc1Def = DeveloperToolsSupport.ImageResource(name: "ABC1def", bundle: resourceBundle)

    /// The "ABCdef" asset catalog image resource.
    static let abCdef = DeveloperToolsSupport.ImageResource(name: "ABCdef", bundle: resourceBundle)

    /// The "Any" asset catalog image resource.
    static let any = DeveloperToolsSupport.ImageResource(name: "Any", bundle: resourceBundle)

    /// The "BlueColor" asset catalog image resource.
    static let blue = DeveloperToolsSupport.ImageResource(name: "BlueColor", bundle: resourceBundle)

    /// The "ColorColor" asset catalog image resource.
    static let color = DeveloperToolsSupport.ImageResource(name: "ColorColor", bundle: resourceBundle)

    /// The "HD Image" asset catalog image resource.
    static let HD = DeveloperToolsSupport.ImageResource(name: "HD Image", bundle: resourceBundle)

    #warning("The \"HD-Image\" image asset name resolves to the symbol \"HD\" which already exists. Try renaming the asset.")

    /// The "HTTP2Server" asset catalog image resource.
    static let http2Server = DeveloperToolsSupport.ImageResource(name: "HTTP2Server", bundle: resourceBundle)

    /// The "MP3" asset catalog image resource.
    static let MP_3 = DeveloperToolsSupport.ImageResource(name: "MP3", bundle: resourceBundle)

    /// The "MP3Player" asset catalog image resource.
    static let mp3Player = DeveloperToolsSupport.ImageResource(name: "MP3Player", bundle: resourceBundle)

    /// The "MiXeD cAsE" asset catalog image resource.
    static let miXeDCAsE = DeveloperToolsSupport.ImageResource(name: "MiXeD cAsE", bundle: resourceBundle)

    /// The "Model3D" asset catalog image resource.
    static let model3D = DeveloperToolsSupport.ImageResource(name: "Model3D", bundle: resourceBundle)

    /// The "NSImage" asset catalog image resource.
    static let NS = DeveloperToolsSupport.ImageResource(name: "NSImage", bundle: resourceBundle)

    /// The "OKButton" asset catalog image resource.
    static let okButton = DeveloperToolsSupport.ImageResource(name: "OKButton", bundle: resourceBundle)

    /// The "PDF2" asset catalog image resource.
    static let PDF_2 = DeveloperToolsSupport.ImageResource(name: "PDF2", bundle: resourceBundle)

    /// The "PNG2pdf" asset catalog image resource.
    static let png2Pdf = DeveloperToolsSupport.ImageResource(name: "PNG2pdf", bundle: resourceBundle)

    /// The "Protocol" asset catalog image resource.
    static let `protocol` = DeveloperToolsSupport.ImageResource(name: "Protocol", bundle: resourceBundle)

    /// The "SCREAMING_SNAKE" asset catalog image resource.
    static let SCREAMING_SNAKE = DeveloperToolsSupport.ImageResource(name: "SCREAMING_SNAKE", bundle: resourceBundle)

    /// The "Self" asset catalog image resource.
    static let `self` = DeveloperToolsSupport.ImageResource(name: "Self", bundle: resourceBundle)

    /// The "Title Case Name" asset catalog image resource.
    static let titleCaseName = DeveloperToolsSupport.ImageResource(name: "Title Case Name", bundle: resourceBundle)

    /// The "Type2" asset catalog image resource.
    static let type2 = DeveloperToolsSupport.ImageResource(name: "Type2", bundle: resourceBundle)

    /// The "UIColor" asset catalog image resource.
    static let UI = DeveloperToolsSupport.ImageResource(name: "UIColor", bundle: resourceBundle)

    /// The "Version2Beta" asset catalog image resource.
    static let version2Beta = DeveloperToolsSupport.ImageResource(name: "Version2Beta", bundle: resourceBundle)

    #warning("The \"_\" image asset name resolves to an empty symbol. Try renaming the asset.")

    /// The "a" asset catalog image resource.
    static let a = DeveloperToolsSupport.ImageResource(name: "a", bundle: resourceBundle)

    /// The "a  b" asset catalog image resource.
    static let aB = DeveloperToolsSupport.ImageResource(name: "a  b", bundle: resourceBundle)

    /// The "a12" asset catalog image resource.
    static let a12 = DeveloperToolsSupport.ImageResource(name: "a12", bundle: resourceBundle)

    /// The "a1B" asset catalog image resource.
    static let a1B = DeveloperToolsSupport.ImageResource(name: "a1B", bundle: resourceBundle)

    /// The "a1b2" asset catalog image resource.
    static let a1B2 = DeveloperToolsSupport.ImageResource(name: "a1b2", bundle: resourceBundle)

    #warning("The \"aB\" image asset name resolves to the symbol \"aB\" which already exists. Try renaming the asset.")

    /// The "aBC" asset catalog image resource.
    static let aBC = DeveloperToolsSupport.ImageResource(name: "aBC", bundle: resourceBundle)

    #warning("The \"a__b\" image asset name resolves to the symbol \"aB\" which already exists. Try renaming the asset.")

    /// The "abcDEFghi" asset catalog image resource.
    static let abcDEFghi = DeveloperToolsSupport.ImageResource(name: "abcDEFghi", bundle: resourceBundle)

    /// The "abc_DEF" asset catalog image resource.
    static let abcDEF = DeveloperToolsSupport.ImageResource(name: "abc_DEF", bundle: resourceBundle)

    /// The "actor" asset catalog image resource.
    static let actor = DeveloperToolsSupport.ImageResource(name: "actor", bundle: resourceBundle)

    /// The "arm64e" asset catalog image resource.
    static let arm64E = DeveloperToolsSupport.ImageResource(name: "arm64e", bundle: resourceBundle)

    /// The "as" asset catalog image resource.
    static let `as` = DeveloperToolsSupport.ImageResource(name: "as", bundle: resourceBundle)

    /// The "associatedtype" asset catalog image resource.
    static let `associatedtype` = DeveloperToolsSupport.ImageResource(name: "associatedtype", bundle: resourceBundle)

    /// The "async" asset catalog image resource.
    static let async = DeveloperToolsSupport.ImageResource(name: "async", bundle: resourceBundle)

    /// The "await" asset catalog image resource.
    static let await = DeveloperToolsSupport.ImageResource(name: "await", bundle: resourceBundle)

    #warning("The \"blueImage\" image asset name resolves to the symbol \"blue\" which already exists. Try renaming the asset.")

    /// The "borrowing" asset catalog image resource.
    static let borrowing = DeveloperToolsSupport.ImageResource(name: "borrowing", bundle: resourceBundle)

    /// The "break" asset catalog image resource.
    static let `break` = DeveloperToolsSupport.ImageResource(name: "break", bundle: resourceBundle)

    /// The "camel_Case_Name" asset catalog image resource.
    static let camelCaseName = DeveloperToolsSupport.ImageResource(name: "camel_Case_Name", bundle: resourceBundle)

    /// The "case" asset catalog image resource.
    static let `case` = DeveloperToolsSupport.ImageResource(name: "case", bundle: resourceBundle)

    /// The "catch" asset catalog image resource.
    static let `catch` = DeveloperToolsSupport.ImageResource(name: "catch", bundle: resourceBundle)

    /// The "consume" asset catalog image resource.
    static let consume = DeveloperToolsSupport.ImageResource(name: "consume", bundle: resourceBundle)

    /// The "consuming" asset catalog image resource.
    static let consuming = DeveloperToolsSupport.ImageResource(name: "consuming", bundle: resourceBundle)

    /// The "continue" asset catalog image resource.
    static let `continue` = DeveloperToolsSupport.ImageResource(name: "continue", bundle: resourceBundle)

    /// The "convenience" asset catalog image resource.
    static let convenience = DeveloperToolsSupport.ImageResource(name: "convenience", bundle: resourceBundle)

    /// The "copy" asset catalog image resource.
    static let copy = DeveloperToolsSupport.ImageResource(name: "copy", bundle: resourceBundle)

    /// The "defer" asset catalog image resource.
    static let `defer` = DeveloperToolsSupport.ImageResource(name: "defer", bundle: resourceBundle)

    /// The "deinit" asset catalog image resource.
    static let `deinit` = DeveloperToolsSupport.ImageResource(name: "deinit", bundle: resourceBundle)

    /// The "didSet" asset catalog image resource.
    static let didSet = DeveloperToolsSupport.ImageResource(name: "didSet", bundle: resourceBundle)

    /// The "do" asset catalog image resource.
    static let `do` = DeveloperToolsSupport.ImageResource(name: "do", bundle: resourceBundle)

    /// The "dynamic" asset catalog image resource.
    static let dynamic = DeveloperToolsSupport.ImageResource(name: "dynamic", bundle: resourceBundle)

    /// The "else" asset catalog image resource.
    static let `else` = DeveloperToolsSupport.ImageResource(name: "else", bundle: resourceBundle)

    /// The "enum" asset catalog image resource.
    static let `enum` = DeveloperToolsSupport.ImageResource(name: "enum", bundle: resourceBundle)

    /// The "extension" asset catalog image resource.
    static let `extension` = DeveloperToolsSupport.ImageResource(name: "extension", bundle: resourceBundle)

    /// The "fallthrough" asset catalog image resource.
    static let `fallthrough` = DeveloperToolsSupport.ImageResource(name: "fallthrough", bundle: resourceBundle)

    /// The "false" asset catalog image resource.
    static let `false` = DeveloperToolsSupport.ImageResource(name: "false", bundle: resourceBundle)

    /// The "fileprivate" asset catalog image resource.
    static let `fileprivate` = DeveloperToolsSupport.ImageResource(name: "fileprivate", bundle: resourceBundle)

    /// The "final" asset catalog image resource.
    static let final = DeveloperToolsSupport.ImageResource(name: "final", bundle: resourceBundle)

    /// The "for" asset catalog image resource.
    static let `for` = DeveloperToolsSupport.ImageResource(name: "for", bundle: resourceBundle)

    /// The "func" asset catalog image resource.
    static let `func` = DeveloperToolsSupport.ImageResource(name: "func", bundle: resourceBundle)

    /// The "get" asset catalog image resource.
    static let get = DeveloperToolsSupport.ImageResource(name: "get", bundle: resourceBundle)

    /// The "guard" asset catalog image resource.
    static let `guard` = DeveloperToolsSupport.ImageResource(name: "guard", bundle: resourceBundle)

    /// The "iOS17" asset catalog image resource.
    static let iOS17 = DeveloperToolsSupport.ImageResource(name: "iOS17", bundle: resourceBundle)

    /// The "iOS17Icon" asset catalog image resource.
    static let iOS17Icon = DeveloperToolsSupport.ImageResource(name: "iOS17Icon", bundle: resourceBundle)

    /// The "iPad" asset catalog image resource.
    static let iPad = DeveloperToolsSupport.ImageResource(name: "iPad", bundle: resourceBundle)

    /// The "iPadPro" asset catalog image resource.
    static let iPadPro = DeveloperToolsSupport.ImageResource(name: "iPadPro", bundle: resourceBundle)

    /// The "iPadPro12" asset catalog image resource.
    static let iPadPro12 = DeveloperToolsSupport.ImageResource(name: "iPadPro12", bundle: resourceBundle)

    /// The "if" asset catalog image resource.
    static let `if` = DeveloperToolsSupport.ImageResource(name: "if", bundle: resourceBundle)

    /// The "imageImage" asset catalog image resource.
    static let image = DeveloperToolsSupport.ImageResource(name: "imageImage", bundle: resourceBundle)

    /// The "import" asset catalog image resource.
    static let `import` = DeveloperToolsSupport.ImageResource(name: "import", bundle: resourceBundle)

    /// The "in" asset catalog image resource.
    static let `in` = DeveloperToolsSupport.ImageResource(name: "in", bundle: resourceBundle)

    /// The "indirect" asset catalog image resource.
    static let indirect = DeveloperToolsSupport.ImageResource(name: "indirect", bundle: resourceBundle)

    /// The "infix" asset catalog image resource.
    static let infix = DeveloperToolsSupport.ImageResource(name: "infix", bundle: resourceBundle)

    /// The "inout" asset catalog image resource.
    static let `inout` = DeveloperToolsSupport.ImageResource(name: "inout", bundle: resourceBundle)

    /// The "internal" asset catalog image resource.
    static let `internal` = DeveloperToolsSupport.ImageResource(name: "internal", bundle: resourceBundle)

    /// The "is" asset catalog image resource.
    static let `is` = DeveloperToolsSupport.ImageResource(name: "is", bundle: resourceBundle)

    /// The "kebab-case-name" asset catalog image resource.
    static let kebabCaseName = DeveloperToolsSupport.ImageResource(name: "kebab-case-name", bundle: resourceBundle)

    /// The "lazy" asset catalog image resource.
    static let lazy = DeveloperToolsSupport.ImageResource(name: "lazy", bundle: resourceBundle)

    /// The "let" asset catalog image resource.
    static let `let` = DeveloperToolsSupport.ImageResource(name: "let", bundle: resourceBundle)

    /// The "lower case name" asset catalog image resource.
    static let lowerCaseName = DeveloperToolsSupport.ImageResource(name: "lower case name", bundle: resourceBundle)

    /// The "macOS" asset catalog image resource.
    static let macOS = DeveloperToolsSupport.ImageResource(name: "macOS", bundle: resourceBundle)

    /// The "macro" asset catalog image resource.
    static let macro = DeveloperToolsSupport.ImageResource(name: "macro", bundle: resourceBundle)

    /// The "mutating" asset catalog image resource.
    static let mutating = DeveloperToolsSupport.ImageResource(name: "mutating", bundle: resourceBundle)

    /// The "name 1 name 2" asset catalog image resource.
    static let name1Name2 = DeveloperToolsSupport.ImageResource(name: "name 1 name 2", bundle: resourceBundle)

    #warning("The \"name1Name2\" image asset name resolves to the symbol \"name1Name2\" which already exists. Try renaming the asset.")

    /// The "nil" asset catalog image resource.
    static let `nil` = DeveloperToolsSupport.ImageResource(name: "nil", bundle: resourceBundle)

    /// The "none" asset catalog image resource.
    static let none = DeveloperToolsSupport.ImageResource(name: "none", bundle: resourceBundle)

    /// The "open" asset catalog image resource.
    static let open = DeveloperToolsSupport.ImageResource(name: "open", bundle: resourceBundle)

    /// The "operator" asset catalog image resource.
    static let `operator` = DeveloperToolsSupport.ImageResource(name: "operator", bundle: resourceBundle)

    /// The "optional" asset catalog image resource.
    static let optional = DeveloperToolsSupport.ImageResource(name: "optional", bundle: resourceBundle)

    /// The "override" asset catalog image resource.
    static let override = DeveloperToolsSupport.ImageResource(name: "override", bundle: resourceBundle)

    /// The "package" asset catalog image resource.
    static let package = DeveloperToolsSupport.ImageResource(name: "package", bundle: resourceBundle)

    /// The "pdf2png" asset catalog image resource.
    static let pdf2Png = DeveloperToolsSupport.ImageResource(name: "pdf2png", bundle: resourceBundle)

    /// The "photoImage" asset catalog image resource.
    static let photo = DeveloperToolsSupport.ImageResource(name: "photoImage", bundle: resourceBundle)

    /// The "postfix" asset catalog image resource.
    static let postfix = DeveloperToolsSupport.ImageResource(name: "postfix", bundle: resourceBundle)

    /// The "precedencegroup" asset catalog image resource.
    static let `precedencegroup` = DeveloperToolsSupport.ImageResource(name: "precedencegroup", bundle: resourceBundle)

    /// The "prefix" asset catalog image resource.
    static let prefix = DeveloperToolsSupport.ImageResource(name: "prefix", bundle: resourceBundle)

    /// The "public" asset catalog image resource.
    static let `public` = DeveloperToolsSupport.ImageResource(name: "public", bundle: resourceBundle)

    /// The "redColour" asset catalog image resource.
    static let redColour = DeveloperToolsSupport.ImageResource(name: "redColour", bundle: resourceBundle)

    /// The "repeat" asset catalog image resource.
    static let `repeat` = DeveloperToolsSupport.ImageResource(name: "repeat", bundle: resourceBundle)

    /// The "required" asset catalog image resource.
    static let required = DeveloperToolsSupport.ImageResource(name: "required", bundle: resourceBundle)

    /// The "resourceBundle" asset catalog image resource.
    static let resourceBundle = DeveloperToolsSupport.ImageResource(name: "resourceBundle", bundle: resourceBundle)

    /// The "rethrows" asset catalog image resource.
    static let `rethrows` = DeveloperToolsSupport.ImageResource(name: "rethrows", bundle: resourceBundle)

    /// The "return" asset catalog image resource.
    static let `return` = DeveloperToolsSupport.ImageResource(name: "return", bundle: resourceBundle)

    /// The "set" asset catalog image resource.
    static let set = DeveloperToolsSupport.ImageResource(name: "set", bundle: resourceBundle)

    /// The "some" asset catalog image resource.
    static let some = DeveloperToolsSupport.ImageResource(name: "some", bundle: resourceBundle)

    /// The "static" asset catalog image resource.
    static let `static` = DeveloperToolsSupport.ImageResource(name: "static", bundle: resourceBundle)

    /// The "struct" asset catalog image resource.
    static let `struct` = DeveloperToolsSupport.ImageResource(name: "struct", bundle: resourceBundle)

    /// The "subscript" asset catalog image resource.
    static let `subscript` = DeveloperToolsSupport.ImageResource(name: "subscript", bundle: resourceBundle)

    /// The "super" asset catalog image resource.
    static let `super` = DeveloperToolsSupport.ImageResource(name: "super", bundle: resourceBundle)

    /// The "switch" asset catalog image resource.
    static let `switch` = DeveloperToolsSupport.ImageResource(name: "switch", bundle: resourceBundle)

    /// The "throw" asset catalog image resource.
    static let `throw` = DeveloperToolsSupport.ImageResource(name: "throw", bundle: resourceBundle)

    /// The "throws" asset catalog image resource.
    static let `throws` = DeveloperToolsSupport.ImageResource(name: "throws", bundle: resourceBundle)

    /// The "trail-" asset catalog image resource.
    static let trail = DeveloperToolsSupport.ImageResource(name: "trail-", bundle: resourceBundle)

    /// The "true" asset catalog image resource.
    static let `true` = DeveloperToolsSupport.ImageResource(name: "true", bundle: resourceBundle)

    /// The "try" asset catalog image resource.
    static let `try` = DeveloperToolsSupport.ImageResource(name: "try", bundle: resourceBundle)

    /// The "tvOS" asset catalog image resource.
    static let tvOS = DeveloperToolsSupport.ImageResource(name: "tvOS", bundle: resourceBundle)

    /// The "typealias" asset catalog image resource.
    static let `typealias` = DeveloperToolsSupport.ImageResource(name: "typealias", bundle: resourceBundle)

    /// The "unowned" asset catalog image resource.
    static let unowned = DeveloperToolsSupport.ImageResource(name: "unowned", bundle: resourceBundle)

    /// The "v2" asset catalog image resource.
    static let v2 = DeveloperToolsSupport.ImageResource(name: "v2", bundle: resourceBundle)

    /// The "var" asset catalog image resource.
    static let `var` = DeveloperToolsSupport.ImageResource(name: "var", bundle: resourceBundle)

    /// The "watchOS" asset catalog image resource.
    static let watchOS = DeveloperToolsSupport.ImageResource(name: "watchOS", bundle: resourceBundle)

    /// The "weak" asset catalog image resource.
    static let weak = DeveloperToolsSupport.ImageResource(name: "weak", bundle: resourceBundle)

    /// The "where" asset catalog image resource.
    static let `where` = DeveloperToolsSupport.ImageResource(name: "where", bundle: resourceBundle)

    /// The "while" asset catalog image resource.
    static let `while` = DeveloperToolsSupport.ImageResource(name: "while", bundle: resourceBundle)

    /// The "willSet" asset catalog image resource.
    static let willSet = DeveloperToolsSupport.ImageResource(name: "willSet", bundle: resourceBundle)

    /// The "x2y" asset catalog image resource.
    static let x2Y = DeveloperToolsSupport.ImageResource(name: "x2y", bundle: resourceBundle)

    /// The "x86_64" asset catalog image resource.
    static let x8664 = DeveloperToolsSupport.ImageResource(name: "x86_64", bundle: resourceBundle)

}

