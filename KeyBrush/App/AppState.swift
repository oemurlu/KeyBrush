import Observation

/// Shared runtime state of the app. Owned by the coordinator and read by the views.
@Observable
final class AppState {
    var lockState: LockState = .idle
    /// Why the last lock ended, for the UI after an unlock.
    var lastEndReason: LockEndReason?
    /// Why the last lock could not start, if it failed.
    var lastLockError: LockSessionError?

    var isLocked: Bool {
        lockState != .idle
    }
}
