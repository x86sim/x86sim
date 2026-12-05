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

@available(iOS 11.0, macOS 10.13, tvOS 11.0, *)
extension ColorResource {

    /// The "1stColor" asset catalog color resource.
    static let _1St = ColorResource(name: "1stColor", bundle: resourceBundle)

    /// The "ALLCAPS" asset catalog color resource.
    static let ALLCAPS = ColorResource(name: "ALLCAPS", bundle: resourceBundle)

    /// The "AccentColor" asset catalog color resource.
    static let accent = ColorResource(name: "AccentColor", bundle: resourceBundle)

    /// The "Color" asset catalog color resource.
    static let color = ColorResource(name: "Color", bundle: resourceBundle)

    /// The "Default" asset catalog color resource.
    static let `default` = ColorResource(name: "Default", bundle: resourceBundle)

    /// The "HTMLAndCSS" asset catalog color resource.
    static let htmlAndCSS = ColorResource(name: "HTMLAndCSS", bundle: resourceBundle)

    /// The "Icons" asset catalog resource namespace.
    enum Icons {

        /// The "Icons/tint" asset catalog color resource.
        static let tint = ColorResource(name: "Icons/tint", bundle: resourceBundle)

    }

    /// The "Type" asset catalog color resource.
    static let type = ColorResource(name: "Type", bundle: resourceBundle)

    /// The "URLColor" asset catalog color resource.
    static let URL = ColorResource(name: "URLColor", bundle: resourceBundle)

    /// The "__under" asset catalog color resource.
    static let under = ColorResource(name: "__under", bundle: resourceBundle)

    /// The "brand" asset catalog color resource.
    static let brand = ColorResource(name: "brand", bundle: resourceBundle)

    /// The "brand red" asset catalog color resource.
    static let brandRed = ColorResource(name: "brand red", bundle: resourceBundle)

    /// The "brand-blue" asset catalog color resource.
    static let brandBlue = ColorResource(name: "brand-blue", bundle: resourceBundle)

    /// The "class" asset catalog color resource.
    static let `class` = ColorResource(name: "class", bundle: resourceBundle)

    /// The "emoji😀" asset catalog color resource.
    static let emoji = ColorResource(name: "emoji😀", bundle: resourceBundle)

    /// The "iPhoneTint" asset catalog color resource.
    static let iPhoneTint = ColorResource(name: "iPhoneTint", bundle: resourceBundle)

    /// The "init" asset catalog color resource.
    static let `init` = ColorResource(name: "init", bundle: resourceBundle)

    /// The "my.color" asset catalog color resource.
    static let my = ColorResource(name: "my.color", bundle: resourceBundle)

    /// The "plainColor" asset catalog color resource.
    static let plain = ColorResource(name: "plainColor", bundle: resourceBundle)

    /// The "red" asset catalog color resource.
    static let red = ColorResource(name: "red", bundle: resourceBundle)

    /// The "self" asset catalog color resource.
    static let `self` = ColorResource(name: "self", bundle: resourceBundle)

    /// The "snake_case_color" asset catalog color resource.
    static let snakeCase = ColorResource(name: "snake_case_color", bundle: resourceBundle)

    /// The "white space " asset catalog color resource.
    static let whiteSpace = ColorResource(name: "white space ", bundle: resourceBundle)

    /// The "x" asset catalog color resource.
    static let x = ColorResource(name: "x", bundle: resourceBundle)

    /// The "Æsir" asset catalog color resource.
    static let æsir = ColorResource(name: "Æsir", bundle: resourceBundle)

    /// The "Ünïcödé" asset catalog color resource.
    static let ünïcödé = ColorResource(name: "Ünïcödé", bundle: resourceBundle)

}

// MARK: - Image Symbols -

@available(iOS 11.0, macOS 10.7, tvOS 11.0, *)
extension ImageResource {

    /// The "123" asset catalog image resource.
    static let _123 = ImageResource(name: "123", bundle: resourceBundle)

    /// The "ABCDefGHI" asset catalog image resource.
    static let abcDefGHI = ImageResource(name: "ABCDefGHI", bundle: resourceBundle)

    /// The "HTTPSImage" asset catalog image resource.
    static let HTTPS = ImageResource(name: "HTTPSImage", bundle: resourceBundle)

    /// The "IDs" asset catalog image resource.
    static let iDs = ImageResource(name: "IDs", bundle: resourceBundle)

    /// The "Icons" asset catalog resource namespace.
    enum Icons {

        /// The "Icons/Sub" asset catalog resource namespace.
        enum Sub {

            /// The "Icons/Sub/deep" asset catalog image resource.
            static let deep = ImageResource(name: "Icons/Sub/deep", bundle: resourceBundle)

        }

        /// The "Icons/arrow" asset catalog image resource.
        static let arrow = ImageResource(name: "Icons/arrow", bundle: resourceBundle)

    }

    /// The "Image" asset catalog image resource.
    static let image = ImageResource(name: "Image", bundle: resourceBundle)

    /// The "PDF2PNG" asset catalog image resource.
    static let PDF_2_PNG = ImageResource(name: "PDF2PNG", bundle: resourceBundle)

    /// The "Photo2" asset catalog image resource.
    static let photo2 = ImageResource(name: "Photo2", bundle: resourceBundle)

    /// The "URL" asset catalog image resource.
    static let URL = ImageResource(name: "URL", bundle: resourceBundle)

    /// The "_private" asset catalog image resource.
    static let `private` = ImageResource(name: "_private", bundle: resourceBundle)

    /// The "a.b.c" asset catalog image resource.
    static let aBC = ImageResource(name: "a.b.c", bundle: resourceBundle)

    /// The "brand" asset catalog image resource.
    static let brand = ImageResource(name: "brand", bundle: resourceBundle)

    /// The "camelCase" asset catalog image resource.
    static let camelCase = ImageResource(name: "camelCase", bundle: resourceBundle)

    /// The "default" asset catalog image resource.
    static let `default` = ImageResource(name: "default", bundle: resourceBundle)

    /// The "hero" asset catalog image resource.
    static let hero = ImageResource(name: "hero", bundle: resourceBundle)

    /// The "iPhoneImage" asset catalog image resource.
    static let iPhone = ImageResource(name: "iPhoneImage", bundle: resourceBundle)

    /// The "image-with-dash" asset catalog image resource.
    static let imageWithDash = ImageResource(name: "image-with-dash", bundle: resourceBundle)

    /// The "inner" asset catalog image resource.
    static let inner = ImageResource(name: "inner", bundle: resourceBundle)

    /// The "photo" asset catalog image resource.
    static let photo = ImageResource(name: "photo", bundle: resourceBundle)

    #warning("The \"photo 2\" image asset name resolves to the symbol \"photo2\" which already exists. Try renaming the asset.")

    /// The "red" asset catalog image resource.
    static let red = ImageResource(name: "red", bundle: resourceBundle)

    /// The "system" asset catalog image resource.
    static let system = ImageResource(name: "system", bundle: resourceBundle)

    /// The "Ünïcödé2" asset catalog image resource.
    static let ünïcödé2 = ImageResource(name: "Ünïcödé2", bundle: resourceBundle)

}

// MARK: - Color Symbol Extensions -

#if canImport(AppKit)
@available(macOS 10.13, *)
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

    /// The "plainColor" asset catalog color.
    static var plain: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plain)
#else
        .init()
#endif
    }

    #warning("The \"red\" color asset name resolves to a conflicting NSColor symbol \"red\". Try renaming the asset.")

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
@available(iOS 11.0, tvOS 11.0, *)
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

    /// The "plainColor" asset catalog color.
    static var plain: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .plain)
#else
        .init()
#endif
    }

    #warning("The \"red\" color asset name resolves to a conflicting UIColor symbol \"red\". Try renaming the asset.")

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
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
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

    /// The "plainColor" asset catalog color.
    static var plain: SwiftUI.Color { .init(.plain) }

    #warning("The \"red\" color asset name resolves to a conflicting Color symbol \"red\". Try renaming the asset.")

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

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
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

    /// The "plainColor" asset catalog color.
    static var plain: SwiftUI.Color { .init(.plain) }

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
@available(macOS 10.7, *)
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
@available(iOS 11.0, tvOS 11.0, *)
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

@available(iOS 11.0, macOS 10.13, tvOS 11.0, *)
@available(watchOS, unavailable)
extension ColorResource {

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
@available(macOS 10.13, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    private convenience init?(thinnableResource: ColorResource?) {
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
@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    private convenience init?(thinnableResource: ColorResource?) {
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
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.Color {

    private init?(thinnableResource: ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    private init?(thinnableResource: ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}
#endif

@available(iOS 11.0, macOS 10.7, tvOS 11.0, *)
@available(watchOS, unavailable)
extension ImageResource {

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
@available(macOS 10.7, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    private convenience init?(thinnableResource: ImageResource?) {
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
@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    private convenience init?(thinnableResource: ImageResource?) {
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

// MARK: - Backwards Deployment Support -

/// A color resource.
struct ColorResource: Swift.Hashable, Swift.Sendable {

    /// An asset catalog color resource name.
    fileprivate let name: Swift.String

    /// An asset catalog color resource bundle.
    fileprivate let bundle: Foundation.Bundle

    /// Initialize a `ColorResource` with `name` and `bundle`.
    init(name: Swift.String, bundle: Foundation.Bundle) {
        self.name = name
        self.bundle = bundle
    }

}

/// An image resource.
struct ImageResource: Swift.Hashable, Swift.Sendable {

    /// An asset catalog image resource name.
    fileprivate let name: Swift.String

    /// An asset catalog image resource bundle.
    fileprivate let bundle: Foundation.Bundle

    /// Initialize an `ImageResource` with `name` and `bundle`.
    init(name: Swift.String, bundle: Foundation.Bundle) {
        self.name = name
        self.bundle = bundle
    }

}

#if canImport(AppKit)
@available(macOS 10.13, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    /// Initialize a `NSColor` with a color resource.
    convenience init(resource: ColorResource) {
        self.init(named: NSColor.Name(resource.name), bundle: resource.bundle)!
    }

}

protocol _ACResourceInitProtocol {}
extension AppKit.NSImage: _ACResourceInitProtocol {}

@available(macOS 10.7, *)
@available(macCatalyst, unavailable)
extension _ACResourceInitProtocol {

    /// Initialize a `NSImage` with an image resource.
    init(resource: ImageResource) {
        self = resource.bundle.image(forResource: NSImage.Name(resource.name))! as! Self
    }

}
#endif

#if canImport(UIKit)
@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    /// Initialize a `UIColor` with a color resource.
    convenience init(resource: ColorResource) {
#if !os(watchOS)
        self.init(named: resource.name, in: resource.bundle, compatibleWith: nil)!
#else
        self.init()
#endif
    }

}

@available(iOS 11.0, tvOS 11.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    /// Initialize a `UIImage` with an image resource.
    convenience init(resource: ImageResource) {
#if !os(watchOS)
        self.init(named: resource.name, in: resource.bundle, compatibleWith: nil)!
#else
        self.init()
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.Color {

    /// Initialize a `Color` with a color resource.
    init(_ resource: ColorResource) {
        self.init(resource.name, bundle: resource.bundle)
    }

}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.Image {

    /// Initialize an `Image` with an image resource.
    init(_ resource: ImageResource) {
        self.init(resource.name, bundle: resource.bundle)
    }

}
#endif