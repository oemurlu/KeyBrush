import Foundation

/// The short, friendly line shown after a clean. Rotates so it doesn't feel canned.
nonisolated enum CleanMessage {
    static func headline(forClean number: Int, locale: Locale = .current) -> String {
        let messages: [LocalizedStringResource] = [
            "Sparkling. Nice work!",
            "Crumbs gone. Keys happy.",
            "Fresh as new.",
        ]
        return LocalizedText.string(messages[max(0, number) % messages.count], locale: locale)
    }

    static func detail(forClean number: Int, locale: Locale = .current) -> String {
        LocalizedText.string("That was clean #\(number).", locale: locale)
    }
}
