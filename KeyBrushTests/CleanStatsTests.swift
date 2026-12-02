import Foundation
import Testing
@testable import KeyBrush

@MainActor
struct CleanStatsTests {
    private let defaults = UserDefaults(suiteName: "CleanStatsTests-\(UUID().uuidString)")!

    @Test func startsAtZero() {
        #expect(CleanStats(defaults: defaults).count == 0)
    }

    @Test func recordingCountsUpAndIsKept() {
        let stats = CleanStats(defaults: defaults)

        #expect(stats.recordClean() == 1)
        #expect(stats.recordClean() == 2)
        #expect(CleanStats(defaults: defaults).count == 2)
    }

    @Test func messageNamesTheCleanNumber() {
        #expect(CleanMessage.detail(forClean: 12) == "That was clean #12.")
    }

    @Test func headlineRotates() {
        #expect(CleanMessage.headline(forClean: 1) != CleanMessage.headline(forClean: 2))
        #expect(CleanMessage.headline(forClean: 1) == CleanMessage.headline(forClean: 4))
    }
}
