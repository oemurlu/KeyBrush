import Carbon

/// Secure event input is on while some app's password field has focus.
/// While it is on, the event tap cannot see key presses (see the Phase 0 / #9 findings).
enum SecureInput {
    static var isEnabled: Bool {
        IsSecureEventInputEnabled()
    }
}
