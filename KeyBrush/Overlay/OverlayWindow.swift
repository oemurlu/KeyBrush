import AppKit
import SwiftUI

/// Borderless full-screen window above everything else (`.screenSaver` level).
///
/// It can become the key window and swallows every key event. This matters when another app
/// has secure input on: the event tap cannot see key presses then, so they go to the key window —
/// which is this one, and here they do nothing.
final class OverlayWindow: NSWindow {
    /// When `true`, the app's Touch Bar area is empty while this window has focus.
    /// System Control Strip buttons send media-key events, which the event tap already blocks.
    private let showsEmptyTouchBar: Bool

    init(screen: NSScreen, rootView: some View, showsEmptyTouchBar: Bool = true) {
        self.showsEmptyTouchBar = showsEmptyTouchBar
        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        setFrame(screen.frame, display: false)
        level = .screenSaver
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isReleasedWhenClosed = false
        animationBehavior = .none
        contentView = NSHostingView(rootView: rootView)
    }

    override func makeTouchBar() -> NSTouchBar? {
        showsEmptyTouchBar ? NSTouchBar() : super.makeTouchBar()
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    // Swallow all keyboard input.
    override func keyDown(with event: NSEvent) {}
    override func keyUp(with event: NSEvent) {}
    override func flagsChanged(with event: NSEvent) {}
    override func performKeyEquivalent(with event: NSEvent) -> Bool { true }
}
