import Testing
@testable import KeyBrush

struct UnlockDetectorTests {
    @Test func startsWithNoProgress() {
        let detector = UnlockDetector()

        #expect(detector.progress(at: 100) == 0)
        #expect(!detector.isHolding)
        #expect(!detector.isUnlockRequested(at: 100))
    }

    // MARK: Pointer hold

    @Test func pointerHoldUnlocksAfterThreeSeconds() {
        var detector = UnlockDetector()
        detector.pointerButtonDown(at: 10)

        #expect(detector.progress(at: 11.5) == 0.5)
        #expect(!detector.isUnlockRequested(at: 12.9))
        #expect(detector.isUnlockRequested(at: 13))
        #expect(detector.progress(at: 20) == 1)
    }

    @Test func releasingThePointerEarlyResetsProgress() {
        var detector = UnlockDetector()
        detector.pointerButtonDown(at: 10)
        detector.pointerButtonUp(at: 12)

        #expect(detector.progress(at: 12) == 0)

        detector.pointerButtonDown(at: 20)
        #expect(!detector.isUnlockRequested(at: 22))
        #expect(detector.isUnlockRequested(at: 23))
    }

    @Test func holdContinuesWhileAnyButtonIsStillDown() {
        var detector = UnlockDetector()
        detector.pointerButtonDown(at: 10)
        detector.pointerButtonDown(at: 11)
        detector.pointerButtonUp(at: 12)

        #expect(detector.isUnlockRequested(at: 13))
    }

    @Test func extraButtonUpDoesNotGoNegative() {
        var detector = UnlockDetector()
        detector.pointerButtonUp(at: 5)
        detector.pointerButtonDown(at: 10)

        #expect(detector.isUnlockRequested(at: 13))
    }

    // MARK: Command hold

    @Test func bothCommandKeysUnlockAfterThreeSeconds() {
        var detector = UnlockDetector()
        detector.commandKeysChanged(left: true, right: false, at: 10)
        #expect(!detector.isHolding)

        detector.commandKeysChanged(left: true, right: true, at: 11)
        #expect(!detector.isUnlockRequested(at: 13.9))
        #expect(detector.isUnlockRequested(at: 14))
    }

    @Test func releasingOneCommandKeyResetsProgress() {
        var detector = UnlockDetector()
        detector.commandKeysChanged(left: true, right: true, at: 10)
        detector.commandKeysChanged(left: false, right: true, at: 12)

        #expect(detector.progress(at: 12) == 0)
        #expect(!detector.isUnlockRequested(at: 20))
    }

    @Test func repeatedFlagEventsKeepTheOriginalStart() {
        var detector = UnlockDetector()
        detector.commandKeysChanged(left: true, right: true, at: 10)
        detector.commandKeysChanged(left: true, right: true, at: 12)

        #expect(detector.isUnlockRequested(at: 13))
    }

    // MARK: Combined and options

    @Test func progressFollowsTheLongestHold() {
        var detector = UnlockDetector()
        detector.pointerButtonDown(at: 10)
        detector.commandKeysChanged(left: true, right: true, at: 11.5)

        #expect(detector.progress(at: 11.5) == 0.5)
    }

    @Test func disabledMethodsAreIgnored() {
        var detector = UnlockDetector(allowsPointerHold: false, allowsCommandHold: false)
        detector.pointerButtonDown(at: 10)
        detector.commandKeysChanged(left: true, right: true, at: 10)

        #expect(!detector.isHolding)
        #expect(!detector.isUnlockRequested(at: 100))
    }

    @Test func customHoldDuration() {
        var detector = UnlockDetector(holdDuration: 1)
        detector.pointerButtonDown(at: 0)

        #expect(detector.isUnlockRequested(at: 1))
    }

    @Test func resetClearsEverything() {
        var detector = UnlockDetector()
        detector.pointerButtonDown(at: 10)
        detector.commandKeysChanged(left: true, right: true, at: 10)
        detector.reset()

        #expect(!detector.isHolding)
        #expect(detector.progress(at: 20) == 0)

        // A button-up from before the reset must not break the next hold.
        detector.pointerButtonUp(at: 21)
        detector.pointerButtonDown(at: 22)
        #expect(detector.isUnlockRequested(at: 25))
    }
}
