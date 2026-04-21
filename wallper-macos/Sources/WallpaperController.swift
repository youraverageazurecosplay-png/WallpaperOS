import AppKit

final class WallpaperController {
    private var windows: [WallpaperWindow] = []
    private var wallpaper: WallpaperAsset = WallpaperCatalog.builtInWallpapers()[0]
    private var motionEnabled = true
    private var showsOverlay = true

    func start(with wallpaper: WallpaperAsset, motionEnabled: Bool, showsOverlay: Bool) {
        self.wallpaper = wallpaper
        self.motionEnabled = motionEnabled
        self.showsOverlay = showsOverlay
        rebuildWindows()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    func stop() {
        NotificationCenter.default.removeObserver(self)
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()
    }

    func setWallpaper(_ wallpaper: WallpaperAsset) {
        self.wallpaper = wallpaper
        windows.forEach { $0.wallpaperView.wallpaper = wallpaper }
    }

    func setMotionEnabled(_ enabled: Bool) {
        motionEnabled = enabled
        windows.forEach { $0.wallpaperView.motionEnabled = enabled }
    }

    func setShowsOverlay(_ show: Bool) {
        showsOverlay = show
        windows.forEach { $0.wallpaperView.showsOverlay = show }
    }

    func refreshMetadataOnly() {
        windows.forEach { $0.wallpaperView.needsDisplay = true }
    }

    @objc
    private func screenParametersChanged() {
        rebuildWindows()
    }

    private func rebuildWindows() {
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()

        for screen in NSScreen.screens {
            let window = WallpaperWindow(screen: screen)
            window.wallpaperView.wallpaper = wallpaper
            window.wallpaperView.motionEnabled = motionEnabled
            window.wallpaperView.showsOverlay = showsOverlay
            window.orderBack(nil)
            windows.append(window)
        }
    }
}
