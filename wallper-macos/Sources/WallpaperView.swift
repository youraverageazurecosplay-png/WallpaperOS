import AppKit
import AVFoundation

final class WallpaperView: NSView {
    var wallpaper: WallpaperAsset = WallpaperCatalog.builtInWallpapers()[0] {
        didSet {
            applyWallpaper()
            needsDisplay = true
        }
    }

    var motionEnabled = true {
        didSet {
            syncPlayback()
            needsDisplay = true
        }
    }

    var showsOverlay = true {
        didSet { needsDisplay = true }
    }

    private var videoLayer: AVPlayerLayer?
    private var videoPlayer: AVQueuePlayer?
    private var looper: AVPlayerLooper?
    private var currentVideoPath: String?

    private lazy var displayLink = DisplayLinkDriver { [weak self] in
        self?.advanceFrame()
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        displayLink.start()
        applyWallpaper()
    }

    required init?(coder: NSCoder) {
        nil
    }

    deinit {
        displayLink.stop()
        tearDownVideo()
    }

    override func layout() {
        super.layout()
        videoLayer?.frame = bounds
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        NSColor.black.setFill()
        bounds.fill()

        if showsOverlay {
            drawOverlay(in: bounds)
        }
    }

    private func advanceFrame() {
        needsDisplay = true
    }

    private func applyWallpaper() {
        switch wallpaper.source {
        case .video(let path):
            loadVideo(path: path)
        case .remoteVideo(_, let localPath):
            loadVideo(path: localPath)
        }
    }

    private func loadVideo(path: String) {
        guard path != currentVideoPath else { return }
        
        tearDownVideo()
        
        guard FileManager.default.fileExists(atPath: path) else {
            print("Video file not found: \(path)")
            return
        }
        
        let url = URL(fileURLWithPath: path)
        
        Task {
            await loadVideoAsync(url: url)
        }
    }

    private func loadVideoAsync(url: URL) async {
        let asset = AVAsset(url: url)
        
        do {
            let isPlayable = try await asset.load(.isPlayable)
            guard isPlayable else { return }
            
            let duration = try await asset.load(.duration)
            guard duration.seconds > 0 else { return }
            
            await MainActor.run {
                setupVideoPlayer(url: url)
            }
        } catch {
            print("Error loading video: \(error)")
        }
    }

    @MainActor
    private func setupVideoPlayer(url: URL) {
        tearDownVideo()
        
        let asset = AVAsset(url: url)
        
        guard let track = asset.tracks(withMediaType: .video).first else { return }
        
        let item = AVPlayerItem(asset: asset)
        let queuePlayer = AVQueuePlayer()
        queuePlayer.isMuted = true
        queuePlayer.actionAtItemEnd = .none
        
        let looper = AVPlayerLooper(player: queuePlayer, templateItem: item)
        
        let layer = AVPlayerLayer(player: queuePlayer)
        layer.videoGravity = .resizeAspectFill
        layer.frame = bounds
        layer.zPosition = -1
        
        self.layer?.addSublayer(layer)
        
        self.videoPlayer = queuePlayer
        self.looper = looper
        self.videoLayer = layer
        self.currentVideoPath = url.path
        
        if motionEnabled {
            queuePlayer.play()
        }
    }

    private func tearDownVideo() {
        videoPlayer?.pause()
        videoPlayer = nil
        looper = nil
        currentVideoPath = nil
        videoLayer?.removeFromSuperlayer()
        videoLayer = nil
    }

    private func syncPlayback() {
        guard motionEnabled else {
            videoPlayer?.pause()
            return
        }
        videoPlayer?.play()
    }

    private func drawOverlay(in rect: CGRect) {
        let premiumTag = wallpaper.isPremium ? "   Premium" : ""
        let text = "\(wallpaper.title)\(premiumTag)"
        let attributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: NSColor.white.withAlphaComponent(0.82),
            .font: NSFont.systemFont(ofSize: 18, weight: .semibold)
        ]
        text.draw(at: CGPoint(x: 26, y: rect.height - 44), withAttributes: attributes)

        let subAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: NSColor.white.withAlphaComponent(0.58),
            .font: NSFont.systemFont(ofSize: 12, weight: .medium)
        ]
        wallpaper.subtitle.draw(at: CGPoint(x: 26, y: rect.height - 64), withAttributes: subAttributes)
    }
}