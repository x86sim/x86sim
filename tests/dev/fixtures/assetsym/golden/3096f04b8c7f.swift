import Foundation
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

// MARK: - Thinnable Asset Support -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@available(watchOS, unavailable)
extension DeveloperToolsSupport.ColorResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
        return nil
    }

}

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
        return nil
    }

}

