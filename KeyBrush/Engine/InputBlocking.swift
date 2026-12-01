import Foundation

/// Blocks input during a lock and watches for the unlock gesture.
///
/// The real implementation is `EventTap`; tests use a fake.
nonisolated protocol InputBlocking: AnyObject, Sendable {
    /// Starts blocking. Throws if blocking is already running or the system refuses the tap.
    func start(policy: LockPolicy, detector: UnlockDetector) throws(InputBlockingError)
    /// Stops blocking. Safe to call more than once and from any thread.
    func stop()
    /// Current state. Cheap; meant to be polled.
    func status() -> InputBlockingStatus
}
