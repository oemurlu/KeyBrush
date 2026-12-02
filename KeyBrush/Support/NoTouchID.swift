import AppKit

/// Touch ID that is never available. For previews.
struct NoTouchID: BiometricUnlocking {
    var isAvailable: Bool { false }
    func begin(onSuccess: @escaping @MainActor () -> Void) -> NSView? { nil }
    func cancel() {}
}
