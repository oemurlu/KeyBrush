import AppKit
import Testing
@testable import KeyBrush

extension RealMacTests {
    @MainActor
    @Suite(.serialized)
    struct KioskPresentationTests {
        @Test func appliesKioskOptionsAndRestoresThePreviousOnes() {
            let original = NSApp.presentationOptions
            let kiosk = KioskPresentation()

            kiosk.enterKioskMode()
            #expect(NSApp.presentationOptions == KioskPresentation.kioskOptions)

            kiosk.exitKioskMode()
            #expect(NSApp.presentationOptions == original)
        }

        @Test func enteringTwiceStillRestoresTheOriginalOptions() {
            let original = NSApp.presentationOptions
            let kiosk = KioskPresentation()

            kiosk.enterKioskMode()
            kiosk.enterKioskMode()
            kiosk.exitKioskMode()

            #expect(NSApp.presentationOptions == original)
        }

        @Test func exitWithoutEnterDoesNothing() {
            let original = NSApp.presentationOptions

            KioskPresentation().exitKioskMode()

            #expect(NSApp.presentationOptions == original)
        }
    }
}
