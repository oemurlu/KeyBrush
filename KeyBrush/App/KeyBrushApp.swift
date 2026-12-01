import SwiftUI

@main
struct KeyBrushApp: App {
    @State private var coordinator = AppCoordinator(
        appState: AppState(),
        settings: AppSettings(),
        activation: AppKitActivation()
    )

    var body: some Scene {
        Window("KeyBrush", id: MainWindow.id) {
            MainView()
                .environment(coordinator)
        }
        .windowResizability(.contentSize)

        MenuBarExtra("KeyBrush", systemImage: coordinator.appState.isLocked ? "lock.fill" : "keyboard") {
            MenuBarMenu()
                .environment(coordinator)
        }
    }
}
