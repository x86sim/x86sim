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

}

