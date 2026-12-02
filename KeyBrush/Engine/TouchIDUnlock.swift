import LocalAuthentication

/// Unlocks with Touch ID through LocalAuthentication.
///
/// Touch ID goes through the Secure Enclave, not the HID event stream, so it still works while the
/// event tap blocks every key and click. Biometrics only: the password fallback would need typing.
final class TouchIDUnlock: BiometricUnlocking {
    /// Pause before asking again after a failed or system-cancelled try, so a bad state can't spin.
    static let retryDelay: Duration = .seconds(1)

    private var task: Task<Void, Never>?
    private var context: LAContext?

    var isAvailable: Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
    }

    func begin(onSuccess: @escaping @MainActor () -> Void) {
        cancel()
        task = Task { [weak self] in
            while !Task.isCancelled {
                let context = LAContext()
                context.localizedFallbackTitle = ""
                self?.context = context
                do {
                    try await context.evaluatePolicy(
                        .deviceOwnerAuthenticationWithBiometrics,
                        localizedReason: String(localized: "unlock the keyboard and mouse")
                    )
                    guard !Task.isCancelled else { return }
                    onSuccess()
                    return
                } catch let error as LAError where Self.isFinal(error.code) {
                    return
                } catch {
                    try? await Task.sleep(for: Self.retryDelay)
                }
            }
        }
    }

    func cancel() {
        task?.cancel()
        task = nil
        context?.invalidate()
        context = nil
    }

    /// Errors where trying again can't help.
    nonisolated static func isFinal(_ code: LAError.Code) -> Bool {
        switch code {
        case .appCancel, .biometryNotAvailable, .biometryNotEnrolled, .biometryLockout, .passcodeNotSet:
            true
        default:
            false
        }
    }
}
