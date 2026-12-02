import AppKit
import SwiftUI
import Testing
@testable import KeyBrush

extension RealMacTests {
    /// Shows the real lock screen windows for a moment and checks them.
    @MainActor
    struct OverlayControllerTests {
        private func makeController() -> OverlayController {
            OverlayController(
                session: LockSession(
                    inputBlocker: FakeInputBlocker(),
                    hotKeys: FakeHotKeys(),
                    presentation: FakePresentation()
                )
            )
        }

        private var overlayWindows: [NSWindow] {
            NSApp.windows.filter { $0 is OverlayWindow && $0.isVisible }
        }

        @Test func coversEveryDisplayAboveOtherWindows() {
            let controller = makeController()

            controller.show(style: .black, emptyTouchBar: true, unlockMethods: .holdMethods, touchIDPrompt: nil, locale: .current)
            defer { controller.hide() }

            #expect(controller.visibleWindowCount == NSScreen.screens.count)
            #expect(overlayWindows.count == NSScreen.screens.count)
            for window in overlayWindows {
                #expect(window.level == .screenSaver)
                #expect(NSScreen.screens.contains { $0.frame == window.frame })
            }
        }

        @Test func hideRemovesAllWindowsAndCanRunTwice() {
            let controller = makeController()

            controller.show(style: .dimmed, emptyTouchBar: false, unlockMethods: .holdMethods, touchIDPrompt: nil, locale: .current)
            controller.hide()
            controller.hide()

            #expect(controller.visibleWindowCount == 0)
            #expect(overlayWindows.isEmpty)
            #expect(!controller.isShowing)
        }

        @Test func overlayWindowSwallowsKeyEquivalents() throws {
            let screen = try #require(NSScreen.main)
            let window = OverlayWindow(screen: screen, rootView: EmptyView())
            let event = try #require(NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: .command, timestamp: 0,
                windowNumber: 0, context: nil, characters: "q", charactersIgnoringModifiers: "q",
                isARepeat: false, keyCode: 12
            ))

            #expect(window.performKeyEquivalent(with: event))
            #expect(window.canBecomeKey)
        }

        @Test func emptyTouchBarOnlyWhenAsked() throws {
            let screen = try #require(NSScreen.main)

            let empty = OverlayWindow(screen: screen, rootView: EmptyView(), showsEmptyTouchBar: true).makeTouchBar()
            #expect(empty?.itemIdentifiers.isEmpty == true)

            let normal = OverlayWindow(screen: screen, rootView: EmptyView(), showsEmptyTouchBar: false).makeTouchBar()
            #expect(normal == nil)
        }
    }
}
