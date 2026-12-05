import Foundation
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif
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

    /// The "1stColor" asset catalog color resource.
    static let _1St = DeveloperToolsSupport.ColorResource(name: "1stColor", bundle: resourceBundle)

    /// The "ALLCAPS" asset catalog color resource.
    static let ALLCAPS = DeveloperToolsSupport.ColorResource(name: "ALLCAPS", bundle: resourceBundle)

    /// The "AccentColor" asset catalog color resource.
    static let accent = DeveloperToolsSupport.ColorResource(name: "AccentColor", bundle: resourceBundle)

    /// The "Color" asset catalog color resource.
    static let color = DeveloperToolsSupport.ColorResource(name: "Color", bundle: resourceBundle)

    /// The "Default" asset catalog color resource.
    static let `default` = DeveloperToolsSupport.ColorResource(name: "Default", bundle: resourceBundle)

    /// The "HTMLAndCSS" asset catalog color resource.
    static let htmlAndCSS = DeveloperToolsSupport.ColorResource(name: "HTMLAndCSS", bundle: resourceBundle)

    /// The "Icons" asset catalog resource namespace.
    enum Icons {

        /// The "Icons/tint" asset catalog color resource.
        static let tint = DeveloperToolsSupport.ColorResource(name: "Icons/tint", bundle: resourceBundle)

    }

    /// The "Type" asset catalog color resource.
    static let type = DeveloperToolsSupport.ColorResource(name: "Type", bundle: resourceBundle)

    /// The "URLColor" asset catalog color resource.
    static let URL = DeveloperToolsSupport.ColorResource(name: "URLColor", bundle: resourceBundle)

    /// The "__under" asset catalog color resource.
    static let under = DeveloperToolsSupport.ColorResource(name: "__under", bundle: resourceBundle)

    /// The "alpha" asset catalog color resource.
    static let alpha = DeveloperToolsSupport.ColorResource(name: "alpha", bundle: resourceBundle)

    /// The "brand" asset catalog color resource.
    static let brand = DeveloperToolsSupport.ColorResource(name: "brand", bundle: resourceBundle)

    /// The "brand red" asset catalog color resource.
    static let brandRed = DeveloperToolsSupport.ColorResource(name: "brand red", bundle: resourceBundle)

    /// The "brand-blue" asset catalog color resource.
    static let brandBlue = DeveloperToolsSupport.ColorResource(name: "brand-blue", bundle: resourceBundle)

    /// The "class" asset catalog color resource.
    static let `class` = DeveloperToolsSupport.ColorResource(name: "class", bundle: resourceBundle)

    /// The "emoji😀" asset catalog color resource.
    static let emoji = DeveloperToolsSupport.ColorResource(name: "emoji😀", bundle: resourceBundle)

    /// The "iPhoneTint" asset catalog color resource.
    static let iPhoneTint = DeveloperToolsSupport.ColorResource(name: "iPhoneTint", bundle: resourceBundle)

    /// The "init" asset catalog color resource.
    static let `init` = DeveloperToolsSupport.ColorResource(name: "init", bundle: resourceBundle)

    /// The "my.color" asset catalog color resource.
    static let my = DeveloperToolsSupport.ColorResource(name: "my.color", bundle: resourceBundle)

    /// The "onlyColor" asset catalog color resource.
    static let only = DeveloperToolsSupport.ColorResource(name: "onlyColor", bundle: resourceBundle)

    /// The "plainColor" asset catalog color resource.
    static let plain = DeveloperToolsSupport.ColorResource(name: "plainColor", bundle: resourceBundle)

    /// The "red" asset catalog color resource.
    static let red = DeveloperToolsSupport.ColorResource(name: "red", bundle: resourceBundle)

    /// The "second" asset catalog color resource.
    static let second = DeveloperToolsSupport.ColorResource(name: "second", bundle: resourceBundle)

    /// The "self" asset catalog color resource.
    static let `self` = DeveloperToolsSupport.ColorResource(name: "self", bundle: resourceBundle)

    /// The "snake_case_color" asset catalog color resource.
    static let snakeCase = DeveloperToolsSupport.ColorResource(name: "snake_case_color", bundle: resourceBundle)

    /// The "white space " asset catalog color resource.
    static let whiteSpace = DeveloperToolsSupport.ColorResource(name: "white space ", bundle: resourceBundle)

    /// The "x" asset catalog color resource.
    static let x = DeveloperToolsSupport.ColorResource(name: "x", bundle: resourceBundle)

    /// The "Æsir" asset catalog color resource.
    static let æsir = DeveloperToolsSupport.ColorResource(name: "Æsir", bundle: resourceBundle)

    /// The "Ünïcödé" asset catalog color resource.
    static let ünïcödé = DeveloperToolsSupport.ColorResource(name: "Ünïcödé", bundle: resourceBundle)

}

// MARK: - Image Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ImageResource {

    /// The "123" asset catalog image resource.
    static let _123 = DeveloperToolsSupport.ImageResource(name: "123", bundle: resourceBundle)

    /// The "ABCDefGHI" asset catalog image resource.
    static let abcDefGHI = DeveloperToolsSupport.ImageResource(name: "ABCDefGHI", bundle: resourceBundle)

    /// The "HTTPSImage" asset catalog image resource.
    static let HTTPS = DeveloperToolsSupport.ImageResource(name: "HTTPSImage", bundle: resourceBundle)

    /// The "IDs" asset catalog image resource.
    static let iDs = DeveloperToolsSupport.ImageResource(name: "IDs", bundle: resourceBundle)

    /// The "Icons" asset catalog resource namespace.
    enum Icons {

        /// The "Icons/Sub" asset catalog resource namespace.
        enum Sub {

            /// The "Icons/Sub/deep" asset catalog image resource.
            static let deep = DeveloperToolsSupport.ImageResource(name: "Icons/Sub/deep", bundle: resourceBundle)

        }

        /// The "Icons/arrow" asset catalog image resource.
        static let arrow = DeveloperToolsSupport.ImageResource(name: "Icons/arrow", bundle: resourceBundle)

    }

    /// The "Image" asset catalog image resource.
    static let image = DeveloperToolsSupport.ImageResource(name: "Image", bundle: resourceBundle)

    /// The "PDF2PNG" asset catalog image resource.
    static let PDF_2_PNG = DeveloperToolsSupport.ImageResource(name: "PDF2PNG", bundle: resourceBundle)

    /// The "Photo2" asset catalog image resource.
    static let photo2 = DeveloperToolsSupport.ImageResource(name: "Photo2", bundle: resourceBundle)

    /// The "URL" asset catalog image resource.
    static let URL = DeveloperToolsSupport.ImageResource(name: "URL", bundle: resourceBundle)

    /// The "_private" asset catalog image resource.
    static let `private` = DeveloperToolsSupport.ImageResource(name: "_private", bundle: resourceBundle)

    /// The "a.b.c" asset catalog image resource.
    static let aBC = DeveloperToolsSupport.ImageResource(name: "a.b.c", bundle: resourceBundle)

    /// The "brand" asset catalog image resource.
    static let brand = DeveloperToolsSupport.ImageResource(name: "brand", bundle: resourceBundle)

    /// The "camelCase" asset catalog image resource.
    static let camelCase = DeveloperToolsSupport.ImageResource(name: "camelCase", bundle: resourceBundle)

    /// The "default" asset catalog image resource.
    static let `default` = DeveloperToolsSupport.ImageResource(name: "default", bundle: resourceBundle)

    /// The "hero" asset catalog image resource.
    static let hero = DeveloperToolsSupport.ImageResource(name: "hero", bundle: resourceBundle)

    /// The "iPhoneImage" asset catalog image resource.
    static let iPhone = DeveloperToolsSupport.ImageResource(name: "iPhoneImage", bundle: resourceBundle)

    /// The "image-with-dash" asset catalog image resource.
    static let imageWithDash = DeveloperToolsSupport.ImageResource(name: "image-with-dash", bundle: resourceBundle)

    /// The "inner" asset catalog image resource.
    static let inner = DeveloperToolsSupport.ImageResource(name: "inner", bundle: resourceBundle)

    /// The "photo" asset catalog image resource.
    static let photo = DeveloperToolsSupport.ImageResource(name: "photo", bundle: resourceBundle)

    #warning("The \"photo 2\" image asset name resolves to the symbol \"photo2\" which already exists. Try renaming the asset.")

    /// The "red" asset catalog image resource.
    static let red = DeveloperToolsSupport.ImageResource(name: "red", bundle: resourceBundle)

    /// The "system" asset catalog image resource.
    static let system = DeveloperToolsSupport.ImageResource(name: "system", bundle: resourceBundle)

    /// The "zeta" asset catalog image resource.
    static let zeta = DeveloperToolsSupport.ImageResource(name: "zeta", bundle: resourceBundle)

    /// The "Ünïcödé2" asset catalog image resource.
    static let ünïcödé2 = DeveloperToolsSupport.ImageResource(name: "Ünïcödé2", bundle: resourceBundle)

}

// MARK: - Color Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    /// The "1stColor" asset catalog color.
    static var _1St: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: ._1St)
#else
        .init()
#endif
    }

    /// The "ALLCAPS" asset catalog color.
    static var ALLCAPS: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .ALLCAPS)
#else
        .init()
#endif
    }

    /// The "AccentColor" asset catalog color.
    static var accent: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .accent)
#else
        .init()
#endif
    }

    /// The "Color" asset catalog color.
    static var color: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .color)
#else
        .init()
#endif
    }

    /// The "Default" asset catalog color.
    static var `default`: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .`default`)
#else
        .init()
#endif
    }

    /// The "HTMLAndCSS" asset catalog color.
    static var htmlAndCSS: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .htmlAndCSS)
#else
        .init()
#endif
    }

    /// The "Icons" asset catalog resource namespace.
    enum Icons {

        /// The "Icons/tint" asset catalog color.
        static var tint: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
            .init(resource: .Icons.tint)
#else
            .init()
#endif
        }

    }

    /// The "Type" asset catalog color.
    static var type: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .type)
#else
        .init()
#endif
    }

    /// The "URLColor" asset catalog color.
    static var URL: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .URL)
#else
        .init()
#endif
    }

    /// The "__under" asset catalog color.
    static var under: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .under)
#else
        .init()
#endif
    }

    /// The "alpha" asset catalog color.
    static var alpha: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .alpha)
#else
        .init()
#endif
    }

    /// The "brand" asset catalog color.
    static var brand: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .brand)
#else
        .init()
#endif
    }

    /// The "brand red" asset catalog color.
    static var brandRed: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .brandRed)
#else
        .init()
#endif
    }

    /// The "brand-blue" asset catalog color.
    static var brandBlue: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .brandBlue)
#else
        .init()
#endif
    }

    /// The "class" asset catalog color.
    static var `class`: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .`class`)
#else
        .init()
#endif
    }

    /// The "emoji😀" asset catalog color.
    static var emoji: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .emoji)
#else
        .init()
#endif
    }

    /// The "iPhoneTint" asset catalog color.
    static var iPhoneTint: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .iPhoneTint)
#else
        .init()
#endif
    }

    /// The "init" asset catalog color.
    static var `init`: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .`init`)
#else
        .init()
#endif
    }

    /// The "my.color" asset catalog color.
    static var my: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .my)
#else
        .init()
#endif
    }

    /// The "onlyColor" asset catalog color.
    static var only: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .only)
#else
        .init()
#endif
    }

    /// The "plainColor" asset catalog color.
    static var plain: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plain)
#else
        .init()
#endif
    }

    #warning("The \"red\" color asset name resolves to a conflicting NSColor symbol \"red\". Try renaming the asset.")

    /// The "second" asset catalog color.
    static var second: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .second)
#else
        .init()
#endif
    }

    /// The "self" asset catalog color.
    static var `self`: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .`self`)
#else
        .init()
#endif
    }

    /// The "snake_case_color" asset catalog color.
    static var snakeCase: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .snakeCase)
#else
        .init()
#endif
    }

    /// The "white space " asset catalog color.
    static var whiteSpace: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .whiteSpace)
#else
        .init()
#endif
    }

    /// The "x" asset catalog color.
    static var x: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .x)
#else
        .init()
#endif
    }

    /// The "Æsir" asset catalog color.
    static var æsir: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .æsir)
#else
        .init()
#endif
    }

    /// The "Ünïcödé" asset catalog color.
    static var ünïcödé: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .ünïcödé)
#else
        .init()
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    /// The "1stColor" asset catalog color.
    static var _1St: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: ._1St)
#else
        .init()
#endif
    }

    /// The "ALLCAPS" asset catalog color.
    static var ALLCAPS: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .ALLCAPS)
#else
        .init()
#endif
    }

    /// The "AccentColor" asset catalog color.
    static var accent: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .accent)
#else
        .init()
#endif
    }

    /// The "Color" asset catalog color.
    static var color: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .color)
#else
        .init()
#endif
    }

    /// The "Default" asset catalog color.
    static var `default`: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .`default`)
#else
        .init()
#endif
    }

    /// The "HTMLAndCSS" asset catalog color.
    static var htmlAndCSS: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .htmlAndCSS)
#else
        .init()
#endif
    }

    /// The "Icons" asset catalog resource namespace.
    enum Icons {

        /// The "Icons/tint" asset catalog color.
        static var tint: UIKit.UIColor {
#if !os(watchOS)
            .init(resource: .Icons.tint)
#else
            .init()
#endif
        }

    }

    /// The "Type" asset catalog color.
    static var type: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .type)
#else
        .init()
#endif
    }

    /// The "URLColor" asset catalog color.
    static var URL: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .URL)
#else
        .init()
#endif
    }

    /// The "__under" asset catalog color.
    static var under: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .under)
#else
        .init()
#endif
    }

    /// The "alpha" asset catalog color.
    static var alpha: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .alpha)
#else
        .init()
#endif
    }

    /// The "brand" asset catalog color.
    static var brand: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .brand)
#else
        .init()
#endif
    }

    /// The "brand red" asset catalog color.
    static var brandRed: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .brandRed)
#else
        .init()
#endif
    }

    /// The "brand-blue" asset catalog color.
    static var brandBlue: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .brandBlue)
#else
        .init()
#endif
    }

    /// The "class" asset catalog color.
    static var `class`: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .`class`)
#else
        .init()
#endif
    }

    /// The "emoji😀" asset catalog color.
    static var emoji: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .emoji)
#else
        .init()
#endif
    }

    /// The "iPhoneTint" asset catalog color.
    static var iPhoneTint: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .iPhoneTint)
#else
        .init()
#endif
    }

    /// The "init" asset catalog color.
    static var `init`: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .`init`)
#else
        .init()
#endif
    }

    /// The "my.color" asset catalog color.
    static var my: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .my)
#else
        .init()
#endif
    }

    /// The "onlyColor" asset catalog color.
    static var only: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .only)
#else
        .init()
#endif
    }

    /// The "plainColor" asset catalog color.
    static var plain: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .plain)
#else
        .init()
#endif
    }

    #warning("The \"red\" color asset name resolves to a conflicting UIColor symbol \"red\". Try renaming the asset.")

    /// The "second" asset catalog color.
    static var second: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .second)
#else
        .init()
#endif
    }

    /// The "self" asset catalog color.
    static var `self`: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .`self`)
#else
        .init()
#endif
    }

    /// The "snake_case_color" asset catalog color.
    static var snakeCase: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .snakeCase)
#else
        .init()
#endif
    }

    /// The "white space " asset catalog color.
    static var whiteSpace: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .whiteSpace)
#else
        .init()
#endif
    }

    /// The "x" asset catalog color.
    static var x: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .x)
#else
        .init()
#endif
    }

    /// The "Æsir" asset catalog color.
    static var æsir: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .æsir)
#else
        .init()
#endif
    }

    /// The "Ünïcödé" asset catalog color.
    static var ünïcödé: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .ünïcödé)
#else
        .init()
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

    /// The "1stColor" asset catalog color.
    static var _1St: SwiftUI.Color { .init(._1St) }

    /// The "ALLCAPS" asset catalog color.
    static var ALLCAPS: SwiftUI.Color { .init(.ALLCAPS) }

    /// The "AccentColor" asset catalog color.
    static var accent: SwiftUI.Color { .init(.accent) }

    /// The "Color" asset catalog color.
    static var color: SwiftUI.Color { .init(.color) }

    /// The "Default" asset catalog color.
    static var `default`: SwiftUI.Color { .init(.`default`) }

    /// The "HTMLAndCSS" asset catalog color.
    static var htmlAndCSS: SwiftUI.Color { .init(.htmlAndCSS) }

    /// The "Icons" asset catalog resource namespace.
    enum Icons {

        /// The "Icons/tint" asset catalog color.
        static var tint: SwiftUI.Color { .init(.Icons.tint) }

    }

    /// The "Type" asset catalog color.
    static var type: SwiftUI.Color { .init(.type) }

    /// The "URLColor" asset catalog color.
    static var URL: SwiftUI.Color { .init(.URL) }

    /// The "__under" asset catalog color.
    static var under: SwiftUI.Color { .init(.under) }

    /// The "alpha" asset catalog color.
    static var alpha: SwiftUI.Color { .init(.alpha) }

    /// The "brand" asset catalog color.
    static var brand: SwiftUI.Color { .init(.brand) }

    /// The "brand red" asset catalog color.
    static var brandRed: SwiftUI.Color { .init(.brandRed) }

    /// The "brand-blue" asset catalog color.
    static var brandBlue: SwiftUI.Color { .init(.brandBlue) }

    /// The "class" asset catalog color.
    static var `class`: SwiftUI.Color { .init(.`class`) }

    /// The "emoji😀" asset catalog color.
    static var emoji: SwiftUI.Color { .init(.emoji) }

    /// The "iPhoneTint" asset catalog color.
    static var iPhoneTint: SwiftUI.Color { .init(.iPhoneTint) }

    /// The "init" asset catalog color.
    static var `init`: SwiftUI.Color { .init(.`init`) }

    /// The "my.color" asset catalog color.
    static var my: SwiftUI.Color { .init(.my) }

    /// The "onlyColor" asset catalog color.
    static var only: SwiftUI.Color { .init(.only) }

    /// The "plainColor" asset catalog color.
    static var plain: SwiftUI.Color { .init(.plain) }

    #warning("The \"red\" color asset name resolves to a conflicting Color symbol \"red\". Try renaming the asset.")

    /// The "second" asset catalog color.
    static var second: SwiftUI.Color { .init(.second) }

    /// The "self" asset catalog color.
    static var `self`: SwiftUI.Color { .init(.`self`) }

    /// The "snake_case_color" asset catalog color.
    static var snakeCase: SwiftUI.Color { .init(.snakeCase) }

    /// The "white space " asset catalog color.
    static var whiteSpace: SwiftUI.Color { .init(.whiteSpace) }

    /// The "x" asset catalog color.
    static var x: SwiftUI.Color { .init(.x) }

    /// The "Æsir" asset catalog color.
    static var æsir: SwiftUI.Color { .init(.æsir) }

    /// The "Ünïcödé" asset catalog color.
    static var ünïcödé: SwiftUI.Color { .init(.ünïcödé) }

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    /// The "1stColor" asset catalog color.
    static var _1St: SwiftUI.Color { .init(._1St) }

    /// The "ALLCAPS" asset catalog color.
    static var ALLCAPS: SwiftUI.Color { .init(.ALLCAPS) }

    /// The "AccentColor" asset catalog color.
    static var accent: SwiftUI.Color { .init(.accent) }

    /// The "Color" asset catalog color.
    static var color: SwiftUI.Color { .init(.color) }

    /// The "Default" asset catalog color.
    static var `default`: SwiftUI.Color { .init(.`default`) }

    /// The "HTMLAndCSS" asset catalog color.
    static var htmlAndCSS: SwiftUI.Color { .init(.htmlAndCSS) }

    /// The "Type" asset catalog color.
    static var type: SwiftUI.Color { .init(.type) }

    /// The "URLColor" asset catalog color.
    static var URL: SwiftUI.Color { .init(.URL) }

    /// The "__under" asset catalog color.
    static var under: SwiftUI.Color { .init(.under) }

    /// The "alpha" asset catalog color.
    static var alpha: SwiftUI.Color { .init(.alpha) }

    /// The "brand" asset catalog color.
    static var brand: SwiftUI.Color { .init(.brand) }

    /// The "brand red" asset catalog color.
    static var brandRed: SwiftUI.Color { .init(.brandRed) }

    /// The "brand-blue" asset catalog color.
    static var brandBlue: SwiftUI.Color { .init(.brandBlue) }

    /// The "class" asset catalog color.
    static var `class`: SwiftUI.Color { .init(.`class`) }

    /// The "emoji😀" asset catalog color.
    static var emoji: SwiftUI.Color { .init(.emoji) }

    /// The "iPhoneTint" asset catalog color.
    static var iPhoneTint: SwiftUI.Color { .init(.iPhoneTint) }

    /// The "init" asset catalog color.
    static var `init`: SwiftUI.Color { .init(.`init`) }

    /// The "my.color" asset catalog color.
    static var my: SwiftUI.Color { .init(.my) }

    /// The "onlyColor" asset catalog color.
    static var only: SwiftUI.Color { .init(.only) }

    /// The "plainColor" asset catalog color.
    static var plain: SwiftUI.Color { .init(.plain) }

    /// The "second" asset catalog color.
    static var second: SwiftUI.Color { .init(.second) }

    /// The "self" asset catalog color.
    static var `self`: SwiftUI.Color { .init(.`self`) }

    /// The "snake_case_color" asset catalog color.
    static var snakeCase: SwiftUI.Color { .init(.snakeCase) }

    /// The "white space " asset catalog color.
    static var whiteSpace: SwiftUI.Color { .init(.whiteSpace) }

    /// The "x" asset catalog color.
    static var x: SwiftUI.Color { .init(.x) }

    /// The "Æsir" asset catalog color.
    static var æsir: SwiftUI.Color { .init(.æsir) }

    /// The "Ünïcödé" asset catalog color.
    static var ünïcödé: SwiftUI.Color { .init(.ünïcödé) }

}
#endif

// MARK: - Image Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    /// The "123" asset catalog image.
    static var _123: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: ._123)
#else
        .init()
#endif
    }

    /// The "ABCDefGHI" asset catalog image.
    static var abcDefGHI: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .abcDefGHI)
#else
        .init()
#endif
    }

    /// The "HTTPSImage" asset catalog image.
    static var HTTPS: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .HTTPS)
#else
        .init()
#endif
    }

    /// The "IDs" asset catalog image.
    static var iDs: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .iDs)
#else
        .init()
#endif
    }

    /// The "Icons" asset catalog resource namespace.
    enum Icons {

        /// The "Icons/Sub" asset catalog resource namespace.
        enum Sub {

            /// The "Icons/Sub/deep" asset catalog image.
            static var deep: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
                .init(resource: .Icons.Sub.deep)
#else
                .init()
#endif
            }

        }

        /// The "Icons/arrow" asset catalog image.
        static var arrow: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
            .init(resource: .Icons.arrow)
#else
            .init()
#endif
        }

    }

    /// The "Image" asset catalog image.
    static var image: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .image)
#else
        .init()
#endif
    }

    /// The "PDF2PNG" asset catalog image.
    static var PDF_2_PNG: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .PDF_2_PNG)
#else
        .init()
#endif
    }

    /// The "Photo2" asset catalog image.
    static var photo2: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photo2)
#else
        .init()
#endif
    }

    /// The "URL" asset catalog image.
    static var URL: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .URL)
#else
        .init()
#endif
    }

    /// The "_private" asset catalog image.
    static var `private`: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .`private`)
#else
        .init()
#endif
    }

    /// The "a.b.c" asset catalog image.
    static var aBC: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .aBC)
#else
        .init()
#endif
    }

    /// The "brand" asset catalog image.
    static var brand: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .brand)
#else
        .init()
#endif
    }

    /// The "camelCase" asset catalog image.
    static var camelCase: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .camelCase)
#else
        .init()
#endif
    }

    /// The "default" asset catalog image.
    static var `default`: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .`default`)
#else
        .init()
#endif
    }

    /// The "hero" asset catalog image.
    static var hero: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .hero)
#else
        .init()
#endif
    }

    /// The "iPhoneImage" asset catalog image.
    static var iPhone: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .iPhone)
#else
        .init()
#endif
    }

    /// The "image-with-dash" asset catalog image.
    static var imageWithDash: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .imageWithDash)
#else
        .init()
#endif
    }

    /// The "inner" asset catalog image.
    static var inner: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .inner)
#else
        .init()
#endif
    }

    /// The "photo" asset catalog image.
    static var photo: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photo)
#else
        .init()
#endif
    }

    /// The "red" asset catalog image.
    static var red: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .red)
#else
        .init()
#endif
    }

    /// The "system" asset catalog image.
    static var system: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .system)
#else
        .init()
#endif
    }

    /// The "zeta" asset catalog image.
    static var zeta: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .zeta)
#else
        .init()
#endif
    }

    /// The "Ünïcödé2" asset catalog image.
    static var ünïcödé2: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .ünïcödé2)
#else
        .init()
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    /// The "123" asset catalog image.
    static var _123: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: ._123)
#else
        .init()
#endif
    }

    /// The "ABCDefGHI" asset catalog image.
    static var abcDefGHI: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .abcDefGHI)
#else
        .init()
#endif
    }

    /// The "HTTPSImage" asset catalog image.
    static var HTTPS: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .HTTPS)
#else
        .init()
#endif
    }

    /// The "IDs" asset catalog image.
    static var iDs: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .iDs)
#else
        .init()
#endif
    }

    /// The "Icons" asset catalog resource namespace.
    enum Icons {

        /// The "Icons/Sub" asset catalog resource namespace.
        enum Sub {

            /// The "Icons/Sub/deep" asset catalog image.
            static var deep: UIKit.UIImage {
#if !os(watchOS)
                .init(resource: .Icons.Sub.deep)
#else
                .init()
#endif
            }

        }

        /// The "Icons/arrow" asset catalog image.
        static var arrow: UIKit.UIImage {
#if !os(watchOS)
            .init(resource: .Icons.arrow)
#else
            .init()
#endif
        }

    }

    /// The "Image" asset catalog image.
    static var image: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .image)
#else
        .init()
#endif
    }

    /// The "PDF2PNG" asset catalog image.
    static var PDF_2_PNG: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .PDF_2_PNG)
#else
        .init()
#endif
    }

    /// The "Photo2" asset catalog image.
    static var photo2: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photo2)
#else
        .init()
#endif
    }

    /// The "URL" asset catalog image.
    static var URL: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .URL)
#else
        .init()
#endif
    }

    /// The "_private" asset catalog image.
    static var `private`: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .`private`)
#else
        .init()
#endif
    }

    /// The "a.b.c" asset catalog image.
    static var aBC: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .aBC)
#else
        .init()
#endif
    }

    /// The "brand" asset catalog image.
    static var brand: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .brand)
#else
        .init()
#endif
    }

    /// The "camelCase" asset catalog image.
    static var camelCase: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .camelCase)
#else
        .init()
#endif
    }

    /// The "default" asset catalog image.
    static var `default`: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .`default`)
#else
        .init()
#endif
    }

    /// The "hero" asset catalog image.
    static var hero: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .hero)
#else
        .init()
#endif
    }

    /// The "iPhoneImage" asset catalog image.
    static var iPhone: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .iPhone)
#else
        .init()
#endif
    }

    /// The "image-with-dash" asset catalog image.
    static var imageWithDash: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .imageWithDash)
#else
        .init()
#endif
    }

    /// The "inner" asset catalog image.
    static var inner: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .inner)
#else
        .init()
#endif
    }

    /// The "photo" asset catalog image.
    static var photo: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photo)
#else
        .init()
#endif
    }

    /// The "red" asset catalog image.
    static var red: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .red)
#else
        .init()
#endif
    }

    /// The "system" asset catalog image.
    static var system: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .system)
#else
        .init()
#endif
    }

    /// The "zeta" asset catalog image.
    static var zeta: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .zeta)
#else
        .init()
#endif
    }

    /// The "Ünïcödé2" asset catalog image.
    static var ünïcödé2: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .ünïcödé2)
#else
        .init()
#endif
    }

}
#endif

// MARK: - Thinnable Asset Support -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@available(watchOS, unavailable)
extension DeveloperToolsSupport.ColorResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if AppKit.NSColor(named: NSColor.Name(thinnableName), bundle: bundle) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIColor(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
#if !targetEnvironment(macCatalyst)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

    private init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    private init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}
#endif

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@available(watchOS, unavailable)
extension DeveloperToolsSupport.ImageResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if bundle.image(forResource: NSImage.Name(thinnableName)) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIImage(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ImageResource?) {
#if !targetEnvironment(macCatalyst)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ImageResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

