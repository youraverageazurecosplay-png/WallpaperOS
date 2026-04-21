import AppKit

final class ControlPanelController: NSWindowController {
    var onWallpaperSelection: ((String) -> Void)?
    var onMotionChange: ((Bool) -> Void)?
    var onOverlayChange: ((Bool) -> Void)?
    var onLaunchAtLoginChange: ((Bool) -> Void)?
    var onImportVideo: (() -> Void)?
    var onDownloadVideo: ((String, String?) -> Void)?
    var onRevealLibrary: (() -> Void)?
    var onUnlockPremium: (() -> Void)?
    var onRestorePurchases: (() -> Void)?

    private let wallpaperPopUp = NSPopUpButton(frame: .zero, pullsDown: false)
    private let motionToggle = NSButton(checkboxWithTitle: "Enable animation", target: nil, action: nil)
    private let overlayToggle = NSButton(checkboxWithTitle: "Show wallpaper title", target: nil, action: nil)
    private let launchToggle = NSButton(checkboxWithTitle: "Open on launch", target: nil, action: nil)
    private let downloadURLField = NSTextField(string: "")
    private let downloadTitleField = NSTextField(string: "")
    private let premiumLabel = NSTextField(labelWithString: "Premium locked")
    private let statusLabel = NSTextField(labelWithString: "Ready")

    init() {
        let contentSize = NSSize(width: 520, height: 380)
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: contentSize),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Wallper Mac"
        window.center()
        super.init(window: window)

        let contentView = NSView(frame: NSRect(origin: .zero, size: contentSize))
        window.contentView = contentView

        let titleLabel = NSTextField(labelWithString: "Animated wallpapers for macOS")
        titleLabel.font = NSFont.systemFont(ofSize: 26, weight: .bold)
        titleLabel.frame = NSRect(x: 24, y: 330, width: 420, height: 30)
        contentView.addSubview(titleLabel)

        let subtitle = NSTextField(labelWithString: "Built-in scenes, imported videos, downloaded wallpapers, and launch-at-login.")
        subtitle.textColor = .secondaryLabelColor
        subtitle.frame = NSRect(x: 24, y: 306, width: 470, height: 20)
        contentView.addSubview(subtitle)

        let wallpaperLabel = NSTextField(labelWithString: "Wallpaper")
        wallpaperLabel.frame = NSRect(x: 24, y: 265, width: 80, height: 24)
        contentView.addSubview(wallpaperLabel)

        wallpaperPopUp.target = self
        wallpaperPopUp.action = #selector(wallpaperChanged)
        wallpaperPopUp.frame = NSRect(x: 110, y: 260, width: 300, height: 30)
        contentView.addSubview(wallpaperPopUp)

        let importButton = NSButton(title: "Import Video", target: self, action: #selector(importVideo))
        importButton.frame = NSRect(x: 24, y: 220, width: 120, height: 30)
        contentView.addSubview(importButton)

        let revealButton = NSButton(title: "Reveal Library", target: self, action: #selector(revealLibrary))
        revealButton.frame = NSRect(x: 154, y: 220, width: 120, height: 30)
        contentView.addSubview(revealButton)

        let urlLabel = NSTextField(labelWithString: "Video URL")
        urlLabel.frame = NSRect(x: 24, y: 180, width: 80, height: 24)
        contentView.addSubview(urlLabel)

        downloadURLField.placeholderString = "https://example.com/wallpaper.mp4"
        downloadURLField.frame = NSRect(x: 110, y: 176, width: 300, height: 26)
        contentView.addSubview(downloadURLField)

        let nameLabel = NSTextField(labelWithString: "Save As")
        nameLabel.frame = NSRect(x: 24, y: 145, width: 80, height: 24)
        contentView.addSubview(nameLabel)

        downloadTitleField.placeholderString = "Neon Coast"
        downloadTitleField.frame = NSRect(x: 110, y: 141, width: 180, height: 26)
        contentView.addSubview(downloadTitleField)

        let downloadButton = NSButton(title: "Download", target: self, action: #selector(downloadVideo))
        downloadButton.frame = NSRect(x: 306, y: 140, width: 104, height: 28)
        contentView.addSubview(downloadButton)

        motionToggle.target = self
        motionToggle.action = #selector(motionChanged)
        motionToggle.frame = NSRect(x: 24, y: 102, width: 160, height: 24)
        contentView.addSubview(motionToggle)

        overlayToggle.target = self
        overlayToggle.action = #selector(overlayChanged)
        overlayToggle.frame = NSRect(x: 190, y: 102, width: 160, height: 24)
        contentView.addSubview(overlayToggle)

        launchToggle.target = self
        launchToggle.action = #selector(launchChanged)
        launchToggle.frame = NSRect(x: 352, y: 102, width: 140, height: 24)
        contentView.addSubview(launchToggle)

        premiumLabel.frame = NSRect(x: 24, y: 62, width: 180, height: 22)
        premiumLabel.font = NSFont.systemFont(ofSize: 13, weight: .semibold)
        contentView.addSubview(premiumLabel)

        let unlockButton = NSButton(title: "Unlock Premium", target: self, action: #selector(unlockPremium))
        unlockButton.frame = NSRect(x: 210, y: 56, width: 130, height: 30)
        contentView.addSubview(unlockButton)

        let restoreButton = NSButton(title: "Restore", target: self, action: #selector(restorePurchases))
        restoreButton.frame = NSRect(x: 348, y: 56, width: 84, height: 30)
        contentView.addSubview(restoreButton)

        statusLabel.frame = NSRect(x: 24, y: 22, width: 460, height: 18)
        statusLabel.textColor = .secondaryLabelColor
        contentView.addSubview(statusLabel)
    }

    required init?(coder: NSCoder) {
        nil
    }

    func refreshWallpapers(_ wallpapers: [WallpaperAsset], selectedID: String) {
        wallpaperPopUp.removeAllItems()
        for asset in wallpapers {
            wallpaperPopUp.addItem(withTitle: asset.menuTitle)
            wallpaperPopUp.lastItem?.representedObject = asset.id
        }
        if let index = wallpapers.firstIndex(where: { $0.id == selectedID }) {
            wallpaperPopUp.selectItem(at: index)
        }
    }

    func sync(motionEnabled: Bool) {
        motionToggle.state = motionEnabled ? .on : .off
    }

    func sync(showsOverlay: Bool) {
        overlayToggle.state = showsOverlay ? .on : .off
    }

    func sync(launchAtLoginEnabled: Bool) {
        launchToggle.state = launchAtLoginEnabled ? .on : .off
    }

    func syncPremium(unlocked: Bool) {
        premiumLabel.stringValue = unlocked ? "Premium active" : "Premium locked"
        premiumLabel.textColor = unlocked ? .systemGreen : .systemOrange
    }

    func showStatus(_ text: String) {
        statusLabel.stringValue = text
    }

    func showWindow() {
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc
    private func wallpaperChanged() {
        guard let id = wallpaperPopUp.selectedItem?.representedObject as? String else { return }
        onWallpaperSelection?(id)
    }

    @objc
    private func motionChanged() {
        onMotionChange?(motionToggle.state == .on)
    }

    @objc
    private func overlayChanged() {
        onOverlayChange?(overlayToggle.state == .on)
    }

    @objc
    private func launchChanged() {
        onLaunchAtLoginChange?(launchToggle.state == .on)
    }

    @objc
    private func importVideo() {
        onImportVideo?()
    }

    @objc
    private func downloadVideo() {
        onDownloadVideo?(downloadURLField.stringValue, downloadTitleField.stringValue)
    }

    @objc
    private func revealLibrary() {
        onRevealLibrary?()
    }

    @objc
    private func unlockPremium() {
        onUnlockPremium?()
    }

    @objc
    private func restorePurchases() {
        onRestorePurchases?()
    }
}
