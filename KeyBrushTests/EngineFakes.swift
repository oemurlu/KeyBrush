import AppKit
import Foundation
import os
@testable import KeyBrush

/// Test doubles for the lock engine's system dependencies.

nonisolated final class FakeInputBlocker: InputBlocking, @unchecked Sendable {
    private let lock = OSAllocatedUnfairLock()
    private var _status = InputBlockingStatus()
    private var _startError: InputBlockingError?
    private var _startCount = 0
    private var _stopCount = 0
    private var _lastPolicy: LockPolicy?
    private var _lastDetector: UnlockDetector?

    var startError: InputBlockingError? {
        get { lock.withLock { _startError } }
        set { lock.withLock { _startError = newValue } }
    }
    var startCount: Int { lock.withLock { _startCount } }
    var stopCount: Int { lock.withLock { _stopCount } }
    var lastPolicy: LockPolicy? { lock.withLock { _lastPolicy } }
    var lastDetector: UnlockDetector? { lock.withLock { _lastDetector } }

    func setStatus(_ update: (inout InputBlockingStatus) -> Void) {
        lock.withLockUnchecked { update(&_status) }
    }

    func start(policy: LockPolicy, detector: UnlockDetector) throws(InputBlockingError) {
        let error: InputBlockingError? = lock.withLock {
            if let error = _startError { return error }
            _startCount += 1
            _lastPolicy = policy
            _lastDetector = detector
            _status = InputBlockingStatus(isRunning: true)
            return nil
        }
        if let error { throw error }
    }

    func stop() {
        lock.withLock {
            _stopCount += 1
            _status.isRunning = false
        }
    }

    func status() -> InputBlockingStatus {
        lock.withLock { _status }
    }
}

nonisolated final class FakeHotKeys: SystemHotKeysControlling, @unchecked Sendable {
    private let lock = OSAllocatedUnfairLock(initialState: [Bool]())

    /// Every value passed to `setHotKeysDisabled`, in order.
    var calls: [Bool] { lock.withLock { $0 } }
    var isDisabled: Bool { calls.last ?? false }

    func setHotKeysDisabled(_ disabled: Bool) -> Bool {
        lock.withLock { $0.append(disabled) }
        return true
    }
}

final class FakePresentation: PresentationControlling {
    private(set) var enterCount = 0
    private(set) var exitCount = 0
    var isKiosk: Bool { enterCount > exitCount }

    func enterKioskMode() { enterCount += 1 }
    func exitKioskMode() { exitCount += 1 }
}

nonisolated final class FakeSafetyTimer: SafetyTimer, @unchecked Sendable {
    nonisolated final class Handle: SafetyTimerHandle, @unchecked Sendable {
        private let lock = OSAllocatedUnfairLock(initialState: false)
        var isCancelled: Bool { lock.withLock { $0 } }
        func cancel() { lock.withLock { $0 = true } }
    }

    private let lock = OSAllocatedUnfairLock()
    private var scheduled: [(delay: TimeInterval, action: @Sendable () -> Void, handle: Handle)] = []

    var lastDelay: TimeInterval? { lock.withLock { scheduled.last?.delay } }
    var lastHandle: Handle? { lock.withLock { scheduled.last?.handle } }

    func schedule(after delay: TimeInterval, action: @escaping @Sendable () -> Void) -> any SafetyTimerHandle {
        let handle = Handle()
        lock.withLock { scheduled.append((delay, action, handle)) }
        return handle
    }

    /// Fires the last scheduled timer, like the real one would after its delay.
    func fire() {
        let entry = lock.withLock { scheduled.last }
        guard let entry, !entry.handle.isCancelled else { return }
        entry.action()
    }
}

/// A clock the test moves by hand.
final class TestClock {
    var time: TimeInterval = 1_000
}

struct NoActivation: ActivationControlling {
    func setShowsInDock(_ showsInDock: Bool) {}
    func activate() {}
    func terminate() {}
    func relaunch() {}
    func setAppearance(_ mode: AppearanceMode) {}
}

final class FakePermission: PermissionChecking {
    var isGranted = true
    var isLimited = false
    private(set) var openCount = 0

    func openSystemSettings() { openCount += 1 }
}

final class FakeOverlay: OverlayPresenting {
    private(set) var shownStyles: [ScreenStyle] = []
    private(set) var emptyTouchBarValues: [Bool] = []
    private(set) var unlockMethodValues: [UnlockMethods] = []
    private(set) var touchIDPrompts: [NSView?] = []
    private(set) var hideCount = 0

    func show(style: ScreenStyle, emptyTouchBar: Bool, unlockMethods: UnlockMethods, touchIDPrompt: NSView?, locale: Locale) {
        touchIDPrompts.append(touchIDPrompt)
        shownStyles.append(style)
        emptyTouchBarValues.append(emptyTouchBar)
        unlockMethodValues.append(unlockMethods)
    }
    func hide() { hideCount += 1 }
}

final class FakeSounds: SoundPlaying {
    private(set) var played: [SoundCue] = []

    func play(_ cue: SoundCue) {
        played.append(cue)
    }
}

final class FakeTouchID: BiometricUnlocking {
    var isAvailable = false
    private(set) var beginCount = 0
    private(set) var cancelCount = 0
    private var onSuccess: (@MainActor () -> Void)?
    /// What `begin` hands back as the inline prompt.
    let promptView = NSView()

    func begin(onSuccess: @escaping @MainActor () -> Void) -> NSView? {
        beginCount += 1
        self.onSuccess = onSuccess
        return promptView
    }

    func cancel() {
        cancelCount += 1
        onSuccess = nil
    }

    func succeed() {
        onSuccess?()
    }
}

final class FakeTouchBar: TouchBarLocking {
    var isAvailable = true
    private(set) var lockCount = 0
    private(set) var unlockCount = 0
    private(set) var isLocked = false

    func lock() {
        lockCount += 1
        isLocked = true
    }

    func unlock() {
        unlockCount += 1
        isLocked = false
    }
}
