import AppKit

/// Read-only, bounded native cache adapter. It never selects an arbitrary
/// recently downloaded image. A cache filename must identify the exact
/// current title or series; ambiguous candidates are rejected.
/// Clients that use opaque cache keys need a client-specific index adapter.
struct VideoArtworkProvider {
    private var lastKey: String?
    private var lastAttempt: TimeInterval = -.infinity
    private var lastImage: NSImage?

    static func normalized(_ title: String) -> String {
        title.precomposedStringWithCanonicalMapping.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func matches(_ file: URL, title: String) -> Bool {
        let stem = file.deletingPathExtension().lastPathComponent
        return normalized(stem.removingPercentEncoding ?? stem) == normalized(title)
            && ["jpg", "jpeg", "png", "webp"].contains(file.pathExtension.lowercased())
    }

    static func cacheRoots(bundleID: String, home: URL) -> [URL] {
        // A bundle identifier is not a path. Never enumerate another app's
        // container, the user's documents, cookies, or download directories.
        guard !bundleID.isEmpty, !bundleID.contains(".."),
              bundleID.unicodeScalars.allSatisfy({
                  CharacterSet.alphanumerics.union(CharacterSet(charactersIn: ".-")).contains($0)
              }) else { return [] }
        let library = home.appendingPathComponent("Library", isDirectory: true)
        var roots = [
            library.appendingPathComponent("Caches").appendingPathComponent(bundleID),
            library.appendingPathComponent("Containers").appendingPathComponent(bundleID)
                .appendingPathComponent("Data/Library/Caches")
        ]
        if bundleID == "com.youku.mac" {
            // Alternate desktop distribution, only named image/cache folders.
            let support = library.appendingPathComponent("Application Support/youku-app")
            roots += ["Cache", "Caches", "ImageCache", "image_cache", "images", "posters"].map {
                support.appendingPathComponent($0, isDirectory: true)
            }
        }
        return roots
    }

    mutating func image(bundleID: String, titles: [String], now: TimeInterval = ProcessInfo.processInfo.systemUptime) -> NSImage? {
        let key = bundleID + "|" + titles.joined(separator: "|")
        if key == lastKey, now - lastAttempt < 15 { return lastImage }
        if key != lastKey { lastImage = nil }
        lastKey = key
        lastAttempt = now
        let fm = FileManager.default
        let roots = Self.cacheRoots(bundleID: bundleID, home: fm.homeDirectoryForCurrentUser)
        let keys: Set<URLResourceKey> = [.isRegularFileKey, .isDirectoryKey, .isSymbolicLinkKey, .fileSizeKey]
        let deadline = ProcessInfo.processInfo.systemUptime + 0.35
        var remaining = 2500
        var candidates: [String: Set<URL>] = [:]
        for root in roots {
            guard remaining > 0, ProcessInfo.processInfo.systemUptime < deadline else { break }
            // Do not follow a link out of the app's own cache.
            guard root.resolvingSymlinksInPath().path == root.standardizedFileURL.path,
                  let files = fm.enumerator(at: root, includingPropertiesForKeys: Array(keys),
                                            options: [.skipsHiddenFiles, .skipsPackageDescendants],
                                            errorHandler: { _, _ in true }) else { continue }
            for case let file as URL in files {
                remaining -= 1
                if remaining <= 0 || ProcessInfo.processInfo.systemUptime >= deadline { break }
                guard let properties = try? file.resourceValues(forKeys: keys) else { continue }
                if properties.isSymbolicLink == true || files.level > 6 {
                    files.skipDescendants()
                    continue
                }
                guard properties.isRegularFile == true, let size = properties.fileSize,
                      size > 0, size <= 10 * 1024 * 1024 else { continue }
                for title in titles where Self.matches(file, title: title) {
                    candidates[title, default: []].insert(file)
                }
            }
        }
        // A truncated search is not proof of uniqueness.
        guard remaining > 0, ProcessInfo.processInfo.systemUptime < deadline else { return lastImage }
        for title in titles {
            guard let matches = candidates[title], matches.count == 1, let url = matches.first,
                  url.resolvingSymlinksInPath().path == url.standardizedFileURL.path,
                  let data = try? Data(contentsOf: url), data.count <= 10 * 1024 * 1024,
                  let image = NowPlayingMonitor.cover(data) else { continue }
            lastImage = image
            return image
        }
        lastImage = nil
        return nil
    }
}
