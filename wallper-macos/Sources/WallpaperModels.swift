import Foundation
import AppKit

enum WallpaperAssetSource: Codable, Equatable {
    case video(filePath: String)
    case remoteVideo(originalURL: String, localFilePath: String)

    private enum CodingKeys: String, CodingKey {
        case type, filePath, originalURL, localFilePath
    }

    private enum SourceType: String, Codable {
        case video, remoteVideo
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(SourceType.self, forKey: .type)
        switch type {
        case .video:
            self = .video(filePath: try container.decode(String.self, forKey: .filePath))
        case .remoteVideo:
            self = .remoteVideo(
                originalURL: try container.decode(String.self, forKey: .originalURL),
                localFilePath: try container.decode(String.self, forKey: .localFilePath)
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .video(let filePath):
            try container.encode(SourceType.video, forKey: .type)
            try container.encode(filePath, forKey: .filePath)
        case .remoteVideo(let originalURL, let localFilePath):
            try container.encode(SourceType.remoteVideo, forKey: .type)
            try container.encode(originalURL, forKey: .originalURL)
            try container.encode(localFilePath, forKey: .localFilePath)
        }
    }

    var resolvedFilePath: String? {
        switch self {
        case .video(let filePath): return filePath
        case .remoteVideo(_, let localFilePath): return localFilePath
        }
    }
}

struct WallpaperAsset: Codable, Equatable, Identifiable {
    let id: String
    var title: String
    var subtitle: String
    var source: WallpaperAssetSource
    var isPremium: Bool
    var isDownload: Bool
    var sampleVideoPath: String?

    var menuTitle: String {
        isPremium ? "\(title)  Premium" : title
    }
}

struct WallpaperAppState: Codable {
    var selectedWallpaperID: String
    var motionEnabled: Bool
    var showsOverlay: Bool
    var launchAtLoginEnabled: Bool
    var premiumUnlocked: Bool
    var importedWallpapers: [WallpaperAsset]
    var downloadedWallpapers: [WallpaperAsset]

    static let defaultSelectedID = "sample-1"

    static let `default` = WallpaperAppState(
        selectedWallpaperID: defaultSelectedID,
        motionEnabled: true,
        showsOverlay: true,
        launchAtLoginEnabled: false,
        premiumUnlocked: false,
        importedWallpapers: [],
        downloadedWallpapers: []
    )
}

enum WallpaperCatalog {
    static func builtInWallpapers() -> [WallpaperAsset] {
        let bundle = Bundle.main
        let resourcePath = bundle.resourcePath ?? ""
        let samplesDir = (resourcePath as NSString).appendingPathComponent("Samples")
        
        return [
            WallpaperAsset(
                id: "sample-1",
                title: "Abstract Waves",
                subtitle: "Colorful flowing waves",
                source: .video(filePath: "\(samplesDir)/5829227E-509F-4B70-A716-79889BE13CC7.mp4"),
                isPremium: false,
                isDownload: false,
                sampleVideoPath: "\(samplesDir)/5829227E-509F-4B70-A716-79889BE13CC7.mp4"
            ),
            WallpaperAsset(
                id: "sample-2", 
                title: "Fluid Motion",
                subtitle: "Smooth flowing colors",
                source: .video(filePath: "\(samplesDir)/7C2E25A7-A1A0-41CD-9BB5-09A046B5D5D9.mp4"),
                isPremium: false,
                isDownload: false,
                sampleVideoPath: "\(samplesDir)/7C2E25A7-A1A0-41CD-9BB5-09A046B5D5D9.mp4"
            ),
            WallpaperAsset(
                id: "sample-3",
                title: "Smoke Swirl", 
                subtitle: "Ethereal smoke effects",
                source: .video(filePath: "\(samplesDir)/813FB9F4-342E-4DE8-A9A3-2C611F90997D.mp4"),
                isPremium: true,
                isDownload: false,
                sampleVideoPath: "\(samplesDir)/813FB9F4-342E-4DE8-A9A3-2C611F90997D.mp4"
            ),
            WallpaperAsset(
                id: "sample-4",
                title: "Particle Flow",
                subtitle: "Dynamic particle system",
                source: .video(filePath: "\(samplesDir)/8908fa52-46a1-41f6-9faa-beaf5582e2f0.mp4"),
                isPremium: true,
                isDownload: false,
                sampleVideoPath: "\(samplesDir)/8908fa52-46a1-41f6-9faa-beaf5582e2f0.mp4"
            ),
            WallpaperAsset(
                id: "sample-5",
                title: "Gradient Aurora",
                subtitle: "Northern lights simulation",
                source: .video(filePath: "\(samplesDir)/C74ED6AA-C701-4DA9-ACC7-3383D6520A4D.mp4"),
                isPremium: true,
                isDownload: false,
                sampleVideoPath: "\(samplesDir)/C74ED6AA-C701-4DA9-ACC7-3383D6520A4D.mp4"
            ),
            WallpaperAsset(
                id: "sample-6",
                title: "Cosmic Dust",
                subtitle: "Space nebula effects",
                source: .video(filePath: "\(samplesDir)/A20FAD27-A5E1-4104-966C-358F1371B765.mp4"),
                isPremium: true,
                isDownload: false,
                sampleVideoPath: "\(samplesDir)/A20FAD27-A5E1-4104-966C-358F1371B765.mp4"
            ),
            WallpaperAsset(
                id: "sample-7",
                title: "Ocean Ripple",
                subtitle: "Underwater movement",
                source: .video(filePath: "\(samplesDir)/45D45470-F6E2-4CBC-832B-B555C6B109CD.mp4"),
                isPremium: true,
                isDownload: false,
                sampleVideoPath: "\(samplesDir)/45D45470-F6E2-4CBC-832B-B555C6B109CD.mp4"
            ),
            WallpaperAsset(
                id: "sample-8",
                title: "Soft Blur",
                subtitle: "Gentle color transitions",
                source: .video(filePath: "\(samplesDir)/DF9F6EC0-DBAE-4F97-930F-D65DEEBEA83E.mp4"),
                isPremium: true,
                isDownload: false,
                sampleVideoPath: "\(samplesDir)/DF9F6EC0-DBAE-4F97-930F-D65DEEBEA83E.mp4"
            )
        ]
    }
}