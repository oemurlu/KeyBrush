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
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: configuration) { _, error in
            guard error == nil else { return }
            Task { @MainActor in
                NSApp.terminate(nil)
            }
        }
    }

    func setAppearance(_ mode: AppearanceMode) {
        switch mode {
        case .system: NSApp.appearance = nil
        case .light: NSApp.appearance = NSAppearance(named: .aqua)
        case .dark: NSApp.appearance = NSAppearance(named: .darkAqua)
        }
    }
}
