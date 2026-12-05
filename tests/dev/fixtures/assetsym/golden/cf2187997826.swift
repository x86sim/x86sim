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

    /// The "col_car" asset catalog color resource.
    @available(watchOS, unavailable)
    static let colCar = ColorResource(thinnableName: "col_car", bundle: resourceBundle)

    /// The "col_ipad" asset catalog color resource.
    @available(watchOS, unavailable)
    static let colIpad = ColorResource(thinnableName: "col_ipad", bundle: resourceBundle)

    /// The "col_iphone" asset catalog color resource.
    @available(watchOS, unavailable)
    static let colIphone = ColorResource(thinnableName: "col_iphone", bundle: resourceBundle)

    /// The "col_iphone_ipad" asset catalog color resource.
    static let colIphoneIpad = ColorResource(name: "col_iphone_ipad", bundle: resourceBundle)

    /// The "col_universal_ipad" asset catalog color resource.
    static let colUniversalIpad = ColorResource(name: "col_universal_ipad", bundle: resourceBundle)

    /// The "col_universal_mac" asset catalog color resource.
    static let colUniversalMac = ColorResource(name: "col_universal_mac", bundle: resourceBundle)

    /// The "col_universal_watch" asset catalog color resource.
    static let colUniversalWatch = ColorResource(name: "col_universal_watch", bundle: resourceBundle)

}

// MARK: - Image Symbols -

@available(iOS 11.0, macOS 10.7, tvOS 11.0, *)
extension ImageResource {

    /// The "img_ipad" asset catalog image resource.
    @available(watchOS, unavailable)
    static let imgIpad = ImageResource(thinnableName: "img_ipad", bundle: resourceBundle)

    /// The "img_iphone" asset catalog image resource.
    @available(watchOS, unavailable)
    static let imgIphone = ImageResource(thinnableName: "img_iphone", bundle: resourceBundle)

    /// The "img_iphone_ipad" asset catalog image resource.
    static let imgIphoneIpad = ImageResource(name: "img_iphone_ipad", bundle: resourceBundle)

    /// The "img_universal_ipad" asset catalog image resource.
    static let imgUniversalIpad = ImageResource(name: "img_universal_ipad", bundle: resourceBundle)

    /// The "img_universal_mac" asset catalog image resource.
    static let imgUniversalMac = ImageResource(name: "img_universal_mac", bundle: resourceBundle)

    /// The "img_universal_watch" asset catalog image resource.
    static let imgUniversalWatch = ImageResource(name: "img_universal_watch", bundle: resourceBundle)

    /// The "mem" asset catalog image resource.
    static let mem = ImageResource(name: "mem", bundle: resourceBundle)

    /// The "odr" asset catalog image resource.
    @available(watchOS, unavailable)
    static let odr = ImageResource(thinnableName: "odr", bundle: resourceBundle)

}

// MARK: - Color Symbol Extensions -

#if canImport(AppKit)
@available(macOS 10.13, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    /// The "col_car" asset catalog color.
    static var colCar: AppKit.NSColor? {
#if !targetEnvironment(macCatalyst)
        .init(thinnableResource: .colCar)
#else
        .init()
#endif
    }

    /// The "col_ipad" asset catalog color.
    static var colIpad: AppKit.NSColor? {
#if !targetEnvironment(macCatalyst)
        .init(thinnableResource: .colIpad)
#else
        .init()
#endif
    }

    /// The "col_iphone" asset catalog color.
    static var colIphone: AppKit.NSColor? {
#if !targetEnvironment(macCatalyst)
        .init(thinnableResource: .colIphone)
#else
        .init()
#endif
    }

    /// The "col_iphone_ipad" asset catalog color.
    static var colIphoneIpad: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .colIphoneIpad)
#else
        .init()
#endif
    }

    /// The "col_universal_ipad" asset catalog color.
    static var colUniversalIpad: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .colUniversalIpad)
#else
        .init()
#endif
    }

    /// The "col_universal_mac" asset catalog color.
    static var colUniversalMac: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .colUniversalMac)
#else
        .init()
#endif
    }

    /// The "col_universal_watch" asset catalog color.
    static var colUniversalWatch: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .colUniversalWatch)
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

    /// The "col_car" asset catalog color.
    static var colCar: UIKit.UIColor? {
#if !os(watchOS)
        .init(thinnableResource: .colCar)
#else
        .init()
#endif
    }

    /// The "col_ipad" asset catalog color.
    static var colIpad: UIKit.UIColor? {
#if !os(watchOS)
        .init(thinnableResource: .colIpad)
#else
        .init()
#endif
    }

    /// The "col_iphone" asset catalog color.
    static var colIphone: UIKit.UIColor? {
#if !os(watchOS)
        .init(thinnableResource: .colIphone)
#else
        .init()
#endif
    }

    /// The "col_iphone_ipad" asset catalog color.
    static var colIphoneIpad: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .colIphoneIpad)
#else
        .init()
#endif
    }

    /// The "col_universal_ipad" asset catalog color.
    static var colUniversalIpad: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .colUniversalIpad)
#else
        .init()
#endif
    }

    /// The "col_universal_mac" asset catalog color.
    static var colUniversalMac: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .colUniversalMac)
#else
        .init()
#endif
    }

    /// The "col_universal_watch" asset catalog color.
    static var colUniversalWatch: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .colUniversalWatch)
#else
        .init()
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.Color {

    /// The "col_car" asset catalog color.
    @available(watchOS, unavailable)
    static var colCar: SwiftUI.Color? { .init(thinnableResource: .colCar) }

    /// The "col_ipad" asset catalog color.
    @available(watchOS, unavailable)
    static var colIpad: SwiftUI.Color? { .init(thinnableResource: .colIpad) }

    /// The "col_iphone" asset catalog color.
    @available(watchOS, unavailable)
    static var colIphone: SwiftUI.Color? { .init(thinnableResource: .colIphone) }

    /// The "col_iphone_ipad" asset catalog color.
    static var colIphoneIpad: SwiftUI.Color { .init(.colIphoneIpad) }

    /// The "col_universal_ipad" asset catalog color.
    static var colUniversalIpad: SwiftUI.Color { .init(.colUniversalIpad) }

    /// The "col_universal_mac" asset catalog color.
    static var colUniversalMac: SwiftUI.Color { .init(.colUniversalMac) }

    /// The "col_universal_watch" asset catalog color.
    static var colUniversalWatch: SwiftUI.Color { .init(.colUniversalWatch) }

}

@available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    /// The "col_car" asset catalog color.
    @available(watchOS, unavailable)
    static var colCar: SwiftUI.Color? { .init(thinnableResource: .colCar) }

    /// The "col_ipad" asset catalog color.
    @available(watchOS, unavailable)
    static var colIpad: SwiftUI.Color? { .init(thinnableResource: .colIpad) }

    /// The "col_iphone" asset catalog color.
    @available(watchOS, unavailable)
    static var colIphone: SwiftUI.Color? { .init(thinnableResource: .colIphone) }

    /// The "col_iphone_ipad" asset catalog color.
    static var colIphoneIpad: SwiftUI.Color { .init(.colIphoneIpad) }

    /// The "col_universal_ipad" asset catalog color.
    static var colUniversalIpad: SwiftUI.Color { .init(.colUniversalIpad) }

    /// The "col_universal_mac" asset catalog color.
    static var colUniversalMac: SwiftUI.Color { .init(.colUniversalMac) }

    /// The "col_universal_watch" asset catalog color.
    static var colUniversalWatch: SwiftUI.Color { .init(.colUniversalWatch) }

}
#endif

// MARK: - Image Symbol Extensions -

#if canImport(AppKit)
@available(macOS 10.7, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    /// The "img_ipad" asset catalog image.
    static var imgIpad: AppKit.NSImage? {
#if !targetEnvironment(macCatalyst)
        .init(thinnableResource: .imgIpad)
#else
        .init()
#endif
    }

    /// The "img_iphone" asset catalog image.
    static var imgIphone: AppKit.NSImage? {
#if !targetEnvironment(macCatalyst)
        .init(thinnableResource: .imgIphone)
#else
        .init()
#endif
    }

    /// The "img_iphone_ipad" asset catalog image.
    static var imgIphoneIpad: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .imgIphoneIpad)
#else
        .init()
#endif
    }

    /// The "img_universal_ipad" asset catalog image.
    static var imgUniversalIpad: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .imgUniversalIpad)
#else
        .init()
#endif
    }

    /// The "img_universal_mac" asset catalog image.
    static var imgUniversalMac: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .imgUniversalMac)
#else
        .init()
#endif
    }

    /// The "img_universal_watch" asset catalog image.
    static var imgUniversalWatch: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .imgUniversalWatch)
#else
        .init()
#endif
    }

    /// The "mem" asset catalog image.
    static var mem: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .mem)
#else
        .init()
#endif
    }

    /// The "odr" asset catalog image.
    static var odr: AppKit.NSImage? {
#if !targetEnvironment(macCatalyst)
        .init(thinnableResource: .odr)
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

    /// The "img_ipad" asset catalog image.
    static var imgIpad: UIKit.UIImage? {
#if !os(watchOS)
        .init(thinnableResource: .imgIpad)
#else
        .init()
#endif
    }

    /// The "img_iphone" asset catalog image.
    static var imgIphone: UIKit.UIImage? {
#if !os(watchOS)
        .init(thinnableResource: .imgIphone)
#else
        .init()
#endif
    }

    /// The "img_iphone_ipad" asset catalog image.
    static var imgIphoneIpad: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .imgIphoneIpad)
#else
        .init()
#endif
    }

    /// The "img_universal_ipad" asset catalog image.
    static var imgUniversalIpad: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .imgUniversalIpad)
#else
        .init()
#endif
    }

    /// The "img_universal_mac" asset catalog image.
    static var imgUniversalMac: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .imgUniversalMac)
#else
        .init()
#endif
    }

    /// The "img_universal_watch" asset catalog image.
    static var imgUniversalWatch: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .imgUniversalWatch)
#else
        .init()
#endif
    }

    /// The "mem" asset catalog image.
    static var mem: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .mem)
#else
        .init()
#endif
    }

    /// The "odr" asset catalog image.
    static var odr: UIKit.UIImage? {
#if !os(watchOS)
        .init(thinnableResource: .odr)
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