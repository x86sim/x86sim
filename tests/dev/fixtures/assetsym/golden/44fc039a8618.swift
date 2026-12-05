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

    /// The "plainColor" asset catalog color resource.
    static let plain = DeveloperToolsSupport.ColorResource(name: "plainColor", bundle: resourceBundle)

    /// The "subColor" asset catalog color resource.
    static let sub = DeveloperToolsSupport.ColorResource(name: "subColor", bundle: resourceBundle)

}

// MARK: - Image Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ImageResource {

    /// The "subImage" asset catalog image resource.
    static let sub = DeveloperToolsSupport.ImageResource(name: "subImage", bundle: resourceBundle)

}

