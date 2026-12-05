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

    /// The "Colors" asset catalog resource namespace.
    enum Colors {

        /// The "Colors/red" asset catalog color resource.
        static let red = DeveloperToolsSupport.ColorResource(name: "Colors/red", bundle: resourceBundle)

        #warning("The \"Colors/redColor\" color asset name resolves to the symbol \"red\" which already exists. Try renaming the asset.")

    }

    /// The "Pic" asset catalog color resource.
    static let pic = DeveloperToolsSupport.ColorResource(name: "Pic", bundle: resourceBundle)

    /// The "my space-ns" asset catalog resource namespace.
    enum MySpaceNs {

        /// The "my space-ns/c" asset catalog color resource.
        static let c = DeveloperToolsSupport.ColorResource(name: "my space-ns/c", bundle: resourceBundle)

    }

}

// MARK: - Image Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ImageResource {

    /// The "123ns" asset catalog resource namespace.
    enum _123Ns {

        /// The "123ns/d" asset catalog image resource.
        static let d = DeveloperToolsSupport.ImageResource(name: "123ns/d", bundle: resourceBundle)

    }

    /// The "ALLCAPS" asset catalog resource namespace.
    enum ALLCAPS {

        /// The "ALLCAPS/j" asset catalog image resource.
        static let j = DeveloperToolsSupport.ImageResource(name: "ALLCAPS/j", bundle: resourceBundle)

    }

    /// The "ImageImage" asset catalog resource namespace.
    enum Image {

        /// The "ImageImage/k" asset catalog image resource.
        static let k = DeveloperToolsSupport.ImageResource(name: "ImageImage/k", bundle: resourceBundle)

    }

    /// The "Self" asset catalog resource namespace.
    enum `Self` {

        /// The "Self/g" asset catalog image resource.
        static let g = DeveloperToolsSupport.ImageResource(name: "Self/g", bundle: resourceBundle)

    }

    /// The "Type" asset catalog resource namespace.
    enum `Type` {

        /// The "Type/a" asset catalog image resource.
        static let a = DeveloperToolsSupport.ImageResource(name: "Type/a", bundle: resourceBundle)

    }

    #warning("The \"_\" namespace resolves to an empty symbol. Try renaming the namespace.")

    /// The "class" asset catalog resource namespace.
    enum Class {

        /// The "class/f" asset catalog image resource.
        static let f = DeveloperToolsSupport.ImageResource(name: "class/f", bundle: resourceBundle)

    }

    /// The "lower" asset catalog resource namespace.
    enum Lower {

        /// The "lower/i" asset catalog image resource.
        static let i = DeveloperToolsSupport.ImageResource(name: "lower/i", bundle: resourceBundle)

    }

    /// The "my space-ns" asset catalog resource namespace.
    enum MySpaceNs {

        /// The "my space-ns/b" asset catalog image resource.
        static let b = DeveloperToolsSupport.ImageResource(name: "my space-ns/b", bundle: resourceBundle)

    }

    /// The "pic" asset catalog resource namespace.
    enum Pic {

        /// The "pic/h" asset catalog image resource.
        static let h = DeveloperToolsSupport.ImageResource(name: "pic/h", bundle: resourceBundle)

    }

    /// The "stack" asset catalog resource namespace.
    enum Stack {

        /// The "stack/Front" asset catalog resource namespace.
        enum Front {

            /// The "stack/Front/Content" asset catalog image resource.
            static let content = DeveloperToolsSupport.ImageResource(name: "stack/Front/Content", bundle: resourceBundle)

        }

    }

}

// MARK: - Color Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    /// The "Colors" asset catalog resource namespace.
    enum Colors {

        /// The "Colors/red" asset catalog color.
        static var red: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
            .init(resource: .Colors.red)
#else
            .init()
#endif
        }

    }

    /// The "Pic" asset catalog color.
    static var pic: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .pic)
#else
        .init()
#endif
    }

    /// The "my space-ns" asset catalog resource namespace.
    enum MySpaceNs {

        /// The "my space-ns/c" asset catalog color.
        static var c: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
            .init(resource: .MySpaceNs.c)
#else
            .init()
#endif
        }

    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    /// The "Colors" asset catalog resource namespace.
    enum Colors {

        /// The "Colors/red" asset catalog color.
        static var red: UIKit.UIColor {
#if !os(watchOS)
            .init(resource: .Colors.red)
#else
            .init()
#endif
        }

    }

    /// The "Pic" asset catalog color.
    static var pic: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .pic)
#else
        .init()
#endif
    }

    /// The "my space-ns" asset catalog resource namespace.
    enum MySpaceNs {

        /// The "my space-ns/c" asset catalog color.
        static var c: UIKit.UIColor {
#if !os(watchOS)
            .init(resource: .MySpaceNs.c)
#else
            .init()
#endif
        }

    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

    /// The "Colors" asset catalog resource namespace.
    enum Colors {

        /// The "Colors/red" asset catalog color.
        static var red: SwiftUI.Color { .init(.Colors.red) }

    }

    /// The "Pic" asset catalog color.
    static var pic: SwiftUI.Color { .init(.pic) }

    /// The "my space-ns" asset catalog resource namespace.
    enum MySpaceNs {

        /// The "my space-ns/c" asset catalog color.
        static var c: SwiftUI.Color { .init(.MySpaceNs.c) }

    }

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    /// The "Pic" asset catalog color.
    static var pic: SwiftUI.Color { .init(.pic) }

}
#endif

// MARK: - Image Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    /// The "123ns" asset catalog resource namespace.
    enum _123Ns {

        /// The "123ns/d" asset catalog image.
        static var d: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
            .init(resource: ._123Ns.d)
#else
            .init()
#endif
        }

    }

    /// The "ALLCAPS" asset catalog resource namespace.
    enum ALLCAPS {

        /// The "ALLCAPS/j" asset catalog image.
        static var j: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
            .init(resource: .ALLCAPS.j)
#else
            .init()
#endif
        }

    }

    /// The "ImageImage" asset catalog resource namespace.
    enum Image {

        /// The "ImageImage/k" asset catalog image.
        static var k: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
            .init(resource: .Image.k)
#else
            .init()
#endif
        }

    }

    /// The "Self" asset catalog resource namespace.
    enum `Self` {

        /// The "Self/g" asset catalog image.
        static var g: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
            .init(resource: .`Self`.g)
#else
            .init()
#endif
        }

    }

    /// The "Type" asset catalog resource namespace.
    enum `Type` {

        /// The "Type/a" asset catalog image.
        static var a: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
            .init(resource: .`Type`.a)
#else
            .init()
#endif
        }

    }

    #warning("The \"_\" namespace resolves to an empty symbol. Try renaming the namespace.")

    /// The "class" asset catalog resource namespace.
    enum Class {

        /// The "class/f" asset catalog image.
        static var f: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
            .init(resource: .Class.f)
#else
            .init()
#endif
        }

    }

    /// The "lower" asset catalog resource namespace.
    enum Lower {

        /// The "lower/i" asset catalog image.
        static var i: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
            .init(resource: .Lower.i)
#else
            .init()
#endif
        }

    }

    /// The "my space-ns" asset catalog resource namespace.
    enum MySpaceNs {

        /// The "my space-ns/b" asset catalog image.
        static var b: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
            .init(resource: .MySpaceNs.b)
#else
            .init()
#endif
        }

    }

    /// The "pic" asset catalog resource namespace.
    enum Pic {

        /// The "pic/h" asset catalog image.
        static var h: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
            .init(resource: .Pic.h)
#else
            .init()
#endif
        }

    }

    /// The "stack" asset catalog resource namespace.
    enum Stack {

        /// The "stack/Front" asset catalog resource namespace.
        enum Front {

            /// The "stack/Front/Content" asset catalog image.
            static var content: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
                .init(resource: .Stack.Front.content)
#else
                .init()
#endif
            }

        }

    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    /// The "123ns" asset catalog resource namespace.
    enum _123Ns {

        /// The "123ns/d" asset catalog image.
        static var d: UIKit.UIImage {
#if !os(watchOS)
            .init(resource: ._123Ns.d)
#else
            .init()
#endif
        }

    }

    /// The "ALLCAPS" asset catalog resource namespace.
    enum ALLCAPS {

        /// The "ALLCAPS/j" asset catalog image.
        static var j: UIKit.UIImage {
#if !os(watchOS)
            .init(resource: .ALLCAPS.j)
#else
            .init()
#endif
        }

    }

    /// The "ImageImage" asset catalog resource namespace.
    enum Image {

        /// The "ImageImage/k" asset catalog image.
        static var k: UIKit.UIImage {
#if !os(watchOS)
            .init(resource: .Image.k)
#else
            .init()
#endif
        }

    }

    /// The "Self" asset catalog resource namespace.
    enum `Self` {

        /// The "Self/g" asset catalog image.
        static var g: UIKit.UIImage {
#if !os(watchOS)
            .init(resource: .`Self`.g)
#else
            .init()
#endif
        }

    }

    /// The "Type" asset catalog resource namespace.
    enum `Type` {

        /// The "Type/a" asset catalog image.
        static var a: UIKit.UIImage {
#if !os(watchOS)
            .init(resource: .`Type`.a)
#else
            .init()
#endif
        }

    }

    #warning("The \"_\" namespace resolves to an empty symbol. Try renaming the namespace.")

    /// The "class" asset catalog resource namespace.
    enum Class {

        /// The "class/f" asset catalog image.
        static var f: UIKit.UIImage {
#if !os(watchOS)
            .init(resource: .Class.f)
#else
            .init()
#endif
        }

    }

    /// The "lower" asset catalog resource namespace.
    enum Lower {

        /// The "lower/i" asset catalog image.
        static var i: UIKit.UIImage {
#if !os(watchOS)
            .init(resource: .Lower.i)
#else
            .init()
#endif
        }

    }

    /// The "my space-ns" asset catalog resource namespace.
    enum MySpaceNs {

        /// The "my space-ns/b" asset catalog image.
        static var b: UIKit.UIImage {
#if !os(watchOS)
            .init(resource: .MySpaceNs.b)
#else
            .init()
#endif
        }

    }

    /// The "pic" asset catalog resource namespace.
    enum Pic {

        /// The "pic/h" asset catalog image.
        static var h: UIKit.UIImage {
#if !os(watchOS)
            .init(resource: .Pic.h)
#else
            .init()
#endif
        }

    }

    /// The "stack" asset catalog resource namespace.
    enum Stack {

        /// The "stack/Front" asset catalog resource namespace.
        enum Front {

            /// The "stack/Front/Content" asset catalog image.
            static var content: UIKit.UIImage {
#if !os(watchOS)
                .init(resource: .Stack.Front.content)
#else
                .init()
#endif
            }

        }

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

