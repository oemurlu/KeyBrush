import Foundation

/// User-facing text for a lock that could not start.
nonisolated enum LockErrorText {
    static func message(for error: LockSessionError, locale: Locale = .current) -> String {
        let text: LocalizedStringResource = switch error {
        case .nothingToLock:
            "Nothing is selected to lock. Turn something on in Options › What to Lock."
        case .inputBlockingFailed:
            "KeyBrush needs permission to lock the keyboard and mouse. Allow it in System Settings › Privacy & Security."
        case .alreadyActive:
            "A lock is already running."
        }
        return LocalizedText.string(text, locale: locale)
    }
}
