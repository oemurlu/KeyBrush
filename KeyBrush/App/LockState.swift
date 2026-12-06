import Foundation

/// Where the app is in the lock cycle.
enum LockState: Equatable, Sendable {
    /// No lock; input works normally.
    case idle
    /// A lock was requested and is being set up.
    case locking
    /// Input is blocked until the user unlocks or the timeout ends.
    case locked
}

extension LockState {
    /// Update checks would open a window over the lock screen and take its focus, so they wait.
    var allowsUpdateChecks: Bool { self == .idle }
}
