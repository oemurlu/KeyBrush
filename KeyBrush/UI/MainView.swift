import SwiftUI

/// Placeholder main window content. Replaced by the final design in Phase 4.
struct MainView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "keyboard")
                .font(.system(size: 48))
                .foregroundStyle(.tint)
            Text("KeyBrush")
                .font(.title)
            Text(appState.isLocked ? "Locked" : "Ready")
                .foregroundStyle(.secondary)
        }
        .padding(40)
    }
}

#Preview {
    MainView()
        .environment(AppState())
}
