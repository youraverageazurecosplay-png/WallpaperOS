import AppKit
import UniformTypeIdentifiers

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let store = WallpaperStore()
    private lazy var premiumManager = PremiumManager(store: store)
    private let launchAtLoginManager = LaunchAtLoginManager()
    private let downloadManager = WallpaperDownloadManager()

    private var wallpaperController: WallpaperController?
    private var statusController: StatusItemController?
    private var panelController: ControlPanelController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let wallpaperController = WallpaperController()
        let panelController = ControlPanelController()
        let statusController = StatusItemController()

        self.wallpaperController = wallpaperController
        self.panelController = panelController
        self.statusController = statusController

        wallpaperController.start(with: store.selectedWallpaper(), motionEnabled: store.state.motionEnabled, showsOverlay: store.state.showsOverlay)

        panelController.refreshWallpapers(store.allWallpapers(), selectedID: store.state.selectedWallpaperID)
        panelController.sync(motionEnabled: store.state.motionEnabled)
        panelController.sync(showsOverlay: store.state.showsOverlay)
        panelController.sync(launchAtLoginEnabled: launchAtLoginManager.isEnabled())
        panelController.syncPremium(unlocked: premiumManager.isUnlocked)

        wirePanel(panelController, wallpaperController: wallpaperController)
        wireStatus(statusController, panelController: panelController, wallpaperController: wallpaperController)
    }

    func applicationWillTerminate(_ notification: Notification) {
        wallpaperController?.stop()
    }

    private func wirePanel(_ panelController: ControlPanelController, wallpaperController: WallpaperController) {
        panelController.onWallpaperSelection = { [weak self, weak panelController, weak wallpaperController] id in
            guard
                let self,
                let asset = self.store.wallpaper(for: id)
            else { return }

            guard !asset.isPremium || self.premiumManager.isUnlocked else {
                panelController?.refreshWallpapers(self.store.allWallpapers(), selectedID: self.store.state.selectedWallpaperID)
                panelController?.showStatus("Premium wallpaper selected. Unlock premium to use it.")
                return
            }

            self.store.selectWallpaper(id: id)
            wallpaperController?.setWallpaper(asset)
            panelController?.refreshWallpapers(self.store.allWallpapers(), selectedID: id)
            panelController?.showStatus("Now playing: \(asset.title)")
        }

        panelController.onMotionChange = { [weak self, weak wallpaperController] enabled in
            self?.store.setMotionEnabled(enabled)
            wallpaperController?.setMotionEnabled(enabled)
        }

        panelController.onOverlayChange = { [weak self, weak wallpaperController] enabled in
            self?.store.setShowsOverlay(enabled)
            wallpaperController?.setShowsOverlay(enabled)
        }

        panelController.onLaunchAtLoginChange = { [weak self, weak panelController] enabled in
            guard let self else { return }
            do {
                try self.launchAtLoginManager.setEnabled(enabled)
                self.store.setLaunchAtLoginEnabled(enabled)
                panelController?.showStatus(enabled ? "Launch at login enabled." : "Launch at login disabled.")
            } catch {
                panelController?.showStatus("Could not change launch at login: \(error.localizedDescription)")
                panelController?.sync(launchAtLoginEnabled: self.launchAtLoginManager.isEnabled())
            }
        }

        panelController.onImportVideo = { [weak self, weak panelController, weak wallpaperController] in
            guard let self else { return }
            let openPanel = NSOpenPanel()
            openPanel.allowedContentTypes = [.movie]
            openPanel.allowsMultipleSelection = false
            openPanel.canChooseDirectories = false
            openPanel.begin { response in
                guard response == .OK, let url = openPanel.url else { return }
                do {
                    let asset = try self.store.importVideo(from: url)
                    if !self.premiumManager.isUnlocked {
                        panelController?.showStatus("Imported video added to library. Unlock premium to play custom videos.")
                    }
                    panelController?.refreshWallpapers(self.store.allWallpapers(), selectedID: self.store.state.selectedWallpaperID)
                    wallpaperController?.refreshMetadataOnly()
                    if self.premiumManager.isUnlocked {
                        self.store.selectWallpaper(id: asset.id)
                        wallpaperController?.setWallpaper(asset)
                        panelController?.refreshWallpapers(self.store.allWallpapers(), selectedID: asset.id)
                        panelController?.showStatus("Imported \(asset.title).")
                    }
                } catch {
                    panelController?.showStatus("Import failed: \(error.localizedDescription)")
                }
            }
        }

        panelController.onDownloadVideo = { [weak self, weak panelController, weak wallpaperController] urlString, title in
            guard let self else { return }
            guard let url = URL(string: urlString), let scheme = url.scheme, ["http", "https"].contains(scheme) else {
                panelController?.showStatus("Enter a valid http or https video URL.")
                return
            }

            panelController?.showStatus("Downloading wallpaper...")
            self.downloadManager.download(from: url, title: title, store: self.store) { result in
                switch result {
                case .success(let asset):
                    panelController?.refreshWallpapers(self.store.allWallpapers(), selectedID: self.store.state.selectedWallpaperID)
                    wallpaperController?.refreshMetadataOnly()
                    if self.premiumManager.isUnlocked {
                        self.store.selectWallpaper(id: asset.id)
                        wallpaperController?.setWallpaper(asset)
                        panelController?.refreshWallpapers(self.store.allWallpapers(), selectedID: asset.id)
                    }
                    panelController?.showStatus("Downloaded \(asset.title) into your local library.")
                case .failure(let error):
                    panelController?.showStatus("Download failed: \(error.localizedDescription)")
                }
            }
        }

        panelController.onRevealLibrary = { [weak self] in
            self?.store.revealLibrary()
        }

        panelController.onUnlockPremium = { [weak self, weak panelController, weak wallpaperController] in
            guard let self else { return }
            Task {
                let unlocked = await self.premiumManager.purchasePremium()
                panelController?.syncPremium(unlocked: unlocked)
                panelController?.refreshWallpapers(self.store.allWallpapers(), selectedID: self.store.state.selectedWallpaperID)
                if unlocked, let selected = self.store.wallpaper(for: self.store.state.selectedWallpaperID) {
                    wallpaperController?.setWallpaper(selected)
                }
                panelController?.showStatus(unlocked ? "Premium unlocked." : "Premium purchase did not complete.")
            }
        }

        panelController.onRestorePurchases = { [weak self, weak panelController] in
            guard let self else { return }
            Task {
                let restored = await self.premiumManager.restorePurchases()
                panelController?.syncPremium(unlocked: restored)
                panelController?.showStatus(restored ? "Purchases restored." : "No active premium subscription found.")
            }
        }
    }

    private func wireStatus(_ statusController: StatusItemController, panelController: ControlPanelController, wallpaperController: WallpaperController) {
        statusController.onOpenPanel = { [weak panelController] in
            panelController?.showWindow()
        }

        statusController.onNextWallpaper = { [weak self, weak panelController, weak wallpaperController] in
            guard let self else { return }
            let nextAsset = self.nextEligibleWallpaper(after: self.store.state.selectedWallpaperID)
            self.store.selectWallpaper(id: nextAsset.id)
            wallpaperController?.setWallpaper(nextAsset)
            panelController?.refreshWallpapers(self.store.allWallpapers(), selectedID: nextAsset.id)
            panelController?.showStatus("Now playing: \(nextAsset.title)")
        }

        statusController.onToggleMotion = { [weak self, weak panelController, weak wallpaperController] in
            guard let self else { return }
            let enabled = !self.store.state.motionEnabled
            self.store.setMotionEnabled(enabled)
            wallpaperController?.setMotionEnabled(enabled)
            panelController?.sync(motionEnabled: enabled)
        }

        statusController.onToggleLaunchAtLogin = { [weak self, weak panelController] in
            guard let self else { return }
            let nextState = !self.launchAtLoginManager.isEnabled()
            do {
                try self.launchAtLoginManager.setEnabled(nextState)
                self.store.setLaunchAtLoginEnabled(nextState)
                panelController?.sync(launchAtLoginEnabled: nextState)
            } catch {
                panelController?.showStatus("Launch at login failed: \(error.localizedDescription)")
            }
        }

        statusController.onRevealLibrary = { [weak self] in
            self?.store.revealLibrary()
        }

        statusController.onUnlockPremium = { [weak self, weak panelController] in
            guard let self else { return }
            Task {
                let unlocked = await self.premiumManager.purchasePremium()
                panelController?.syncPremium(unlocked: unlocked)
            }
        }

        statusController.onQuit = {
            NSApplication.shared.terminate(nil)
        }
    }

    private func nextEligibleWallpaper(after currentID: String) -> WallpaperAsset {
        let eligible = store.allWallpapers().filter { !$0.isPremium || premiumManager.isUnlocked }
        guard !eligible.isEmpty else {
            return WallpaperCatalog.builtInWallpapers()[0]
        }
        guard let currentIndex = eligible.firstIndex(where: { $0.id == currentID }) else {
            return eligible[0]
        }
        let nextIndex = eligible.index(after: currentIndex)
        return nextIndex == eligible.endIndex ? eligible[0] : eligible[nextIndex]
    }
}
