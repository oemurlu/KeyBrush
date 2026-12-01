import SwiftUI

/// Content of the menu bar item.
struct MenuBarMenu: View {
    @Environment(AppCoordinator.self) private var coordinator
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        if coordinator.appState.isLocked {
            Button("Stop Cleaning", action: coordinator.stopCleaning)
        } else {
            Button("Start Cleaning", action: coordinator.startCleaning)
        }

        Divider()

        Button("Open KeyBrush") {
            openWindow(id: MainWindow.id)
            coordinator.mainWindowDidOpen()
        }

        Divider()

        Button("Quit KeyBrush", action: coordinator.quit)
            .keyboardShortcut("q")
    }
}
