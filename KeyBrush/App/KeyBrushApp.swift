import SwiftUI

@main
struct KeyBrushApp: App {
    // Created lazily by SwiftUI, after NSApplication exists.
    @State private var coordinator = AppCoordinator.live()

    var body: some Scene {
        Window("KeyBrush", id: MainWindow.id) {
            MainView()
                .environment(coordinator)
        }
        .windowResizability(.contentSize)

        Settings {
            SettingsView()
                .environment(coordinator)
        }

        MenuBarExtra("KeyBrush", systemImage: coordinator.appState.isLocked ? "lock.fill" : "keyboard") {
            MenuBarMenu()
                .environment(coordinator)
        }
    }
}
