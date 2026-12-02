import Foundation

/// The short, friendly line shown after a clean. Rotates so it doesn't feel canned.
nonisolated enum CleanMessage {
    static func headline(forClean number: Int) -> String {
        let messages = [
            String(localized: "Sparkling. Nice work!"),
            String(localized: "Crumbs gone. Keys happy."),
            String(localized: "Fresh as new."),
        ]
        return messages[max(0, number) % messages.count]
    }

    static func detail(forClean number: Int) -> String {
        String(localized: "That was clean #\(number).")
    }
}
