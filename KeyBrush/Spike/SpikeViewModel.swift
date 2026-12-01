// Phase 0 feasibility spike. Throwaway code.

import AppKit
import Carbon
import Observation

struct PermissionStatus {
    var accessibility: Bool
    var listenEvents: Bool   // Input Monitoring
    var postEvents: Bool
    var secureInput: Bool

    static func current() -> PermissionStatus {
        PermissionStatus(
            accessibility: AXIsProcessTrusted(),
            listenEvents: CGPreflightListenEventAccess(),
            postEvents: CGPreflightPostEventAccess(),
            secureInput: IsSecureEventInputEnabled()
        )
    }
}

@Observable
final class SpikeViewModel {
    enum Phase: Equatable {
        case idle
        case arming
        case running(since: Date, until: Date)
    }

    var mode: TapMode = .activeFilter
    var location: TapLocation = .hid
    var blockKeyboard = true
    var blockPointer = true
    var duration: Double = 10
    var kioskMode = false
    var disableHotKeys = false
    var seizeKeyboard = false
    var seizePointer = false

    private(set) var phase: Phase = .idle
    private(set) var snapshot = SpikeSnapshot()
    private(set) var lastError: String?
    private(set) var seizeResults: [SeizeResult] = []
    private(set) var permissions = PermissionStatus.current()

    private let spike = EventTapSpike()
    private let seizer = HIDSeizer()

    func refreshPermissions() {
        permissions = PermissionStatus.current()
    }

    func requestAccessibility() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
        refreshPermissions()
    }

    func requestInputMonitoring() {
        _ = CGRequestListenEventAccess()
        refreshPermissions()
    }

    func openSettings(_ anchor: String) {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)") {
            NSWorkspace.shared.open(url)
        }
    }

    func startTest() {
        guard phase == .idle else { return }
        lastError = nil
        let config = SpikeConfig(mode: mode, location: location,
                                 blockKeyboard: blockKeyboard, blockPointer: blockPointer,
                                 duration: duration)
        Task {
            // Give the click's mouseUp time to pass before the tap starts.
            phase = .arming
            try? await Task.sleep(for: .seconds(1))

            let kiosk = kioskMode, hotKeysOff = disableHotKeys
            if kiosk { SystemShortcuts.setKioskMode(true) }
            if hotKeysOff {
                let result = SystemShortcuts.setHotKeysDisabled(true)
                if result != 0 { lastError = "CGS hotkey disable failed: \(result)" }
            }
            if seizeKeyboard || seizePointer {
                seizeResults = seizer.seize(keyboard: seizeKeyboard, pointer: seizePointer)
            }
            defer {
                seizer.release()
                if kiosk { SystemShortcuts.setKioskMode(false) }
                if hotKeysOff { SystemShortcuts.setHotKeysDisabled(false) }
            }

            if let error = spike.start(config) {
                lastError = error
                phase = .idle
                refreshPermissions()
                return
            }
            let now = Date()
            phase = .running(since: now, until: now.addingTimeInterval(config.duration))
            repeat {
                snapshot = spike.snapshot()
                try? await Task.sleep(for: .milliseconds(200))
            } while spike.snapshot().isRunning
            snapshot = spike.snapshot()
            phase = .idle
            refreshPermissions()
        }
    }
}
