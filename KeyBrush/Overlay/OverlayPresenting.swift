import AppKit

/// Shows and hides the lock screen on every display.
protocol OverlayPresenting: AnyObject {
    func show(style: ScreenStyle, emptyTouchBar: Bool, unlockMethods: UnlockMethods, touchIDPrompt: NSView?, locale: Locale)
    /// Removes the lock screen and restores the cursor. Safe to call more than once.
    func hide()
}
