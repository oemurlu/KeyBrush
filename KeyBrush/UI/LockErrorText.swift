import Foundation

/// User-facing text for a lock that could not start.
nonisolated enum LockErrorText {
    static func message(for error: LockSessionError) -> String {
        switch error {
        case .nothingToLock:
            String(localized: "Nothing is selected to lock. Turn something on in Options › What to Lock.")
        case .inputBlockingFailed:
            String(localized: "KeyBrush needs permission to lock the keyboard and mouse. Allow it in System Settings › Privacy & Security.")
        case .alreadyActive:
            String(localized: "A lock is already running.")
        }
    }
}
