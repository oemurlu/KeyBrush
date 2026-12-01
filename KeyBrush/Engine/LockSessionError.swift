import Foundation

enum LockSessionError: Error, Equatable, Sendable {
    /// A lock is already running.
    case alreadyActive
    /// The policy does not lock anything.
    case nothingToLock
    /// Input blocking could not start (usually a missing permission).
    case inputBlockingFailed(InputBlockingError)
}
