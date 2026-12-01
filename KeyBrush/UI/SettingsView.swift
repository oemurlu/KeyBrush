import SwiftUI

/// Settings window. For now only the appearance; the full options (#15) come after their design is picked.
struct SettingsView: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        @Bindable var settings = coordinator.settings

        Form {
            Picker("Appearance", selection: $settings.appearance) {
                Text("Match the Mac").tag(AppearanceMode.system)
                Text("Light").tag(AppearanceMode.light)
                Text("Dark").tag(AppearanceMode.dark)
            }
            .pickerStyle(.radioGroup)
        }
        .formStyle(.grouped)
        .frame(width: 420)
        .fixedSize()
        .onAppear(perform: coordinator.auxiliaryWindowDidOpen)
        .onChange(of: settings.appearance) { _, mode in
            coordinator.setAppearance(mode)
        }
    }
}
