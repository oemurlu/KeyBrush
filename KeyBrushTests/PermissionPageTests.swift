import Foundation
import Testing
@testable import KeyBrush

@MainActor
struct PermissionPageTests {
    private func page(_ major: Int, _ minor: Int) -> PermissionPage {
        PermissionPage(version: OperatingSystemVersion(majorVersion: major, minorVersion: minor, patchVersion: 0))
    }

    @Test func olderMacsUseAccessibility() {
        #expect(page(15, 6) == .accessibility)
        #expect(page(26, 4) == .accessibility)
    }

    @Test func earlyMacOS27UsesDeviceControl() {
        #expect(page(27, 0) == .deviceControl)
        #expect(page(27, 2) == .deviceControl)
    }

    @Test func macOS27Point3AndLaterUseProtectionOverride() {
        #expect(page(27, 3) == .protectionOverride)
        #expect(page(27, 4) == .protectionOverride)
        #expect(page(28, 0) == .protectionOverride)
    }
}
