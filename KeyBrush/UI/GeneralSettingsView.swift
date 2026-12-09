import SwiftUI

/// Settings › General.
struct GeneralSettingsView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @Environment(LoginItemModel.self) private var loginItem

    var body: some View {
        @Bindable var settings = coordinator.settings
        @Bindable var loginItem = self.loginItem
        @Bindable var updates = coordinator.updates

        Form {
            LanguagePicker()

            Picker("Appearance", selection: $settings.appearance) {
                Text("Match the Mac").tag(AppearanceMode.system)
                Text("Light").tag(AppearanceMode.light)
                Text("Dark").tag(AppearanceMode.dark)
            }
            .pickerStyle(.segmented)

            Toggle("Start cleaning when KeyBrush opens", isOn: $settings.launchToClean)

            Toggle("Sounds on lock and unlock", isOn: $settings.playsSounds)

            Toggle(isOn: $loginItem.isEnabled) {
                Text("Open at login")
                if loginItem.needsApproval {
                    Text("Allow KeyBrush in System Settings › Login Items.")
                } else if loginItem.registrationFailed {
                    Text("Could not change this. Try again in System Settings › Login Items.")
                }
            }

            if loginItem.needsApproval || loginItem.registrationFailed {
                Button("Open Login Items Settings", action: loginItem.openSystemSettings)
                    .buttonStyle(.link)
            }

            Section("Updates") {
                Toggle("Automatically check for updates", isOn: $updates.automaticallyChecks)

                LabeledContent {
                    CheckForUpdatesButton(coordinator: coordinator)
                } label: {
                    Text("Version \(Bundle.main.appVersion)")
                }
            }
        }
        .formStyle(.grouped)
        .fixedSize(horizontal: false, vertical: true)
        .onChange(of: settings.appearance) { _, mode in
            coordinator.setAppearance(mode)
        }
        .onChange(of: loginItem.isEnabled) {
            loginItem.apply()
        }
        .onAppear(perform: loginItem.refresh)
    }
}
