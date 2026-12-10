import ApplicationServices
import Testing
@testable import KeyBrush

extension RealMacTests {
    /// Reads the real permission without changing it.
    @MainActor
    struct AccessibilityPermissionTests {
        @Test func matchesTheSystemTrustState() {
            #expect(AccessibilityPermission(page: .deviceControl).isGranted == AXIsProcessTrusted())
        }

        @Test func settingsLinkPointsAtAccessibility() {
            #expect(AccessibilityPermission.settingsURL.absoluteString.contains("Privacy_Accessibility"))
        }
    }
}
