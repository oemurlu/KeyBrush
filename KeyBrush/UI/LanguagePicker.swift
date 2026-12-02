import SwiftUI

/// Picks the app language: "Match the Mac (…)" first, then every language by its own name.
/// The app's windows switch at once; `AppCoordinator.needsRestartForLanguage` says when menus lag behind.
struct LanguagePicker: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        @Bindable var settings = coordinator.settings

        Picker("Language", selection: $settings.language) {
            Text("Match the Mac (\(coordinator.macLanguage.nativeName))")
                .tag(AppLanguage.system)
            Divider()
            ForEach(AppLanguage.supported) { language in
                Text(verbatim: language.nativeName)
                    .tag(language)
            }
        }
        // A new control for each choice: on macOS 26 the pop-up button otherwise keeps
        // the width of the previous title (the label and title change language too).
        .id(settings.language)
    }
}
