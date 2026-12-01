import Foundation

/// Formats the time left until auto-unlock, e.g. "4:05" or "0:09".
nonisolated enum CountdownText {
    static func string(for seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded(.up)))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
