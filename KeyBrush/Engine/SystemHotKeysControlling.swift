import Foundation

/// Turns the system-wide hotkeys (⌘Tab, ⌘Space, Spotlight, Dictation, Mission Control…) off and on.
///
/// On macOS 27 the WindowServer handles these before any event tap, so the tap alone cannot block them.
nonisolated protocol SystemHotKeysControlling: Sendable {
    /// Returns `true` if the change was accepted.
    @discardableResult
    func setHotKeysDisabled(_ disabled: Bool) -> Bool
}
