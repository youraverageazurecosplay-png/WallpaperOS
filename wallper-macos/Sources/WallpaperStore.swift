import AppKit
import Foundation

final class WallpaperStore {
    private let fileManager = FileManager.default
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    let supportDirectory: URL
    let libraryDirectory: URL
    let stateURL: URL

    private(set) var state: WallpaperAppState

    init() {
        let appSupportBase = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        supportDirectory = appSupportBase.appendingPathComponent("WallperMacOS", isDirectory: true)
        libraryDirectory = supportDirectory.appendingPathComponent("Wallpapers", isDirectory: true)
        stateURL = supportDirectory.appendingPathComponent("state.json")
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        try? fileManager.createDirectory(at: libraryDirectory, withIntermediateDirectories: true)

        if
            let data = try? Data(contentsOf: stateURL),
            let decoded = try? decoder.decode(WallpaperAppState.self, from: data)
        {
            state = decoded
        } else {
            state = .default
            save()
        }

        pruneMissingFiles()
    }

    func allWallpapers() -> [WallpaperAsset] {
        WallpaperCatalog.builtInWallpapers() + state.importedWallpapers + state.downloadedWallpapers
    }

    func selectedWallpaper() -> WallpaperAsset {
        allWallpapers().first(where: { $0.id == state.selectedWallpaperID })
            ?? WallpaperCatalog.builtInWallpapers()[0]
    }

    func wallpaper(for id: String) -> WallpaperAsset? {
        allWallpapers().first(where: { $0.id == id })
    }

    func selectWallpaper(id: String) {
        state.selectedWallpaperID = id
        save()
    }

    func setMotionEnabled(_ enabled: Bool) {
        state.motionEnabled = enabled
        save()
    }

    func setShowsOverlay(_ enabled: Bool) {
        state.showsOverlay = enabled
        save()
    }

    func setLaunchAtLoginEnabled(_ enabled: Bool) {
        state.launchAtLoginEnabled = enabled
        save()
    }

    func setPremiumUnlocked(_ unlocked: Bool) {
        state.premiumUnlocked = unlocked
        save()
    }

    func importVideo(from sourceURL: URL) throws -> WallpaperAsset {
        let copiedURL = try copyIntoLibrary(originalURL: sourceURL, preferredName: sourceURL.deletingPathExtension().lastPathComponent)
        let asset = WallpaperAsset(
            id: "imported-\(UUID().uuidString)",
            title: sourceURL.deletingPathExtension().lastPathComponent,
            subtitle: "Imported local video",
            source: .video(filePath: copiedURL.path),
            isPremium: true,
            isDownload: false
        )
        state.importedWallpapers.append(asset)
        save()
        return asset
    }

    func registerDownloadedVideo(tempFileURL: URL, remoteURL: URL, preferredTitle: String?) throws -> WallpaperAsset {
        let copiedURL = try moveDownloadedFile(tempFileURL: tempFileURL, remoteURL: remoteURL, preferredTitle: preferredTitle)
        let title = preferredTitle?.isEmpty == false ? preferredTitle! : copiedURL.deletingPathExtension().lastPathComponent
        let asset = WallpaperAsset(
            id: "downloaded-\(UUID().uuidString)",
            title: title,
            subtitle: "Downloaded from \(remoteURL.host ?? remoteURL.absoluteString)",
            source: .remoteVideo(originalURL: remoteURL.absoluteString, localFilePath: copiedURL.path),
            isPremium: true,
            isDownload: true
        )
        state.downloadedWallpapers.append(asset)
        save()
        return asset
    }

    func revealLibrary() {
        NSWorkspace.shared.activateFileViewerSelecting([libraryDirectory])
    }

    private func copyIntoLibrary(originalURL: URL, preferredName: String) throws -> URL {
        try fileManager.createDirectory(at: libraryDirectory, withIntermediateDirectories: true)
        let ext = originalURL.pathExtension.isEmpty ? "mp4" : originalURL.pathExtension
        let filename = "\(safeFileName(preferredName))-\(UUID().uuidString).\(ext)"
        let destination = libraryDirectory.appendingPathComponent(filename)
        try? fileManager.removeItem(at: destination)
        try fileManager.copyItem(at: originalURL, to: destination)
        return destination
    }

    private func moveDownloadedFile(tempFileURL: URL, remoteURL: URL, preferredTitle: String?) throws -> URL {
        try fileManager.createDirectory(at: libraryDirectory, withIntermediateDirectories: true)
        let ext = remoteURL.pathExtension.isEmpty ? "mp4" : remoteURL.pathExtension
        let filename = "\(safeFileName(preferredTitle ?? remoteURL.deletingPathExtension().lastPathComponent))-\(UUID().uuidString).\(ext)"
        let destination = libraryDirectory.appendingPathComponent(filename)
        try? fileManager.removeItem(at: destination)
        try fileManager.moveItem(at: tempFileURL, to: destination)
        return destination
    }

    private func safeFileName(_ raw: String) -> String {
        let sanitized = raw
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return sanitized.isEmpty ? "wallpaper" : sanitized
    }

    private func pruneMissingFiles() {
        state.importedWallpapers.removeAll { asset in
            guard let path = asset.source.resolvedFilePath else { return false }
            return !fileManager.fileExists(atPath: path)
        }
        state.downloadedWallpapers.removeAll { asset in
            guard let path = asset.source.resolvedFilePath else { return false }
            return !fileManager.fileExists(atPath: path)
        }
        if wallpaper(for: state.selectedWallpaperID) == nil {
            state.selectedWallpaperID = WallpaperAppState.defaultSelectedID
        }
        save()
    }

    private func save() {
        guard let data = try? encoder.encode(state) else { return }
        try? data.write(to: stateURL, options: .atomic)
    }
}
