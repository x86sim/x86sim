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

    /// The "OnSpace" asset catalog resource namespace.
    enum OnSpace {

        /// The "OnSpace/onSpaced" asset catalog color resource.
        static let onSpaced = DeveloperToolsSupport.ColorResource(name: "OnSpace/onSpaced", bundle: resourceBundle)

    }

    /// The "onColor" asset catalog color resource.
    static let on = DeveloperToolsSupport.ColorResource(name: "onColor", bundle: resourceBundle)

}

// MARK: - Image Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ImageResource {

    /// The "onImage" asset catalog image resource.
    static let on = DeveloperToolsSupport.ImageResource(name: "onImage", bundle: resourceBundle)

    /// The "onlyImage" asset catalog image resource.
    static let only = DeveloperToolsSupport.ImageResource(name: "onlyImage", bundle: resourceBundle)

}

// MARK: - Color Symbol Extensions -

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

    /// The "OnSpace" asset catalog resource namespace.
    enum OnSpace {

        /// The "OnSpace/onSpaced" asset catalog color.
        static var onSpaced: SwiftUI.Color { .init(.OnSpace.onSpaced) }

    }

    /// The "onColor" asset catalog color.
    static var on: SwiftUI.Color { .init(.on) }

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    /// The "onColor" asset catalog color.
    static var on: SwiftUI.Color { .init(.on) }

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

