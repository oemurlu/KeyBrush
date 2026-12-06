import SwiftUI

/// Content of the menu bar item.
struct MenuBarMenu: View {
    @Environment(AppCoordinator.self) private var coordinator
    @Environment(\.openWindow) private var openWindow
    @Environment(\.locale) private var locale

    var body: some View {
        @Bindable var settings = coordinator.settings

        if coordinator.appState.isLocked {
            Button("Stop Cleaning", action: coordinator.stopCleaning)
        } else {
            Button("Start Cleaning (\(AutoUnlockText.duration(seconds: settings.autoUnlockSeconds, locale: locale)))") {
                coordinator.startCleaning()
                if coordinator.showsSetup {
                    // No permission yet: the main window shows the setup flow.
                    openWindow(id: MainWindow.id)
                    coordinator.mainWindowDidOpen()
                }
            }
        }

        Text("Unlock early: hold the mouse button or Left ⌘ + Right ⌘ for 3 s")

        Picker("Auto-unlock After", selection: $settings.autoUnlockSeconds) {
            ForEach(AppSettings.autoUnlockChoices, id: \.self) { seconds in
                Text(AutoUnlockText.duration(seconds: seconds, locale: locale)).tag(seconds)
            }
        }

        Divider()

        Button("Open KeyBrush") {
            openWindow(id: MainWindow.id)
            coordinator.mainWindowDidOpen()
        }

        CheckForUpdatesButton(coordinator: coordinator)

        SettingsLink {
            Text("Options…")
        }
        .keyboardShortcut(",")

        Divider()

        Button("Quit KeyBrush", action: coordinator.quit)
            .keyboardShortcut("q")
    }
}
