import Foundation
#if canImport(UIKit)
import UIKit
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

// MARK: - Image Symbol Extensions -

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
#if canImport(UIKit) && !os(watchOS)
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

@available(iOS 11.0, macOS 10.7, tvOS 11.0, *)
@available(watchOS, unavailable)
extension ImageResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(UIKit) && !os(watchOS)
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