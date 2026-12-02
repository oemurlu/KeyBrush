import Foundation

/// Looks up text in a given language instead of the language the app launched with,
/// so a language change in Settings shows at once.
nonisolated enum LocalizedText {
    static func string(_ resource: LocalizedStringResource, locale: Locale) -> String {
        var resource = resource
        resource.locale = locale
        return String(localized: resource)
    }
}
