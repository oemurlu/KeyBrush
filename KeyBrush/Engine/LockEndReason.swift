import Foundation

/// Why a lock ended.
enum LockEndReason: Equatable, Sendable {
    /// The user held the unlock gesture.
    case unlockedByUser
    /// The user's auto-unlock timeout ran out.
    case timedOut
    /// The hard maximum lock duration was reached (safety net).
    case safetyLimit
    /// Stopped by the app (menu, window or quit).
    case stopped
    /// The input blocker stopped on its own.
    case failed
}
