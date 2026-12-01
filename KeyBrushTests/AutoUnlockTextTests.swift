import Testing
@testable import KeyBrush

@MainActor
struct AutoUnlockTextTests {
    @Test func everyChoiceHasALabel() {
        let labels = AppSettings.autoUnlockChoices.map { AutoUnlockText.duration(seconds: $0) }

        #expect(labels.allSatisfy { !$0.isEmpty })
        #expect(Set(labels).count == labels.count)

        let short = AppSettings.autoUnlockChoices.map { AutoUnlockText.shortDuration(seconds: $0) }
        #expect(Set(short).count == short.count)
    }
}
