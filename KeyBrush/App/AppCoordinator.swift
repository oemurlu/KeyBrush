import Observation

/// Owns app flow: the main window's Dock presence, starting and stopping a lock, quitting.
///
/// Views call into the coordinator instead of talking to AppKit or the engine directly.
@Observable
final class AppCoordinator {
    let appState: AppState
    let settings: AppSettings

    @ObservationIgnored private let activation: ActivationControlling

    init(appState: AppState, settings: AppSettings, activation: ActivationControlling) {
        self.appState = appState
        self.settings = settings
        self.activation = activation
    }

    // MARK: Main window

    /// The main window became visible: show the Dock icon and bring the app forward.
    func mainWindowDidOpen() {
        activation.setShowsInDock(true)
        activation.activate()
    }

    /// The main window closed: keep running from the menu bar only.
    func mainWindowDidClose() {
        activation.setShowsInDock(false)
    }

    // MARK: Lock

    /// Placeholder until the lock engine exists (Phase 2): only changes state.
    func startCleaning() {
        guard appState.lockState == .idle else { return }
        appState.lockState = .locked
    }

    /// Placeholder until the lock engine exists (Phase 2): only changes state.
    func stopCleaning() {
        appState.lockState = .idle
    }

    // MARK: App

    func quit() {
        activation.terminate()
    }
}
