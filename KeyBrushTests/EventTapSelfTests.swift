import ApplicationServices
import CoreGraphics
import Foundation
import Testing
@testable import KeyBrush

extension RealMacTests {
    /// Runs a real event tap that only handles events posted by this test process,
    /// so the user's own input is never blocked. Skipped when the app has no permission.
    @Suite(.serialized, .enabled(if: AXIsProcessTrusted(), "Needs Device Control / Accessibility permission"))
    struct EventTapSelfTests {
        private let tap = EventTap(sourceProcessID: getpid())

        /// F19: a key with no default action, in case a synthetic event ever gets through.
        private static let harmlessKey: CGKeyCode = 0x50

        private func post(_ event: CGEvent?) {
            event?.post(tap: .cghidEventTap)
        }

        private func postKeyPress() {
            post(CGEvent(keyboardEventSource: nil, virtualKey: Self.harmlessKey, keyDown: true))
            post(CGEvent(keyboardEventSource: nil, virtualKey: Self.harmlessKey, keyDown: false))
        }

        private func postCommandFlags(_ flags: UInt64) {
            let event = CGEvent(keyboardEventSource: nil, virtualKey: 0x37, keyDown: true)
            event?.type = .flagsChanged
            event?.flags = CGEventFlags(rawValue: flags)
            post(event)
        }

        @Test func blocksSyntheticKeysAndRecordsThem() async throws {
            try tap.start(policy: .full, detector: UnlockDetector())
            defer { tap.stop() }

            postKeyPress()
            try await Task.sleep(for: .milliseconds(300))

            let status = tap.status()
            #expect(status.isRunning)
            #expect(status.seenEvents >= 2)
            #expect(status.blockedEvents >= 2)
        }

        @Test func letsEventsThroughWhenPolicyAllowsThem() async throws {
            let policy = LockPolicy(lockKeyboard: false, lockPointer: true, lockTouchBar: false)
            try tap.start(policy: policy, detector: UnlockDetector())
            defer { tap.stop() }

            postKeyPress()
            try await Task.sleep(for: .milliseconds(300))

            let status = tap.status()
            #expect(status.seenEvents >= 2)
            #expect(status.blockedEvents == 0)
        }

        @Test func bothCommandKeysRequestUnlock() async throws {
            try tap.start(policy: .full, detector: UnlockDetector(holdDuration: 0.2))
            defer { tap.stop() }

            let command: UInt64 = 0x100000
            postCommandFlags(command | EventClassifier.leftCommandMask | EventClassifier.rightCommandMask)
            try await Task.sleep(for: .milliseconds(500))

            #expect(tap.status().isUnlockRequested)

            postCommandFlags(0)
            try await Task.sleep(for: .milliseconds(100))
            #expect(!tap.status().isUnlockRequested)
        }

        @Test func startTwiceThrowsAndStopIsIdempotent() throws {
            try tap.start(policy: .full, detector: UnlockDetector())

            #expect(throws: InputBlockingError.alreadyRunning) {
                try tap.start(policy: .full, detector: UnlockDetector())
            }

            tap.stop()
            tap.stop()
            #expect(!tap.status().isRunning)

            // Can start again after a stop.
            try tap.start(policy: .full, detector: UnlockDetector())
            tap.stop()
        }
    }
}
