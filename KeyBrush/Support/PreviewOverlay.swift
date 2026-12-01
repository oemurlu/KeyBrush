/// No-op `OverlayPresenting` for SwiftUI previews.
final class PreviewOverlay: OverlayPresenting {
    func show(style: ScreenStyle, emptyTouchBar: Bool) {}
    func hide() {}
}
