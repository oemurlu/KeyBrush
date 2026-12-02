/// Touch ID that is never available. For previews.
struct NoTouchID: BiometricUnlocking {
    var isAvailable: Bool { false }
    func begin(onSuccess: @escaping @MainActor () -> Void) {}
    func cancel() {}
}
