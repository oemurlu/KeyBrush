import AppKit

/// `PresentationControlling` backed by `NSApplication.presentationOptions`.
/// The options only take effect while KeyBrush is the active app; the lock overlay keeps it frontmost.
final class KioskPresentation: PresentationControlling {
    static let kioskOptions: NSApplication.PresentationOptions = [
        .hideDock,
        .hideMenuBar,
        .disableProcessSwitching,
        .disableForceQuit,
        .disableSessionTermination,
        .disableHideApplication,
    ]

    private var savedOptions: NSApplication.PresentationOptions?

    func enterKioskMode() {
        if savedOptions == nil {
            savedOptions = NSApp.presentationOptions
        }
        NSApp.activate()
        NSApp.presentationOptions = Self.kioskOptions
    }

    func exitKioskMode() {
        guard let savedOptions else { return }
        NSApp.presentationOptions = savedOptions
        self.savedOptions = nil
    }
}
