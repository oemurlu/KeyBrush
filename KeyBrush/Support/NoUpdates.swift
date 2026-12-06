/// An updater that never finds anything. For previews and tests.
final class NoUpdates: UpdateChecking {
    var canCheckForUpdates: Bool { false }
    var onCanCheckChange: ((Bool) -> Void)?
    var automaticallyChecksForUpdates = true
    func checkForUpdates() {}
}
