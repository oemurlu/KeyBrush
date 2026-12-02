import AppKit

/// Touch ID as an extra way to end a lock. Behind a protocol so the coordinator can be tested.
protocol BiometricUnlocking {
    /// Touch ID is set up on this Mac.
    var isAvailable: Bool { get }
    /// Waits for a finger and calls `onSuccess` once. Keeps waiting after a failed try until `cancel()`.
    /// Returns the view that shows the Touch ID prompt inside the lock screen. It is paired with the
    /// request before the request starts, so the system doesn't open its own dialog (which can't be
    /// dismissed while keyboard and mouse are locked).
    func begin(onSuccess: @escaping @MainActor () -> Void) -> NSView?
    func cancel()
}
