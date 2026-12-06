import AssetKit
import Foundation

/// Prepare actool's input catalogs for AssetKit: AssetKit compiles one catalog, knows imagesets,
/// colorsets and one appiconset, and rejects anything else. Copy every catalog side by side into
/// one temporary catalog, keeping only what AssetKit can compile and listing what was left out.
public enum CatalogMerge {
    public struct FolderConflict: Error, CustomStringConvertible {
        public let name: String
        public var description: String { "\(name) is a folder in more than one asset catalog with different properties" }
    }

    public struct Prepared {
        /// The merged catalog, inside its own temporary directory.
        public let catalog: URL
        /// Entries left out, as "<catalog>/<relative path>: <reason>".
        /// Only genuinely unsupported content; deselected app icon sets are
        /// dropped silently, like Apple's actool.
        public let skipped: [String]
        /// The --app-icon Icon Composer source, compiled layered by
        /// XCAssetCompiler instead of through the appiconset path.
        public let iconComposer: IconComposerCompiler.Input?
        /// Alternate .icon sources (--alternate-app-icon matches, or every
        /// .icon with --include-all-app-icons), compiled layered as
        /// alternate icons.
        public let alternateIconComposers: [IconComposerCompiler.Input]
        /// The --launch-image set's UILaunchImages entries (it compiles as an image of that name)
        public let launchImages: [[String: String]]
    }

    /// The directory extensions actool 27.2 reads as assets; any other directory is a folder
    public static let assetTypes: Set<String> = [
        "imageset", "colorset", "symbolset", "appiconset", "icon", "brandassets", "imagestack", "imagestacklayer",
        "solidimagestack", "solidimagestacklayer", "spriteatlas", "dataset", "launchimage", "sticker", "stickerpack",
        "stickersequence", "stickersiconset", "complicationset", "gcleaderboardset", "gcleaderboard",
        "gcdashboardimage", "arresourcegroup", "arreferenceimage", "arobject", "textureset", "cubetextureset",
        "mipmapset", "iconset",
    ]

    /// - Parameters:
    ///   - appIcon: the primary .appiconset / .icon name (actool's --app-icon).
    ///   - alternateAppIcons: --alternate-app-icon names.
    ///   - includeAllAppIcons: --include-all-app-icons; every app icon asset
    ///     is kept. Apple 27.0 compiles deselected icon sets with no warning
    ///     (IceCubes oracle: catalog with 30 unselected appiconsets, empty
    ///     stdout), so only unsupported content lands in `skipped`.
    public static func prepare(
        _ catalogs: [URL], appIcon: String?,
        alternateAppIcons: Set<String> = [], includeAllAppIcons: Bool = false, platform: String = "iphoneos",
        targetDevices: [String] = ["iphone", "ipad"], launchImage: String? = nil
    ) throws -> Prepared {
        let fm = FileManager.default
        let merged = fm.temporaryDirectory
            .appendingPathComponent("actool-\(UUID().uuidString)")
            .appendingPathComponent("Merged.xcassets")
        try fm.createDirectory(at: merged, withIntermediateDirectories: true)
        try Data(#"{"info":{"author":"xcode","version":1}}"#.utf8)
            .write(to: merged.appendingPathComponent("Contents.json"))
        var skipped: [String] = []
        var iconComposer: IconComposerCompiler.Input? = nil
        var alternateIconComposers: [IconComposerCompiler.Input] = []
        var launchImages: [[String: String]] = []

        func copy(_ dir: URL, into dest: URL, catalog: URL) throws {
            for child in try fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.isDirectoryKey])
                .sorted(by: { $0.lastPathComponent < $1.lastPathComponent })
            where child.lastPathComponent != "Contents.json" {
                let target = dest.appendingPathComponent(child.lastPathComponent)
                let where_ = "\(catalog.path)/\(child.path.dropFirst(catalog.path.count + 1))"
                let isDir = (try? child.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
                switch child.pathExtension {
                case "imageset":
                    if let format = unsupportedImageFormat(child) {
                        skipped.append("\(where_): .\(format) images are not supported by AssetKit")
                    } else {
                        if try place(child, at: target) { try keyBitmapsAtOneX(target) }
                    }
                case "colorset":
                    if try !copyColorSet(child, to: target) {
                        skipped.append("\(where_): no color defined")
                    }
                case "symbolset":
                    _ = try place(child, at: target)
                case "appiconset":
                    let name = child.deletingPathExtension().lastPathComponent
                    if name == appIcon || includeAllAppIcons || alternateAppIcons.contains(name),
                       try place(child, at: target) {
                        try keepPlatformIcons(target)
                    }
                    // Deselected icon sets drop silently, like Apple's.
                case "icon":
                    // Icon Composer source: the one matching --app-icon is
                    // compiled layered as the primary; named alternates and,
                    // with --include-all-app-icons, every .icon compile as
                    // alternate icons. Others drop silently.
                    let name = child.deletingPathExtension().lastPathComponent
                    if name == appIcon {
                        iconComposer = recordIconComposerIcon(child, appIcon: appIcon)
                    } else if includeAllAppIcons || alternateAppIcons.contains(name) {
                        alternateIconComposers.append(
                            IconComposerCompiler.Input(name: name, directory: child, idioms: []))
                    }
                case "brandassets":
                    // tvOS app icon image stacks + Top Shelf images: the set
                    // named by --app-icon compiles (AssetKit's
                    // BrandAssetsCompiler); others drop, like deselected
                    // appiconsets. Without --app-icon none does (actool 27.2).
                    let name = child.deletingPathExtension().lastPathComponent
                    if name == appIcon {
                        _ = try place(child, at: target)
                    }
                case "imagestack" where platform == "appletvos" || platform == "appletvsimulator":
                    // A tvOS image stack outside a .brandassets (Swiftfin's alternate icons): actool 27.2 compiles
                    // every one under its own name (AssetKit's BrandAssetsCompiler.compileStandalone)
                    _ = try place(child, at: target)
                case "launchimage":
                    // The --launch-image set compiles as an image (actool 27.2, Moonlight's tvOS "Launch Image": one
                    // tv 2x rendition, UILaunchImages in the partial plist); other sets compile to nothing
                    guard child.deletingPathExtension().lastPathComponent == launchImage else { continue }
                    try launchImages = placeLaunchImage(child, at: target.deletingPathExtension().appendingPathExtension("imageset"))
                case "spriteatlas":
                    // Its images compile as the catalog's own (SKTexture(imageNamed:) and UIImage find them); the
                    // atlas rendition SKTextureAtlas(named:) reads is not written
                    skipped.append("\(where_): sprite atlas packing is not supported; its images compile one by one")
                    try fm.createDirectory(at: target.deletingPathExtension(), withIntermediateDirectories: true)
                    try copy(child, into: target.deletingPathExtension(), catalog: catalog)
                case "solidimagestack":
                    // visionOS-only: actool 27.0 drops it silently for iphoneos.
                    continue
                // A folder: a directory without an asset type's extension (Signal's "filter.increment" holds
                // symbol sets; actool 27.2 names them without the folder, like any folder's)
                case _ where isDir && !assetTypes.contains(child.pathExtension):
                    try fm.createDirectory(at: target, withIntermediateDirectories: true)
                    let folderContents = child.appendingPathComponent("Contents.json")
                    let targetContents = target.appendingPathComponent("Contents.json")
                    // A folder of the same name in two catalogs merges, as in Apple's actool: the first Contents.json stays.
                    // Different properties (provides-namespace) would change what one catalog meant: refused.
                    if fm.fileExists(atPath: folderContents.path) {
                        if !fm.fileExists(atPath: targetContents.path) {
                            try fm.copyItem(at: folderContents, to: targetContents)
                        } else if folderProperties(folderContents) != folderProperties(targetContents) {
                            throw FolderConflict(name: child.lastPathComponent)
                        }
                    }
                    try copy(child, into: target, catalog: catalog)
                case _ where !isDir:
                    // a loose file beside the assets (Signal's Symbols.xcassets/more/more-20.pdf): actool ignores it
                    continue
                default:
                    skipped.append("\(where_): .\(child.pathExtension) is not supported by AssetKit")
                }
            }
        }

        /// Copies an asset in, writable (package checkouts are read-only: Element X's CompoundDesignTokens). An asset
        /// already there came from a catalog sorting first, which wins, as in actool 27.2 (xDrip's watch app has an
        /// AppIcon.appiconset in two catalogs).
        func place(_ source: URL, at target: URL) throws -> Bool {
            guard !fm.fileExists(atPath: target.path) else { return false }
            try fm.copyItem(at: source, to: target)
            for case let url as URL in fm.enumerator(at: target, includingPropertiesForKeys: nil)?.allObjects ?? [] {
                try fm.setAttributes([.posixPermissions: url.hasDirectoryPath ? 0o755 : 0o644], ofItemAtPath: url.path)
            }
            try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: target.path)
            return true
        }

        /// An app icon set's slots for this platform only: a multiplatform set (Backyard Birds: one universal
        /// 1024 pt "platform": "ios" icon and the mac sizes) compiles for iOS as its single-size icon. Sized
        /// universal iOS slots (Pocket Casts' alternate icons: 60x60@2x "universal", "platform": "ios") are each
        /// target device's, as actool 27.2 keys them (phone and pad renditions).
        func keepPlatformIcons(_ iconSet: URL) throws {
            let url = iconSet.appendingPathComponent("Contents.json")
            guard var contents = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any],
                  let images = contents["images"] as? [[String: Any]] else { return }
            let (idioms, os): (Set<String>, String) = switch platform {
            case let p where p.hasPrefix("watch"): (["watch", "watch-marketing"], "watchos")
            case let p where p.hasPrefix("appletv"): (["tv", "tv-marketing"], "tvos")
            case let p where p.hasPrefix("macosx"): (["mac"], "macos")
            case let p where p.hasPrefix("xr"): (["vision", "reality"], "xros")
            default: (["iphone", "ipad", "ios-marketing", "car"], "ios")
            }
            let kept = images.filter {
                let idiom = $0["idiom"] as? String ?? "universal"
                return idioms.contains(idiom) || (idiom == "universal" && ($0["platform"] as? String ?? os) == os)
            }
            let devices = targetDevices.filter { $0 == "iphone" || $0 == "ipad" }
            let perDevice = kept.flatMap { image -> [[String: Any]] in
                guard os == "ios", image["idiom"] as? String == "universal", image["scale"] != nil,
                      image["size"] as? String != "1024x1024" else { return [image] }
                return devices.map { image.merging(["idiom": $0]) { $1 } }
            }
            guard (perDevice as NSArray) != (images as NSArray) else { return }
            contents["images"] = perDevice
            try JSONSerialization.data(withJSONObject: contents).write(to: url)
        }

        /// A launch image set as an imageset; its UILaunchImages entries (orientation, size in points, OS version)
        func placeLaunchImage(_ source: URL, at target: URL) throws -> [[String: String]] {
            let json = try JSONSerialization.jsonObject(with: Data(contentsOf: source.appendingPathComponent("Contents.json")))
            let entries = ((json as? [String: Any])?["images"] as? [[String: Any]] ?? []).filter { $0["filename"] != nil }
            guard !entries.isEmpty else { return [] }
            try fm.createDirectory(at: target, withIntermediateDirectories: true)
            var plist: [[String: String]] = []
            for entry in entries {
                let file = entry["filename"] as! String
                try fm.copyItem(at: source.appendingPathComponent(file), to: target.appendingPathComponent(file))
                let scale = Double((entry["scale"] as? String ?? "1x").dropLast()) ?? 1
                let png = try PNGSource.decodeBGRA(Data(contentsOf: source.appendingPathComponent(file)))
                plist.append([
                    "UILaunchImageMinimumOSVersion": entry["minimum-system-version"] as? String ?? "",
                    "UILaunchImageName": source.deletingPathExtension().lastPathComponent,
                    "UILaunchImageOrientation": (entry["orientation"] as? String ?? "portrait").capitalized,
                    "UILaunchImageSize": "{\(Int(Double(png.width) / scale)), \(Int(Double(png.height) / scale))}",
                ])
            }
            let images = entries.map { ["filename": $0["filename"]!, "idiom": $0["idiom"] ?? "universal", "scale": $0["scale"] ?? "1x"] }
            try JSONSerialization.data(withJSONObject: ["images": images, "info": ["author": "xcode", "version": 1]])
                .write(to: target.appendingPathComponent("Contents.json"))
            return plist
        }

        /// A folder Contents.json's "properties", empty when it has none.
        func folderProperties(_ contents: URL) -> NSDictionary {
            guard let data = try? Data(contentsOf: contents),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let properties = json["properties"] as? [String: Any] else { return [:] }
            return properties as NSDictionary
        }

        /// The first source file extension AssetKit cannot read (it reads PNG, JPEG, SVG and PDF).
        func unsupportedImageFormat(_ imageSet: URL) -> String? {
            guard let data = try? Data(contentsOf: imageSet.appendingPathComponent("Contents.json")),
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let images = json["images"] as? [[String: Any]] else { return nil }
            return images.compactMap { ($0["filename"] as? String).map { URL(fileURLWithPath: $0).pathExtension.lowercased() } }
                // HEIC/HEIF decode through libheif's heif-convert.
                .first { !["png", "jpg", "jpeg", "svg", "pdf", "heic", "heif"].contains($0) }
        }

        /// A bitmap entry with no scale (Xcode's "Single Scale" set) gets "1x", as Apple's actool keys it: AssetKit
        /// keys it at scale 0, which UIKit never matches ("No image named ..."). Vector sources stay scale-free.
        func keyBitmapsAtOneX(_ imageSet: URL) throws {
            let url = imageSet.appendingPathComponent("Contents.json")
            guard var contents = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any],
                  var images = contents["images"] as? [[String: Any]] else { return }
            var changed = false
            for i in images.indices where images[i]["scale"] == nil {
                guard let name = images[i]["filename"] as? String,
                      ["png", "jpg", "jpeg", "heic", "heif"].contains(URL(fileURLWithPath: name).pathExtension.lowercased())
                else { continue }
                images[i]["scale"] = "1x"
                changed = true
            }
            guard changed else { return }
            contents["images"] = images
            try JSONSerialization.data(withJSONObject: contents).write(to: url)
        }

        /// Copies a colorset without its color-less entries (Xcode's empty AccentColor placeholder).
        func copyColorSet(_ source: URL, to target: URL) throws -> Bool {
            let json = try JSONSerialization.jsonObject(with: Data(contentsOf: source.appendingPathComponent("Contents.json")))
            guard var contents = json as? [String: Any], let colors = contents["colors"] as? [[String: Any]] else {
                _ = try place(source, at: target)
                return true
            }
            let defined = colors.filter { $0["color"] != nil }
            guard !defined.isEmpty else { return false }
            guard try place(source, at: target) else { return true }
            contents["colors"] = defined
            try JSONSerialization.data(withJSONObject: contents).write(to: target.appendingPathComponent("Contents.json"))
            return true
        }

        for catalog in catalogs.sorted(by: { $0.path < $1.path }) {
            if catalog.pathExtension == "icon" {
                // An Icon Composer .icon passed as its own catalog input
                // (SwiftBuild passes folder.iconcomposer.icon paths through).
                let name = catalog.deletingPathExtension().lastPathComponent
                if name == appIcon {
                    iconComposer = recordIconComposerIcon(catalog, appIcon: appIcon)
                } else if includeAllAppIcons || alternateAppIcons.contains(name) {
                    alternateIconComposers.append(
                        IconComposerCompiler.Input(name: name, directory: catalog, idioms: []))
                }
                continue
            }
            try copy(catalog, into: merged, catalog: catalog)
        }
        return Prepared(catalog: merged, skipped: skipped, iconComposer: iconComposer,
                        alternateIconComposers: alternateIconComposers, launchImages: launchImages)
    }

    /// Records an Icon Composer `.icon` as the layered app-icon input when
    /// `--app-icon` is set; the caller has already matched the name.
    /// Idioms are filled in by the caller from actool's --target-device flags.
    static func recordIconComposerIcon(
        _ icon: URL, appIcon: String?
    ) -> IconComposerCompiler.Input? {
        guard let appIcon else { return nil }
        return IconComposerCompiler.Input(name: appIcon, directory: icon, idioms: [])
    }
}
