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

    func setAppearance(_ mode: AppearanceMode) {
        switch mode {
        case .system: NSApp.appearance = nil
        case .light: NSApp.appearance = NSAppearance(named: .aqua)
        case .dark: NSApp.appearance = NSAppearance(named: .darkAqua)
        }
    }
}
