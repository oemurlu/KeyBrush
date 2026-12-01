import Observation

/// Shared runtime state of the app. Owned by the app and passed down through the environment.
@Observable
final class AppState {
    var lockState: LockState = .idle

    var isLocked: Bool {
        lockState != .idle
    }
}
