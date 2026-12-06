import Observation

/// Backs "Check for Updates…" and the "Automatically check for updates" toggle.
@Observable
final class UpdateModel {
    private(set) var canCheckForUpdates: Bool
    /// What the toggle shows. Written through to the updater, which stores it.
    var automaticallyChecks: Bool {
        didSet { updater.automaticallyChecksForUpdates = automaticallyChecks }
    }

    @ObservationIgnored private let updater: any UpdateChecking

    init(updater: any UpdateChecking) {
        self.updater = updater
        canCheckForUpdates = updater.canCheckForUpdates
        automaticallyChecks = updater.automaticallyChecksForUpdates
        updater.onCanCheckChange = { [weak self] canCheck in
            self?.canCheckForUpdates = canCheck
        }
    }

    func checkForUpdates() {
        guard canCheckForUpdates else { return }
        updater.checkForUpdates()
    }
}
