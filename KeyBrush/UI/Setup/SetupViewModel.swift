import Foundation
import Observation

/// Drives the setup flow: which step is shown, whether Continue is allowed,
/// and the unlock practice (using the same `UnlockDetector` as a real lock).
@Observable
final class SetupViewModel {
    private(set) var step: SetupStep
    /// The practice hold reached 100% at least once.
    private(set) var practiceCompleted = false
    /// A practice hold is in progress (mouse or ⌘ + ⌘). Observed, so the ring animates.
    private(set) var isPracticeHolding = false

    @ObservationIgnored let permission: PermissionMonitor
    /// Where macOS lists the permission on this Mac; the setup text follows it.
    @ObservationIgnored let permissionPage: PermissionPage
    @ObservationIgnored private let steps: [SetupStep]
    @ObservationIgnored private let onFinish: () -> Void
    @ObservationIgnored private let onRelaunch: () -> Void
    @ObservationIgnored private let now: () -> TimeInterval
    @ObservationIgnored private var detector = UnlockDetector()

    /// - Parameter onlyPermission: show only the permission step (permission was revoked after setup).
    init(
        permission: PermissionMonitor,
        onlyPermission: Bool = false,
        permissionPage: PermissionPage = .current,
        now: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime },
        onRelaunch: @escaping () -> Void = {},
        onFinish: @escaping () -> Void
    ) {
        self.permission = permission
        self.permissionPage = permissionPage
        self.onRelaunch = onRelaunch
        self.steps = onlyPermission ? [.permission] : SetupStep.allCases
        self.step = steps[0]
        self.now = now
        self.onFinish = onFinish
    }

    // MARK: Navigation

    var stepNumber: Int { (steps.firstIndex(of: step) ?? 0) + 1 }
    var stepCount: Int { steps.count }
    var canGoBack: Bool { step != steps.first && step != .done }
    var isLastStep: Bool { step == steps.last }

    /// Continue is blocked on the permission step until the permission is on.
    var canContinue: Bool {
        step != .permission || permission.isGranted
    }

    func next() {
        guard canContinue else { return }
        guard let index = steps.firstIndex(of: step), index + 1 < steps.count else {
            onFinish()
            return
        }
        step = steps[index + 1]
    }

    func back() {
        guard canGoBack, let index = steps.firstIndex(of: step), index > 0 else { return }
        step = steps[index - 1]
    }

    func openSystemSettings() {
        permission.openSystemSettings()
        permission.start()
    }

    /// Starts KeyBrush again so a grant made while it runs is picked up (macOS 27.3).
    func relaunch() {
        onRelaunch()
    }

    // MARK: Practice

    func practicePointerDown() {
        detector.pointerButtonDown(at: now())
        isPracticeHolding = detector.isHolding
    }

    func practicePointerUp() {
        detector.pointerButtonUp(at: now())
        isPracticeHolding = detector.isHolding
    }

    func practiceCommandKeys(left: Bool, right: Bool) {
        detector.commandKeysChanged(left: left, right: right, at: now())
        isPracticeHolding = detector.isHolding
    }

    /// Progress of the practice hold, 0…1. Read-only, so views can call it while drawing.
    func practiceProgress() -> Double {
        practiceCompleted ? 1 : detector.progress(at: now())
    }

    /// Call when `practiceProgress()` reaches 1.
    func completePracticeIfHeldLongEnough() {
        guard !practiceCompleted, detector.isUnlockRequested(at: now()) else { return }
        practiceCompleted = true
        detector.reset()
        isPracticeHolding = false
    }
}
