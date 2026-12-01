import Foundation
import os

// Private SkyLight API, re-exported by CoreGraphics. Not allowed on the App Store;
// KeyBrush is distributed with Developer ID. Confirmed working on macOS 27 in the Phase 0 spike.
@_silgen_name("CGSMainConnectionID")
nonisolated private func CGSMainConnectionID() -> Int32

@_silgen_name("CGSSetGlobalHotKeyOperatingMode")
nonisolated private func CGSSetGlobalHotKeyOperatingMode(_ connection: Int32, _ mode: Int32) -> Int32

@_silgen_name("CGSGetGlobalHotKeyOperatingMode")
nonisolated private func CGSGetGlobalHotKeyOperatingMode(_ connection: Int32, _ mode: UnsafeMutablePointer<Int32>) -> Int32

/// `SystemHotKeysControlling` backed by `CGSSetGlobalHotKeyOperatingMode`.
///
/// The mode belongs to this process's WindowServer connection, so the system also
/// restores hotkeys if the app crashes or is killed.
nonisolated struct CGSSystemHotKeys: SystemHotKeysControlling {
    private enum Mode: Int32 {
        case enabled = 0
        case disabled = 1
    }

    private static let logger = Logger(subsystem: "KeyBrush", category: "SystemHotKeys")

    @discardableResult
    func setHotKeysDisabled(_ disabled: Bool) -> Bool {
        let mode: Mode = disabled ? .disabled : .enabled
        let error = CGSSetGlobalHotKeyOperatingMode(CGSMainConnectionID(), mode.rawValue)
        if error != 0 {
            Self.logger.error("CGSSetGlobalHotKeyOperatingMode failed: \(error)")
        }
        return error == 0
    }

    /// Whether hotkeys are off right now, or `nil` if the system does not answer.
    func areHotKeysDisabled() -> Bool? {
        var mode: Int32 = -1
        guard CGSGetGlobalHotKeyOperatingMode(CGSMainConnectionID(), &mode) == 0 else { return nil }
        return mode == Mode.disabled.rawValue
    }
}
