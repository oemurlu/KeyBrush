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
}
