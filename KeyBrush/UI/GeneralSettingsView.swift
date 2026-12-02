import SwiftUI

/// Settings › General.
struct GeneralSettingsView: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        @Bindable var settings = coordinator.settings

        Form {
            Picker("Appearance", selection: $settings.appearance) {
                Text("Match the Mac").tag(AppearanceMode.system)
                Text("Light").tag(AppearanceMode.light)
                Text("Dark").tag(AppearanceMode.dark)
            }
            .pickerStyle(.segmented)

            Toggle("Start cleaning when KeyBrush opens", isOn: $settings.launchToClean)
        }
        .formStyle(.grouped)
        .fixedSize(horizontal: false, vertical: true)
        .onChange(of: settings.appearance) { _, mode in
            coordinator.setAppearance(mode)
        }
    }
}
