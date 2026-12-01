import Testing
@testable import KeyBrush

@MainActor
struct AppStateTests {
    @Test func startsIdleAndUnlocked() {
        let state = AppState()

        #expect(state.lockState == .idle)
        #expect(!state.isLocked)
    }

    @Test(arguments: [LockState.locking, .locked])
    func countsAsLockedOnceALockStarts(_ lockState: LockState) {
        let state = AppState()
        state.lockState = lockState

        #expect(state.isLocked)
    }
}
