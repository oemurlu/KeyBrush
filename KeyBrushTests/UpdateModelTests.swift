import Testing
@testable import KeyBrush

@MainActor
struct UpdateModelTests {
    private let updater = FakeUpdater()

    @Test func readsTheUpdaterStateAtStart() {
        updater.automaticallyChecksForUpdates = false
        updater.canCheckForUpdates = false

        let model = UpdateModel(updater: updater)

        #expect(!model.automaticallyChecks)
        #expect(!model.canCheckForUpdates)
    }

    @Test func followsTheUpdaterWhenACheckStartsAndEnds() {
        let model = UpdateModel(updater: updater)

        updater.canCheckForUpdates = false
        #expect(!model.canCheckForUpdates)

        updater.canCheckForUpdates = true
        #expect(model.canCheckForUpdates)
    }

    @Test func togglingAutomaticChecksWritesThrough() {
        let model = UpdateModel(updater: updater)

        model.automaticallyChecks = false

        #expect(!updater.automaticallyChecksForUpdates)
    }

    @Test func checksOnlyWhenTheUpdaterIsReady() {
        let model = UpdateModel(updater: updater)
        updater.canCheckForUpdates = false

        model.checkForUpdates()
        #expect(updater.checkCount == 0)

        updater.canCheckForUpdates = true
        model.checkForUpdates()
        #expect(updater.checkCount == 1)
    }

    @Test(arguments: [(LockState.idle, true), (.locking, false), (.locked, false)])
    func updateChecksWaitForTheLockToEnd(state: LockState, allowed: Bool) {
        #expect(state.allowsUpdateChecks == allowed)
    }
}
