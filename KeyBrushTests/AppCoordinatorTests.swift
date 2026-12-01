import Foundation
import Testing
@testable import KeyBrush

@MainActor
struct AppCoordinatorTests {
    private final class FakeActivation: ActivationControlling {
        var showsInDock: [Bool] = []
        var activateCount = 0
        var terminateCount = 0

        func setShowsInDock(_ showsInDock: Bool) { self.showsInDock.append(showsInDock) }
        func activate() { activateCount += 1 }
        func terminate() { terminateCount += 1 }
    }

    private let activation = FakeActivation()

    private func makeCoordinator() -> AppCoordinator {
        let defaults = UserDefaults(suiteName: "AppCoordinatorTests-\(UUID().uuidString)")!
        return AppCoordinator(appState: AppState(), settings: AppSettings(defaults: defaults), activation: activation)
    }

    @Test func openingTheWindowShowsTheDockIconAndActivates() {
        let coordinator = makeCoordinator()

        coordinator.mainWindowDidOpen()

        #expect(activation.showsInDock == [true])
        #expect(activation.activateCount == 1)
    }

    @Test func closingTheWindowHidesTheDockIcon() {
        let coordinator = makeCoordinator()

        coordinator.mainWindowDidOpen()
        coordinator.mainWindowDidClose()

        #expect(activation.showsInDock == [true, false])
    }

    @Test func startAndStopCleaningChangeTheLockState() {
        let coordinator = makeCoordinator()

        coordinator.startCleaning()
        #expect(coordinator.appState.lockState == .locked)

        coordinator.stopCleaning()
        #expect(coordinator.appState.lockState == .idle)
    }

    @Test func startCleaningIsIgnoredWhileNotIdle() {
        let coordinator = makeCoordinator()
        coordinator.appState.lockState = .locking

        coordinator.startCleaning()

        #expect(coordinator.appState.lockState == .locking)
    }

    @Test func quitTerminatesTheApp() {
        let coordinator = makeCoordinator()

        coordinator.quit()

        #expect(activation.terminateCount == 1)
    }
}
