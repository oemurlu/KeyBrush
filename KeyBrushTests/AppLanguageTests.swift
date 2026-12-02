import Testing
@testable import KeyBrush

struct AppLanguageTests {
    @Test func picksTheFirstSupportedPreferredLanguage() {
        #expect(AppLanguage.bestMatch(for: ["ja", "de-DE", "en"]) == .german)
        #expect(AppLanguage.bestMatch(for: ["tr-TR"]) == .turkish)
        #expect(AppLanguage.bestMatch(for: ["pt-BR"]) == .portugueseBrazil)
    }

    @Test func fallsBackToEnglish() {
        #expect(AppLanguage.bestMatch(for: ["ja"]) == .english)
        #expect(AppLanguage.bestMatch(for: []) == .english)
    }

    @Test func everyLanguageHasANativeName() {
        #expect(AppLanguage.supported.allSatisfy { !$0.nativeName.isEmpty })
        #expect(!AppLanguage.supported.contains(.system))
    }
}
