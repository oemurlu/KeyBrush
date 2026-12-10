import AppKit

/// `ActivationControlling` backed by `NSApplication`.
struct AppKitActivation: ActivationControlling {
    func setShowsInDock(_ showsInDock: Bool) {
        NSApp.setActivationPolicy(showsInDock ? .regular : .accessory)
    }

    func activate() {
        NSApp.activate()
    }

    func terminate() {
        NSApp.terminate(nil)
    }

    func relaunch() {
        // A small shell waits until this copy has quit, then opens the app again.
        // macOS 27.3 keeps a process's first answer to the event access checks,
        // so a grant made while KeyBrush runs only shows in a new process.
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = [
            "-c",
            "while /bin/kill -0 \"$1\" 2>/dev/null; do /bin/sleep 0.2; done; /usr/bin/open \"$2\"",
            "relaunch",
            String(ProcessInfo.processInfo.processIdentifier),
            Bundle.main.bundlePath,
        ]
        do {
            try process.run()
        } catch {
            return
        }
        NSApp.terminate(nil)
    }

    func setAppearance(_ mode: AppearanceMode) {
        switch mode {
        case .system: NSApp.appearance = nil
        case .light: NSApp.appearance = NSAppearance(named: .aqua)
        case .dark: NSApp.appearance = NSAppearance(named: .darkAqua)
        }
    }
}
