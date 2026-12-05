import Foundation

/// actool --print-asset-tag-combinations: the distinct on-demand resource tag sets of the catalogs' assets
public enum TagCombinations {
    /// Each set sorted; sets ordered by size, then by their tags (actool 27.2: [t2], [t1, t2])
    public static func collect(_ catalogs: [URL]) throws -> [[String]] {
        var found = Set<[String]>()
        func walk(_ dir: URL) throws {
            if let data = try? Data(contentsOf: dir.appendingPathComponent("Contents.json")),
               let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let tags = (json["properties"] as? [String: Any])?["on-demand-resource-tags"] as? [String], !tags.isEmpty {
                found.insert(Array(Set(tags)).sorted())
            }
            for child in try FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.isDirectoryKey])
            where (try child.resourceValues(forKeys: [.isDirectoryKey])).isDirectory == true {
                try walk(child)
            }
        }
        for catalog in catalogs where catalog.pathExtension != "icon" {
            try walk(catalog)
        }
        return found.sorted { $0.count != $1.count ? $0.count < $1.count : $0.lexicographicallyPrecedes($1) }
    }
}
