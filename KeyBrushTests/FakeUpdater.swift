@testable import KeyBrush

/// Stands in for Sparkle.
final class FakeUpdater: UpdateChecking {
    var canCheckForUpdates = true {
        didSet { onCanCheckChange?(canCheckForUpdates) }
    }
    var onCanCheckChange: ((Bool) -> Void)?
    var automaticallyChecksForUpdates = true
    var checkCount = 0

    func checkForUpdates() { checkCount += 1 }
}
