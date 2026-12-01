import Foundation

/// Runs an action once after a delay, **off the main thread**, so it fires even if the UI is stuck.
nonisolated protocol SafetyTimer: Sendable {
    func schedule(after delay: TimeInterval, action: @escaping @Sendable () -> Void) -> any SafetyTimerHandle
}

nonisolated protocol SafetyTimerHandle: Sendable {
    func cancel()
}
