// Phase 0 feasibility spike. Throwaway code.
//
// Two ways to stop system shortcuts (⌘Tab, ⌘Space, Spotlight / Dictation /
// Mission Control keys) that an event tap may not catch on its own.

import AppKit

// Private SkyLight API, re-exported by CoreGraphics. Not allowed on the
// App Store; fine for a Developer ID build.
@_silgen_name("CGSMainConnectionID")
private func CGSMainConnectionID() -> Int32

@_silgen_name("CGSSetGlobalHotKeyOperatingMode")
private func CGSSetGlobalHotKeyOperatingMode(_ connection: Int32, _ mode: Int32) -> Int32

enum SystemShortcuts {
    private static let hotKeyEnable: Int32 = 0
    private static let hotKeyDisable: Int32 = 1

    /// Returns the CGS error code (0 = success).
    @discardableResult
    static func setHotKeysDisabled(_ disabled: Bool) -> Int32 {
        CGSSetGlobalHotKeyOperatingMode(CGSMainConnectionID(), disabled ? hotKeyDisable : hotKeyEnable)
    }

    /// Kiosk options only work while this app is active.
    static func setKioskMode(_ on: Bool) {
        if on {
            NSApp.activate()
            NSApp.presentationOptions = [
                .hideDock,
                .hideMenuBar,
                .disableProcessSwitching,
                .disableForceQuit,
                .disableSessionTermination,
                .disableHideApplication,
            ]
        } else {
            NSApp.presentationOptions = []
        }
    }
}
