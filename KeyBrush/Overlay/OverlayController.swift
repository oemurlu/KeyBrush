import AppKit
import SwiftUI

/// `OverlayPresenting` with one `OverlayWindow` per display. Rebuilds the windows when displays change.
final class OverlayController: OverlayPresenting {
    private let session: LockSession
    private let cursor = CursorControl()
    private let touchBar: any TouchBarLocking
    private var windows: [OverlayWindow] = []
    private var style: ScreenStyle = .dimmed
    private var emptyTouchBar = true
    private var unlockMethods = UnlockMethods.holdMethods
    private var touchIDPrompt: NSView?
    private var locale = Locale.current
    private var screenObserver: (any NSObjectProtocol)?

    init(session: LockSession, touchBar: any TouchBarLocking = SystemModalTouchBar()) {
        self.session = session
        self.touchBar = touchBar
    }

    /// Number of lock screen windows on screen right now.
    var visibleWindowCount: Int {
        windows.filter(\.isVisible).count
    }

    var isShowing: Bool {
        !windows.isEmpty
    }

    func show(style: ScreenStyle, emptyTouchBar: Bool, unlockMethods: UnlockMethods, touchIDPrompt: NSView?, locale: Locale) {
        self.style = style
        self.emptyTouchBar = emptyTouchBar
        self.unlockMethods = unlockMethods
        self.touchIDPrompt = touchIDPrompt
        self.locale = locale
        buildWindows()
        cursor.hide()
        // The windows' empty NSTouchBar only clears the app area; this also covers the Control Strip.
        if emptyTouchBar { touchBar.lock() }

        if screenObserver == nil {
            screenObserver = NotificationCenter.default.addObserver(
                forName: NSApplication.didChangeScreenParametersNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, self.isShowing else { return }
                    self.buildWindows()
                }
            }
        }
    }

    func hide() {
        if let screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
            self.screenObserver = nil
        }
        removeWindows()
        touchIDPrompt = nil
        cursor.show()
        touchBar.unlock()
    }

    private func buildWindows() {
        removeWindows()
        // The inline Touch ID prompt is one view, so only the main display's lock screen gets it.
        let promptScreen = NSScreen.main ?? NSScreen.screens.first
        windows = NSScreen.screens.map { screen in
            OverlayWindow(
                screen: screen,
                rootView: LockScreenView(
                    session: session,
                    style: style,
                    unlockMethods: unlockMethods,
                    touchIDPrompt: screen == promptScreen ? touchIDPrompt : nil
                )
                .environment(\.locale, locale),
                showsEmptyTouchBar: emptyTouchBar
            )
        }
        windows.forEach { $0.orderFrontRegardless() }

        // The window on the main display takes keyboard focus, so stray key presses end up here.
        NSApp.activate()
        let keyWindow = windows.first { $0.screen == NSScreen.main } ?? windows.first
        keyWindow?.makeKeyAndOrderFront(nil)
    }

    private func removeWindows() {
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()
    }
}
