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

}

// MARK: - Image Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ImageResource {

    /// The "car2" asset catalog image resource.
    @available(watchOS, unavailable)
    static let car2 = DeveloperToolsSupport.ImageResource(thinnableName: "car2", bundle: resourceBundle)

    /// The "car3" asset catalog image resource.
    @available(watchOS, unavailable)
    static let car3 = DeveloperToolsSupport.ImageResource(thinnableName: "car3", bundle: resourceBundle)

    /// The "dark" asset catalog image resource.
    static let dark = DeveloperToolsSupport.ImageResource(name: "dark", bundle: resourceBundle)

    /// The "gamut" asset catalog image resource.
    static let gamut = DeveloperToolsSupport.ImageResource(name: "gamut", bundle: resourceBundle)

    /// The "iphone2" asset catalog image resource.
    @available(watchOS, unavailable)
    static let iphone2 = DeveloperToolsSupport.ImageResource(thinnableName: "iphone2", bundle: resourceBundle)

}

// MARK: - Color Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

}
#endif

// MARK: - Image Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    /// The "car2" asset catalog image.
    static var car2: AppKit.NSImage? {
#if !targetEnvironment(macCatalyst)
        .init(thinnableResource: .car2)
#else
        .init()
#endif
    }

    /// The "car3" asset catalog image.
    static var car3: AppKit.NSImage? {
#if !targetEnvironment(macCatalyst)
        .init(thinnableResource: .car3)
#else
        .init()
#endif
    }

    /// The "dark" asset catalog image.
    static var dark: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .dark)
#else
        .init()
#endif
    }

    /// The "gamut" asset catalog image.
    static var gamut: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gamut)
#else
        .init()
#endif
    }

    /// The "iphone2" asset catalog image.
    static var iphone2: AppKit.NSImage? {
#if !targetEnvironment(macCatalyst)
        .init(thinnableResource: .iphone2)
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

    /// The "car2" asset catalog image.
    static var car2: UIKit.UIImage? {
#if !os(watchOS)
        .init(thinnableResource: .car2)
#else
        .init()
#endif
    }

    /// The "car3" asset catalog image.
    static var car3: UIKit.UIImage? {
#if !os(watchOS)
        .init(thinnableResource: .car3)
#else
        .init()
#endif
    }

    /// The "dark" asset catalog image.
    static var dark: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .dark)
#else
        .init()
#endif
    }

    /// The "gamut" asset catalog image.
    static var gamut: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gamut)
#else
        .init()
#endif
    }

    /// The "iphone2" asset catalog image.
    static var iphone2: UIKit.UIImage? {
#if !os(watchOS)
        .init(thinnableResource: .iphone2)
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

