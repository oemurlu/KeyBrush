/// Touch ID as an extra way to end a lock. Behind a protocol so the coordinator can be tested.
protocol BiometricUnlocking {
    /// Touch ID is set up on this Mac.
    var isAvailable: Bool { get }
    /// Waits for a finger and calls `onSuccess` once. Keeps waiting after a failed try until `cancel()`.
    func begin(onSuccess: @escaping @MainActor () -> Void)
    func cancel()
}
