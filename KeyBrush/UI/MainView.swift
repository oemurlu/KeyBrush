import SwiftUI

/// Placeholder main window content. Replaced by the final design in Phase 4.
struct MainView: View {
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "keyboard")
                .font(.system(size: 48))
                .foregroundStyle(.tint)
                .accessibilityHidden(true)

            Text("KeyBrush")
                .font(.title)

            Text(coordinator.appState.isLocked ? "Locked" : "Ready")
                .foregroundStyle(.secondary)

            if coordinator.appState.isLocked {
                Button("Stop Cleaning", action: coordinator.stopCleaning)
                    .controlSize(.large)
            } else {
                Button("Start Cleaning", action: coordinator.startCleaning)
                    .controlSize(.large)
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding(40)
        .frame(minWidth: 360, minHeight: 280)
        .onAppear(perform: coordinator.mainWindowDidOpen)
        .onDisappear(perform: coordinator.mainWindowDidClose)
    }
}

#Preview {
    MainView()
        .environment(
            AppCoordinator(
                appState: AppState(),
                settings: AppSettings(),
                session: LockSession(
                    inputBlocker: EventTap(),
                    hotKeys: CGSSystemHotKeys(),
                    presentation: KioskPresentation()
                ),
                overlay: PreviewOverlay(),
                activation: PreviewActivation()
            )
        )
}
