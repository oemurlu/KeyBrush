import Foundation

/// The language KeyBrush shows. `.system` follows the Mac's language list.
nonisolated enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case system = ""
    case english = "en"
    case turkish = "tr"
    case german = "de"
    case spanish = "es"
    case french = "fr"
    case portugueseBrazil = "pt-BR"

    var id: String { rawValue }

    /// Every real language, without `.system`.
    static let supported = allCases.filter { $0 != .system }

    /// The language's name in that language, as language pickers usually show it.
    var nativeName: String {
        switch self {
        case .system: ""
        case .english: "English"
        case .turkish: "Türkçe"
        case .german: "Deutsch"
        case .spanish: "Español"
        case .french: "Français"
        case .portugueseBrazil: "Português (Brasil)"
        }
    }

    /// The supported language that best matches a list of preferred languages (most wanted first),
    /// using the same rules macOS uses to pick an app's language. English if nothing matches.
    static func bestMatch(for preferred: [String]) -> AppLanguage {
        let codes = supported.map(\.rawValue)
        let match = Bundle.preferredLocalizations(from: codes, forPreferences: preferred).first
        return match.flatMap(AppLanguage.init(rawValue:)) ?? .english
    }
}
