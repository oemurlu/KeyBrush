import Foundation

/// Human-readable auto-unlock durations, e.g. "30 seconds" or "2 minutes".
nonisolated enum AutoUnlockText {
    static func duration(seconds: Int) -> String {
        Duration.seconds(seconds).formatted(.units(allowed: [.minutes, .seconds], width: .wide))
    }
}
