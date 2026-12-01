import Foundation

/// Snapshot of an `InputBlocking` at one moment.
nonisolated struct InputBlockingStatus: Equatable, Sendable {
    var isRunning = false
    /// Progress of the unlock hold, 0…1.
    var unlockProgress: Double = 0
    var isUnlockRequested = false
    var seenEvents = 0
    var blockedEvents = 0
    /// How often the system disabled the tap and it was turned back on.
    var reenableCount = 0
}
