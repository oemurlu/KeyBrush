import Foundation
import Sparkle

/// Sparkle's standard updater and its windows.
///
/// Reads `SUFeedURL` and `SUPublicEDKey` from Info.plist and only installs updates signed with the
/// matching EdDSA private key, which stays in the owner's keychain.
final class SparkleUpdater: UpdateChecking {
    var onCanCheckChange: ((Bool) -> Void)?

    private let gate: UpdateGate
    private let controller: SPUStandardUpdaterController
    private var canCheckObservation: NSKeyValueObservation?

    /// - Parameter mayCheck: Asked before every check. Return false while the lock is on, so no
    ///   update window steals focus from the lock screen.
    init(mayCheck: @escaping @MainActor () -> Bool) {
        gate = UpdateGate(mayCheck: mayCheck)
        controller = SPUStandardUpdaterController(
            startingUpdater: true,
            updaterDelegate: gate,
            userDriverDelegate: nil
        )
        canCheckObservation = controller.updater.observe(\.canCheckForUpdates, options: [.new]) { [weak self] updater, _ in
            MainActor.assumeIsolated {
                self?.onCanCheckChange?(updater.canCheckForUpdates)
            }
        }
    }

    var canCheckForUpdates: Bool { controller.updater.canCheckForUpdates }

    var automaticallyChecksForUpdates: Bool {
        get { controller.updater.automaticallyChecksForUpdates }
        set { controller.updater.automaticallyChecksForUpdates = newValue }
    }

    func checkForUpdates() {
        controller.checkForUpdates(nil)
    }
}

/// Sparkle's delegate: says no to update checks while `mayCheck` is false.
private final class UpdateGate: NSObject, SPUUpdaterDelegate {
    private let mayCheck: @MainActor () -> Bool

    init(mayCheck: @escaping @MainActor () -> Bool) {
        self.mayCheck = mayCheck
    }

    func updater(_ updater: SPUUpdater, mayPerform updateCheck: SPUUpdateCheck) throws {
        guard mayCheck() else {
            throw NSError(
                domain: "KeyBrush.Updates",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Update checks wait until the lock ends."]
            )
        }
    }
}
