import AppKit

/// No-op `OverlayPresenting` for SwiftUI previews.
final class PreviewOverlay: OverlayPresenting {
    func show(style: ScreenStyle, emptyTouchBar: Bool, unlockMethods: UnlockMethods, touchIDPrompt: NSView?, locale: Locale) {}
    func hide() {}
}
