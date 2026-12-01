import Foundation

/// What a lock blocks. Pure value type; built from the user's settings when a lock starts.
nonisolated struct LockPolicy: Equatable, Sendable {
    var keyboard: Bool
    var modifiers: Bool
    var mediaKeys: Bool
    var pointer: Bool
    var touchBar: Bool

    /// Blocks everything.
    static let full = LockPolicy(keyboard: true, modifiers: true, mediaKeys: true, pointer: true, touchBar: true)

    /// Whether an event of this kind is dropped during the lock.
    func blocks(_ kind: InputKind) -> Bool {
        switch kind {
        case .key: keyboard
        case .modifier: modifiers
        case .mediaKey: mediaKeys
        case .pointerMove, .pointerButton, .scroll, .gesture: pointer
        // Unknown events are blocked whenever anything is locked, so nothing slips through by accident.
        case .other: isLockingAnything
        }
    }

    /// Whether the system hotkeys (⌘Tab, Spotlight, …) have to be turned off.
    /// They are keyboard shortcuts, so this follows the keyboard setting.
    var needsSystemHotKeysOff: Bool {
        keyboard || modifiers || mediaKeys
    }

    var isLockingAnything: Bool {
        keyboard || modifiers || mediaKeys || pointer || touchBar
    }
}

extension LockPolicy {
    /// Policy for the user's settings. The keyboard setting covers keys, modifiers and media keys.
    nonisolated init(lockKeyboard: Bool, lockPointer: Bool, lockTouchBar: Bool) {
        self.init(
            keyboard: lockKeyboard,
            modifiers: lockKeyboard,
            mediaKeys: lockKeyboard,
            pointer: lockPointer,
            touchBar: lockTouchBar
        )
    }
}
