import Foundation
import Testing
@testable import KeyBrush

@MainActor
struct LockSessionTests {
    private let blocker = FakeInputBlocker()
    private let hotKeys = FakeHotKeys()
    private let presentation = FakePresentation()
    private let safetyTimer = FakeSafetyTimer()
    private let clock = TestClock()
    private let session: LockSession
    private var ends: [LockEndReason] { endBox.reasons }
    private let endBox = EndBox()

    final class EndBox {
        var reasons: [LockEndReason] = []
    }

    init() {
        let clock = clock
        session = LockSession(
            inputBlocker: blocker,
            hotKeys: hotKeys,
            presentation: presentation,
            safetyTimer: safetyTimer,
            pollInterval: .seconds(3600), // tests call tick() by hand
            now: { clock.time }
        )
        let endBox = endBox
        session.onEnd = { endBox.reasons.append($0) }
    }

    /// Everything the lock turned on is turned off again.
    private func expectRestored() {
        #expect(!session.isActive)
        #expect(!blocker.status().isRunning)
        #expect(!hotKeys.isDisabled)
        #expect(!presentation.isKiosk)
    }

    // MARK: Start

    @Test func startTurnsOnAllLayers() throws {
        try session.start(policy: .full)

        #expect(session.isActive)
        #expect(blocker.startCount == 1)
        #expect(blocker.lastPolicy == .full)
        #expect(hotKeys.calls == [true])
        #expect(presentation.isKiosk)
        #expect(safetyTimer.lastDelay == LockSession.maximumDuration)
    }

    @Test func pointerOnlyLockKeepsSystemHotKeysOn() throws {
        try session.start(policy: LockPolicy(lockKeyboard: false, lockPointer: true, lockTouchBar: false))

        #expect(hotKeys.calls.isEmpty)
        session.stop()
        #expect(hotKeys.calls.isEmpty)
    }

    @Test func startFailsWhenBlockingFailsAndChangesNothing() {
        blocker.startError = .tapCreationFailed

        #expect(throws: LockSessionError.inputBlockingFailed(.tapCreationFailed)) {
            try session.start(policy: .full)
        }
        #expect(!session.isActive)
        #expect(hotKeys.calls.isEmpty)
        #expect(presentation.enterCount == 0)
        #expect(ends.isEmpty)
    }

    @Test func startTwiceThrows() throws {
        try session.start(policy: .full)

        #expect(throws: LockSessionError.alreadyActive) {
            try session.start(policy: .full)
        }
        #expect(blocker.startCount == 1)
    }

    @Test func emptyPolicyIsRejected() {
        #expect(throws: LockSessionError.nothingToLock) {
            try session.start(policy: LockPolicy(lockKeyboard: false, lockPointer: false, lockTouchBar: false))
        }
    }

    // MARK: Exit paths

    @Test func unlockGestureEndsTheLock() throws {
        try session.start(policy: .full)
        blocker.setStatus { $0.unlockProgress = 0.5 }
        session.tick()
        #expect(session.unlockProgress == 0.5)

        blocker.setStatus {
            $0.unlockProgress = 1
            $0.isUnlockRequested = true
        }
        session.tick()

        expectRestored()
        #expect(ends == [.unlockedByUser])
        #expect(session.unlockProgress == 0)
    }

    @Test func autoUnlockTimeoutEndsTheLock() throws {
        try session.start(policy: .full, autoUnlockAfter: 60)
        #expect(session.remainingTime() == 60)
        #expect(session.remainingFraction() == 1)

        clock.time += 15
        #expect(session.remainingFraction() == 0.75)

        clock.time += 44
        session.tick()
        #expect(session.isActive)
        #expect(session.remainingTime() == 1)

        clock.time += 1
        session.tick()

        expectRestored()
        #expect(ends == [.timedOut])
        #expect(session.remainingTime() == nil)
        #expect(session.remainingFraction() == nil)
    }

    @Test func timedUnlockFillsTheRingThenEnds() throws {
        try session.start(policy: .full)

        session.startTimedUnlock()
        clock.time += 1.5
        session.tick()
        #expect(session.isActive)
        #expect(session.unlockProgress == 0.5)

        session.startTimedUnlock() // a second match doesn't restart the fill
        clock.time += 1.5
        session.tick()
        #expect(ends == [.unlockedByUser])
        expectRestored()
    }

    @Test func timedUnlockDoesNothingWithoutALock() {
        session.startTimedUnlock()
        session.tick()

        #expect(ends.isEmpty)
        #expect(session.unlockProgress == 0)
    }

    @Test func timeoutIsCappedAtTheMaximumDuration() throws {
        try session.start(policy: .full, autoUnlockAfter: 999, maximumDuration: 100)

        #expect(session.remainingTime() == 100)
    }

    @Test func safetyLimitRestoresInputWithoutTheMainActorThenEnds() async throws {
        try session.start(policy: .full)

        safetyTimer.fire()
        // The timer's own work is done before the main actor runs.
        #expect(!blocker.status().isRunning)
        #expect(!hotKeys.isDisabled)

        await Task.yield()
        for _ in 0..<10 where session.isActive {
            try await Task.sleep(for: .milliseconds(10))
        }
        expectRestored()
        #expect(ends == [.safetyLimit])
    }

    @Test func tickAfterSafetyStopReportsSafetyLimit() throws {
        try session.start(policy: .full)

        safetyTimer.fire()
        session.tick()

        #expect(ends == [.safetyLimit])
    }

    @Test func blockerDyingEndsTheLockAsFailed() throws {
        try session.start(policy: .full)

        blocker.setStatus { $0.isRunning = false }
        session.tick()

        expectRestored()
        #expect(ends == [.failed])
    }

    @Test func manualStopRestoresEverythingOnce() throws {
        try session.start(policy: .full)

        session.stop()
        session.stop()

        expectRestored()
        #expect(ends == [.stopped])
        #expect(safetyTimer.lastHandle?.isCancelled == true)
        #expect(presentation.exitCount == 1)
    }

    @Test func canLockAgainAfterAnUnlock() throws {
        try session.start(policy: .full)
        session.stop()
        try session.start(policy: .full)

        #expect(session.isActive)
        #expect(blocker.startCount == 2)
    }
}
