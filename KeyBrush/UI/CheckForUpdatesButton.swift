import SwiftUI

/// "Check for Updates…" for the app menu and the menu bar item.
struct CheckForUpdatesButton: View {
    // Passed in, because menu commands don't get the scene's environment.
    let coordinator: AppCoordinator

    var body: some View {
        Button("Check for Updates…", action: coordinator.checkForUpdates)
            .disabled(!coordinator.canCheckForUpdates)
    }
}
