import QuartzCore

final class DisplayLinkDriver {
    private let callback: () -> Void
    private var timer: CVDisplayLink?

    init(callback: @escaping () -> Void) {
        self.callback = callback
    }

    func start() {
        guard timer == nil else { return }

        var link: CVDisplayLink?
        CVDisplayLinkCreateWithActiveCGDisplays(&link)
        guard let link else { return }

        CVDisplayLinkSetOutputCallback(link, { _, _, _, _, _, userInfo in
            guard let userInfo else { return kCVReturnError }
            let driver = Unmanaged<DisplayLinkDriver>.fromOpaque(userInfo).takeUnretainedValue()
            DispatchQueue.main.async {
                driver.callback()
            }
            return kCVReturnSuccess
        }, Unmanaged.passUnretained(self).toOpaque())

        timer = link
        CVDisplayLinkStart(link)
    }

    func stop() {
        guard let timer else { return }
        CVDisplayLinkStop(timer)
        self.timer = nil
    }
}
