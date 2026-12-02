import SwiftUI

/// Settings window (approved layout A): toolbar tabs.
struct SettingsView: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        TabView {
            Tab("General", systemImage: "gearshape") {
                GeneralSettingsView()
            }
            Tab("What to Lock", systemImage: "keyboard") {
                LockSettingsView()
            }
            Tab("Unlocking", systemImage: "lock.open") {
                UnlockSettingsView()
            }
            Tab("About", systemImage: "info.circle") {
                AboutSettingsView()
            }
        }
        .frame(width: 520)
        .onAppear(perform: coordinator.auxiliaryWindowDidOpen)
    }
}
