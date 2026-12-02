import SwiftUI

/// Settings › What to Lock.
struct LockSettingsView: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        @Bindable var settings = coordinator.settings

        Form {
            Section {
                Toggle(isOn: $settings.lockKeyboard) {
                    Text("Keyboard")
                    Text("Keys, shortcuts, media and F-keys")
                }
                Toggle(isOn: $settings.lockPointer) {
                    Text("Mouse and trackpad")
                    Text("Clicks, scrolling and gestures")
                }
                Toggle(isOn: $settings.lockTouchBar) {
                    Text("Touch Bar")
                    Text("Only on Macs that have one")
                }
            }

            Section {
                Picker("Lock screen", selection: $settings.screenStyle) {
                    Text("See-through blue").tag(ScreenStyle.dimmed)
                    Text("Black").tag(ScreenStyle.black)
                }
                .pickerStyle(.radioGroup)
            }
        }
        .formStyle(.grouped)
        .fixedSize(horizontal: false, vertical: true)
    }
}
