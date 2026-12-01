import Foundation

/// `SafetyTimer` on a global dispatch queue — independent of the main thread and the UI.
nonisolated struct DispatchSafetyTimer: SafetyTimer {
    func schedule(after delay: TimeInterval, action: @escaping @Sendable () -> Void) -> any SafetyTimerHandle {
        let timer = DispatchSource.makeTimerSource(queue: .global(qos: .userInitiated))
        timer.schedule(deadline: .now() + delay)
        timer.setEventHandler(handler: action)
        timer.resume()
        return DispatchSafetyTimerHandle(timer: timer)
    }
}

/// `@unchecked Sendable`: dispatch sources are thread-safe; `cancel()` may be called from any thread.
nonisolated final class DispatchSafetyTimerHandle: SafetyTimerHandle, @unchecked Sendable {
    private let timer: any DispatchSourceTimer

    init(timer: any DispatchSourceTimer) {
        self.timer = timer
    }

    func cancel() {
        timer.cancel()
    }
}
