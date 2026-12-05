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

    /// The "col_car" asset catalog color resource.
    @available(watchOS, unavailable)
    static let colCar = DeveloperToolsSupport.ColorResource(thinnableName: "col_car", bundle: resourceBundle)

    /// The "col_ipad" asset catalog color resource.
    @available(watchOS, unavailable)
    static let colIpad = DeveloperToolsSupport.ColorResource(thinnableName: "col_ipad", bundle: resourceBundle)

    /// The "col_iphone" asset catalog color resource.
    @available(watchOS, unavailable)
    static let colIphone = DeveloperToolsSupport.ColorResource(thinnableName: "col_iphone", bundle: resourceBundle)

    /// The "col_iphone_ipad" asset catalog color resource.
    static let colIphoneIpad = DeveloperToolsSupport.ColorResource(name: "col_iphone_ipad", bundle: resourceBundle)

    /// The "col_universal_ipad" asset catalog color resource.
    static let colUniversalIpad = DeveloperToolsSupport.ColorResource(name: "col_universal_ipad", bundle: resourceBundle)

    /// The "col_universal_mac" asset catalog color resource.
    static let colUniversalMac = DeveloperToolsSupport.ColorResource(name: "col_universal_mac", bundle: resourceBundle)

    /// The "col_universal_watch" asset catalog color resource.
    static let colUniversalWatch = DeveloperToolsSupport.ColorResource(name: "col_universal_watch", bundle: resourceBundle)

}

// MARK: - Image Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ImageResource {

    /// The "img_ipad" asset catalog image resource.
    @available(watchOS, unavailable)
    static let imgIpad = DeveloperToolsSupport.ImageResource(thinnableName: "img_ipad", bundle: resourceBundle)

    /// The "img_iphone" asset catalog image resource.
    @available(watchOS, unavailable)
    static let imgIphone = DeveloperToolsSupport.ImageResource(thinnableName: "img_iphone", bundle: resourceBundle)

    /// The "img_iphone_ipad" asset catalog image resource.
    static let imgIphoneIpad = DeveloperToolsSupport.ImageResource(name: "img_iphone_ipad", bundle: resourceBundle)

    /// The "img_universal_ipad" asset catalog image resource.
    static let imgUniversalIpad = DeveloperToolsSupport.ImageResource(name: "img_universal_ipad", bundle: resourceBundle)

    /// The "img_universal_mac" asset catalog image resource.
    static let imgUniversalMac = DeveloperToolsSupport.ImageResource(name: "img_universal_mac", bundle: resourceBundle)

    /// The "img_universal_watch" asset catalog image resource.
    static let imgUniversalWatch = DeveloperToolsSupport.ImageResource(name: "img_universal_watch", bundle: resourceBundle)

    /// The "mem" asset catalog image resource.
    static let mem = DeveloperToolsSupport.ImageResource(name: "mem", bundle: resourceBundle)

    /// The "odr" asset catalog image resource.
    @available(watchOS, unavailable)
    static let odr = DeveloperToolsSupport.ImageResource(thinnableName: "odr", bundle: resourceBundle)

}

// MARK: - Color Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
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
@available(iOS 17.0, tvOS 17.0, *)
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
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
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

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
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
@available(macOS 14.0, *)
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
@available(iOS 17.0, tvOS 17.0, *)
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

