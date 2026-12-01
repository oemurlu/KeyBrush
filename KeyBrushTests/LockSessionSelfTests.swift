import AppKit
import ApplicationServices
import CoreGraphics
import Foundation
import Testing
@testable import KeyBrush

extension RealMacTests {
    /// Full lock on a real Mac: real event tap (only for events this process posts), real CGS hotkeys,
    /// real kiosk options and the real dispatch safety timer.
    @MainActor
    @Suite(.serialized, .enabled(if: AXIsProcessTrusted(), "Needs Device Control / Accessibility permission"))
    struct LockSessionSelfTests {
        private let hotKeys = CGSSystemHotKeys()

        private func makeSession() -> LockSession {
            LockSession(
                inputBlocker: EventTap(sourceProcessID: getpid()),
                hotKeys: hotKeys,
                presentation: KioskPresentation()
            )
        }

        private func waitUntilInactive(_ session: LockSession) async throws {
            for _ in 0..<100 where session.isActive {
                try await Task.sleep(for: .milliseconds(20))
            }
        }

        private func postCommandFlags(_ flags: UInt64) {
            let event = CGEvent(keyboardEventSource: nil, virtualKey: 0x37, keyDown: true)
            event?.type = .flagsChanged
            event?.flags = CGEventFlags(rawValue: flags)
            event?.post(tap: .cghidEventTap)
        }

        @Test func holdingBothCommandKeysUnlocksAndRestoresEverything() async throws {
            let session = makeSession()
            var reason: LockEndReason?
            session.onEnd = { reason = $0 }

            try session.start(policy: .full, detector: UnlockDetector(holdDuration: 0.2))
            #expect(hotKeys.areHotKeysDisabled() == true)

            postCommandFlags(0x100000 | EventClassifier.leftCommandMask | EventClassifier.rightCommandMask)
            try await waitUntilInactive(session)
            postCommandFlags(0)

            #expect(reason == .unlockedByUser)
            #expect(hotKeys.areHotKeysDisabled() == false)
            #expect(NSApp.presentationOptions.isEmpty)
        }

        @Test func safetyLimitEndsALockNobodyUnlocks() async throws {
            let session = makeSession()
            var reason: LockEndReason?
            session.onEnd = { reason = $0 }

            try session.start(policy: .full, maximumDuration: 0.3)
            try await waitUntilInactive(session)

            #expect(reason == .safetyLimit)
            #expect(hotKeys.areHotKeysDisabled() == false)
        }

        @Test func autoUnlockTimeoutEndsTheLock() async throws {
            let session = makeSession()
            var reason: LockEndReason?
            session.onEnd = { reason = $0 }

            try session.start(policy: .full, autoUnlockAfter: 0.2)
            try await waitUntilInactive(session)

            #expect(reason == .timedOut)
            #expect(hotKeys.areHotKeysDisabled() == false)
        }
    }
}
