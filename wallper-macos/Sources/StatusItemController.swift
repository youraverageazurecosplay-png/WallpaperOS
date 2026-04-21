import AppKit

final class StatusItemController {
    var onOpenPanel: (() -> Void)?
    var onNextWallpaper: (() -> Void)?
    var onToggleMotion: (() -> Void)?
    var onToggleLaunchAtLogin: (() -> Void)?
    var onRevealLibrary: (() -> Void)?
    var onUnlockPremium: (() -> Void)?
    var onImportVideo: (() -> Void)?
    var onQuit: (() -> Void)?

    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    init() {
        updateButtonTitle()
        
        let menu = NSMenu()
        menu.addItem(withTitle: "Open Control Panel", action: #selector(openPanel), keyEquivalent: "")
        menu.addItem(withTitle: "Next Wallpaper", action: #selector(nextWallpaper), keyEquivalent: "")
        menu.addItem(withTitle: "Toggle Motion", action: #selector(toggleMotion), keyEquivalent: "")
        menu.addItem(withTitle: "Toggle Open on Launch", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        menu.addItem(.separator())
        
        let importItem = NSMenuItem(title: "Import Video...", action: #selector(importVideo), keyEquivalent: "")
        importItem.target = self
        menu.addItem(importItem)
        
        menu.addItem(withTitle: "Reveal Library", action: #selector(revealLibrary), keyEquivalent: "")
        menu.addItem(withTitle: "Unlock Premium", action: #selector(unlockPremium), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit", action: #selector(quit), keyEquivalent: "q")
        menu.items.forEach { $0.target = self }
        item.menu = menu
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(premiumStatusChanged),
            name: .premiumStatusChanged,
            object: nil
        )
    }
    
    private func updateButtonTitle() {
        let isPremium = PreferencesManager.shared.isPremium
        item.button?.title = isPremium ? "WP" : "TB"
    }
    
    @objc
    private func premiumStatusChanged() {
        updateButtonTitle()
    }

    @objc
    private func openPanel() {
        onOpenPanel?()
    }

    @objc
    private func nextWallpaper() {
        onNextWallpaper?()
    }

    @objc
    private func toggleMotion() {
        onToggleMotion?()
    }

    @objc
    private func toggleLaunchAtLogin() {
        onToggleLaunchAtLogin?()
    }
    
    @objc
    private func importVideo() {
        onImportVideo?()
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
    private func quit() {
        onQuit?()
    }
}
