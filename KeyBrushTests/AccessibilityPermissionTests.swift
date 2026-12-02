import ApplicationServices
import Testing
@testable import KeyBrush

extension RealMacTests {
    /// Reads the real permission without changing it.
    @MainActor
    struct AccessibilityPermissionTests {
        @Test func matchesTheSystemTrustState() {
            #expect(AccessibilityPermission().isGranted == AXIsProcessTrusted())
        }

        @Test func legacySettingsLinkPointsAtAccessibility() {
            #expect(AccessibilityPermission.legacySettingsURL.absoluteString.contains("Privacy_Accessibility"))
        }
    }
}
