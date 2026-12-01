import SwiftUI

@main
struct KeyBrushApp: App {
    @State private var appState = AppState()
    @State private var settings = AppSettings()

    var body: some Scene {
        WindowGroup {
            MainView()
                .environment(appState)
                .environment(settings)
        }
    }
}
