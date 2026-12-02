import Foundation

/// The Mac's own language list (System Settings › General › Language & Region), ignoring any
/// language set just for KeyBrush. `Locale.preferredLanguages` would include KeyBrush's own choice.
nonisolated enum SystemLanguages {
    static func preferred() -> [String] {
        let value = CFPreferencesCopyValue(
            "AppleLanguages" as CFString,
            kCFPreferencesAnyApplication,
            kCFPreferencesCurrentUser,
            kCFPreferencesAnyHost
        )
        return value as? [String] ?? Locale.preferredLanguages
    }
}
