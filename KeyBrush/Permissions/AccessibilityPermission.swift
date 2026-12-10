import AppKit
import ApplicationServices
import CoreGraphics

/// `PermissionChecking` backed by the Accessibility trust API and, on macOS 27.3 and later,
/// the event access checks.
final class AccessibilityPermission: PermissionChecking {
    /// Opens Accessibility before macOS 27 and System & App Protection Override on 27.3.
    static let settingsURL = URL(
        string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
    )!

    private let page: PermissionPage

    init(page: PermissionPage = .current) {
        self.page = page
    }

    var isGranted: Bool {
        guard AXIsProcessTrusted() else { return false }
        guard page == .protectionOverride else { return true }
        // On 27.3 "Choose Apps" also makes the process trusted, yet the tap then gets no events.
        // Only "Override System Protections" gives post and listen access.
        return CGPreflightPostEventAccess() && CGPreflightListenEventAccess()
    }

    var isLimited: Bool {
        page == .protectionOverride && AXIsProcessTrusted() && !isGranted
    }

    func openSystemSettings() {
        switch page {
        case .protectionOverride:
            // The prompt shows nothing on 27.3, so go to the page directly.
            NSWorkspace.shared.open(Self.settingsURL)
        case .deviceControl:
            // The prompt adds KeyBrush to the list (switched off) and opens the page.
            promptForTrust()
        case .accessibility:
            // The prompt adds KeyBrush to the list; the page is opened by hand.
            promptForTrust()
            NSWorkspace.shared.open(Self.settingsURL)
        }
    }

    private func promptForTrust() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }
}
