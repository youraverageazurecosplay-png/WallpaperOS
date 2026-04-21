import AppKit

let app = NSApplication.shared

app.setActivationPolicy(.accessory)

Task { @MainActor in
    let delegate = AppDelegate()
    app.delegate = delegate
    app.run()
}
