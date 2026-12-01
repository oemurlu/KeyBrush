import AppKit

/// Hides the cursor and detaches it from the mouse/trackpad during a lock.
final class CursorControl {
    private(set) var isHidden = false

    func hide() {
        guard !isHidden else { return }
        NSCursor.hide()
        CGAssociateMouseAndMouseCursorPosition(0)
        isHidden = true
    }

    func show() {
        guard isHidden else { return }
        CGAssociateMouseAndMouseCursorPosition(1)
        NSCursor.unhide()
        isHidden = false
    }
}
