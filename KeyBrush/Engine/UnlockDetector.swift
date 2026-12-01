import Foundation

/// Decides when the user has asked to unlock: holding a mouse/trackpad button,
/// or holding Left ⌘ and Right ⌘ together, for `holdDuration` seconds.
///
/// Pure logic with injected time (seconds on a monotonic clock), so it can run on the
/// event tap thread and be unit tested. `nonisolated` for the same reason.
nonisolated struct UnlockDetector: Sendable {
    let holdDuration: TimeInterval
    let allowsPointerHold: Bool
    let allowsCommandHold: Bool

    private var pointerHoldStart: TimeInterval?
    private var commandHoldStart: TimeInterval?
    private var pressedPointerButtons = 0

    init(holdDuration: TimeInterval = 3, allowsPointerHold: Bool = true, allowsCommandHold: Bool = true) {
        self.holdDuration = holdDuration
        self.allowsPointerHold = allowsPointerHold
        self.allowsCommandHold = allowsCommandHold
    }

    // MARK: Input

    mutating func pointerButtonDown(at time: TimeInterval) {
        guard allowsPointerHold else { return }
        pressedPointerButtons += 1
        if pointerHoldStart == nil { pointerHoldStart = time }
    }

    mutating func pointerButtonUp(at time: TimeInterval) {
        guard allowsPointerHold else { return }
        pressedPointerButtons = max(0, pressedPointerButtons - 1)
        if pressedPointerButtons == 0 { pointerHoldStart = nil }
    }

    /// Call on every modifier change with the state of both ⌘ keys.
    mutating func commandKeysChanged(left: Bool, right: Bool, at time: TimeInterval) {
        guard allowsCommandHold else { return }
        if left && right {
            if commandHoldStart == nil { commandHoldStart = time }
        } else {
            commandHoldStart = nil
        }
    }

    /// Clears any hold in progress.
    mutating func reset() {
        pointerHoldStart = nil
        commandHoldStart = nil
        pressedPointerButtons = 0
    }

    // MARK: Output

    /// Progress of the longest running hold, from 0 to 1.
    func progress(at time: TimeInterval) -> Double {
        let longest = [pointerHoldStart, commandHoldStart]
            .compactMap { $0 }
            .map { time - $0 }
            .max() ?? 0
        guard holdDuration > 0 else { return longest > 0 || isHolding ? 1 : 0 }
        return min(1, max(0, longest / holdDuration))
    }

    /// `true` once a hold has lasted `holdDuration`.
    func isUnlockRequested(at time: TimeInterval) -> Bool {
        isHolding && progress(at: time) >= 1
    }

    var isHolding: Bool {
        pointerHoldStart != nil || commandHoldStart != nil
    }
}
