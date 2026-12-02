import SwiftUI

/// Settings › Unlocking.
struct UnlockSettingsView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @Environment(\.locale) private var locale

    var body: some View {
        @Bindable var settings = coordinator.settings

        Form {
            Section {
                Picker("Unlock automatically after", selection: $settings.autoUnlockSeconds) {
                    ForEach(AppSettings.autoUnlockChoices, id: \.self) { seconds in
                        Text(AutoUnlockText.duration(seconds: seconds, locale: locale)).tag(seconds)
                    }
                }
            } footer: {
                Text("For safety, a lock always ends 15 seconds after this time at the latest.")
                    .foregroundStyle(.secondary)
            }

            Section("Unlock early") {
                Toggle("Hold the mouse button for 3 seconds", isOn: $settings.unlockWithPointerHold)
                Toggle("Hold Left ⌘ + Right ⌘ for 3 seconds", isOn: $settings.unlockWithCommandHold)
                Toggle(isOn: $settings.unlockWithTouchID) {
                    Text("Unlock with Touch ID")
                    if !coordinator.touchID.isAvailable {
                        Text("Touch ID is not set up on this Mac.")
                    }
                }
                .disabled(!coordinator.touchID.isAvailable)
            }
        }
        .formStyle(.grouped)
        .fixedSize(horizontal: false, vertical: true)
    }
}
