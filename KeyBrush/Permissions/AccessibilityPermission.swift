import AppKit
import ApplicationServices

/// `PermissionChecking` backed by the Accessibility trust API.
///
/// Phase 0 showed that on macOS 27 this trust covers "Device Control and Data Access",
/// and that the system never asks by itself — the app has to send the user there.
final class AccessibilityPermission: PermissionChecking {
    /// Before macOS 27 the Accessibility list has its own page.
    static let legacySettingsURL = URL(
        string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
    )!

    var isGranted: Bool {
        AXIsProcessTrusted()
    }

    func openSystemSettings() {
        // Asking with the prompt option adds KeyBrush to the list (switched off) and opens the
        // right page: "Device Control and Data Access" on macOS 27, an alert with a button before.
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)

        if #unavailable(macOS 27) {
            NSWorkspace.shared.open(Self.legacySettingsURL)
        }
    }
}
