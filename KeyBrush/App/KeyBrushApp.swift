import SwiftUI

@main
struct KeyBrushApp: App {
    // Created lazily by SwiftUI, after NSApplication exists.
    @State private var coordinator = AppCoordinator.live()
    @State private var loginItem = LoginItemModel(service: MainAppLoginItem())

    var body: some Scene {
        Window("KeyBrush", id: MainWindow.id) {
            MainView()
                .environment(coordinator)
        }
        .windowResizability(.contentSize)

        Settings {
            SettingsView()
                .environment(coordinator)
                .environment(loginItem)
        }

        MenuBarExtra {
            MenuBarMenu()
                .environment(coordinator)
        } label: {
            Group {
                if coordinator.appState.isLocked {
                    Image(systemName: "lock.fill")
                } else {
                    Image(.menuBarIcon)
                }
            }
            .accessibilityLabel("KeyBrush")
        }
    }
}
