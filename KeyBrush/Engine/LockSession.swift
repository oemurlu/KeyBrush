import Foundation
import Observation
import os

/// One lock from start to end. Puts the three layers together:
/// input blocking (event tap), system hotkeys off, and kiosk presentation.
///
/// Every exit path — unlock, timeout, safety limit, manual stop, failure — goes through `stop(_:)`,
/// which restores everything. The safety limit runs off the main thread and undoes the
/// input blocking and hotkeys by itself, so it works even if the main thread is stuck.
@Observable
final class LockSession {
    /// Hard limit for any lock, whatever the caller asks for.
    static let maximumDuration: TimeInterval = 10 * 60
    /// The safety limit fires this long after the auto-unlock time, in case the normal path fails.
    static let safetyMargin: TimeInterval = 15
    /// After Touch ID matches, the ring fills for this long before the lock ends, like the 3 s hold.
    static let timedUnlockDuration: TimeInterval = 3

    private(set) var isActive = false
    /// Progress of the unlock hold, 0…1.
    private(set) var unlockProgress: Double = 0
    /// When the auto-unlock timeout ends, on the session's clock. `nil` without a timeout.
    private(set) var autoUnlockDeadline: TimeInterval?
    /// Full length of the auto-unlock timeout. `nil` without a timeout.
    private(set) var autoUnlockDuration: TimeInterval?

    /// Called on the main actor after every lock ends, with the reason.
    @ObservationIgnored var onEnd: ((LockEndReason) -> Void)?

    @ObservationIgnored private let inputBlocker: any InputBlocking
    @ObservationIgnored private let hotKeys: any SystemHotKeysControlling
    @ObservationIgnored private let presentation: any PresentationControlling
    @ObservationIgnored private let safetyTimer: any SafetyTimer
    @ObservationIgnored private let now: () -> TimeInterval
    @ObservationIgnored private let pollInterval: Duration

    @ObservationIgnored private var pollTask: Task<Void, Never>?
    @ObservationIgnored private var safetyHandle: (any SafetyTimerHandle)?
    @ObservationIgnored private var safetyLimitReached: OSAllocatedUnfairLock<Bool>?
    @ObservationIgnored private var hotKeysAreOff = false
    /// When a timed unlock (after Touch ID) started, on the session's clock.
    @ObservationIgnored private var timedUnlockStart: TimeInterval?

    init(
        inputBlocker: any InputBlocking,
        hotKeys: any SystemHotKeysControlling,
        presentation: any PresentationControlling,
        safetyTimer: any SafetyTimer = DispatchSafetyTimer(),
        pollInterval: Duration = .milliseconds(33),
        now: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }
    ) {
        self.inputBlocker = inputBlocker
        self.hotKeys = hotKeys
        self.presentation = presentation
        self.safetyTimer = safetyTimer
        self.pollInterval = pollInterval
        self.now = now
    }

    /// Seconds left until the auto-unlock timeout, or `nil` without a timeout.
    func remainingTime() -> TimeInterval? {
        autoUnlockDeadline.map { max(0, $0 - now()) }
    }

    /// Share of the auto-unlock time still left, from 1 (just locked) down to 0. `nil` without a timeout.
    func remainingFraction() -> Double? {
        guard let remaining = remainingTime(), let autoUnlockDuration, autoUnlockDuration > 0 else { return nil }
        return min(1, remaining / autoUnlockDuration)
    }

    // MARK: Start / stop

    func start(
        policy: LockPolicy,
        autoUnlockAfter timeout: TimeInterval? = nil,
        maximumDuration: TimeInterval = LockSession.maximumDuration,
        detector: UnlockDetector = UnlockDetector()
    ) throws(LockSessionError) {
        guard !isActive else { throw .alreadyActive }
        guard policy.isLockingAnything else { throw .nothingToLock }

        do {
            try inputBlocker.start(policy: policy, detector: detector)
        } catch {
            throw .inputBlockingFailed(error)
        }
        if policy.needsSystemHotKeysOff {
            hotKeysAreOff = hotKeys.setHotKeysDisabled(true)
        }
        presentation.enterKioskMode()

        isActive = true
        unlockProgress = 0
        timedUnlockStart = nil
        autoUnlockDuration = timeout.map { min($0, maximumDuration) }
        autoUnlockDeadline = autoUnlockDuration.map { now() + $0 }
        startSafetyTimer(after: maximumDuration)
        startPolling()
    }

    /// Ends the lock and restores everything. Does nothing when no lock is active.
    func stop(_ reason: LockEndReason = .stopped) {
        guard isActive else { return }

        pollTask?.cancel()
        pollTask = nil
        safetyHandle?.cancel()
        safetyHandle = nil
        safetyLimitReached = nil

        inputBlocker.stop()
        if hotKeysAreOff {
            hotKeys.setHotKeysDisabled(false)
            hotKeysAreOff = false
        }
        presentation.exitKioskMode()

        isActive = false
        unlockProgress = 0
        timedUnlockStart = nil
        autoUnlockDeadline = nil
        autoUnlockDuration = nil
        onEnd?(reason)
    }

    /// Fills the unlock ring over `timedUnlockDuration`, then ends the lock as unlocked by the user.
    /// Used after Touch ID matches. Calling it again while it runs changes nothing.
    func startTimedUnlock() {
        guard isActive, timedUnlockStart == nil else { return }
        timedUnlockStart = now()
    }

    /// Reads the blocker's status and ends the lock when needed. Called by the poll loop; public for tests.
    func tick() {
        guard isActive else { return }
        let status = inputBlocker.status()
        let timedProgress = timedUnlockStart.map { min(1, (now() - $0) / Self.timedUnlockDuration) } ?? 0
        unlockProgress = max(status.unlockProgress, timedProgress)

        if status.isUnlockRequested || timedProgress >= 1 {
            stop(.unlockedByUser)
        } else if !status.isRunning {
            stop(safetyLimitReached?.withLock({ $0 }) == true ? .safetyLimit : .failed)
        } else if let autoUnlockDeadline, now() >= autoUnlockDeadline {
            stop(.timedOut)
        }
    }

    // MARK: Private

    private func startPolling() {
        pollTask = Task { [weak self, pollInterval] in
            while !Task.isCancelled {
                guard let self else { return }
                self.tick()
                try? await Task.sleep(for: pollInterval)
            }
        }
    }

    private func startSafetyTimer(after delay: TimeInterval) {
        let flag = OSAllocatedUnfairLock(initialState: false)
        safetyLimitReached = flag
        let blocker = inputBlocker
        let hotKeys = hotKeys
        let restoreHotKeys = hotKeysAreOff

        safetyHandle = safetyTimer.schedule(after: delay) { [weak self] in
            // Runs off the main thread on purpose: input comes back even if the main thread is stuck.
            flag.withLock { $0 = true }
            blocker.stop()
            if restoreHotKeys { hotKeys.setHotKeysDisabled(false) }
            Task { @MainActor in
                self?.stop(.safetyLimit)
            }
        }
    }
}
