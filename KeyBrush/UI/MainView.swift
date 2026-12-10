import SwiftUI

/// Main window (approved mockup A): pick how long, then start.
struct MainView: View {
    static let repositoryURL = URL(string: "https://github.com/oemurlu/KeyBrush")!

    @Environment(AppCoordinator.self) private var coordinator
    @Environment(\.openSettings) private var openSettings
    @Environment(\.locale) private var locale

    var body: some View {
        Group {
            if coordinator.showsSetup {
                SetupView(
                    model: SetupViewModel(
                        permission: coordinator.permission,
                        onlyPermission: coordinator.setupNeedsOnlyPermission,
                        onRelaunch: coordinator.relaunch,
                        onFinish: coordinator.finishSetup
                    )
                )
                .id(coordinator.setupNeedsOnlyPermission)
            } else {
                readyView
            }
        }
        .frame(width: 640, height: 440)
        .animation(.default, value: coordinator.appState.finishedCleanNumber)
        .onAppear(perform: coordinator.mainWindowDidOpen)
        .onDisappear(perform: coordinator.mainWindowDidClose)
    }

    /// The normal "Ready to clean" content.
    private var readyView: some View {
        @Bindable var settings = coordinator.settings

        return VStack(spacing: 0) {
            if let number = coordinator.appState.finishedCleanNumber {
                CleanBanner(number: number, onDismiss: coordinator.dismissCleanBanner)
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }

            VStack(spacing: 18) {
                MascotView()
                    .frame(width: 96, height: 96)

                VStack(spacing: 6) {
                    Text(coordinator.appState.isLocked ? "Cleaning…" : "Ready to clean")
                        .font(.title.weight(.bold))
                    Text("Keyboard, mouse and trackpad stop until you unlock.")
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 10) {
                    Text("Unlocks by itself after")
                        .foregroundStyle(.secondary)
                    Picker("Unlocks by itself after", selection: $settings.autoUnlockSeconds) {
                        ForEach(AppSettings.autoUnlockChoices, id: \.self) { seconds in
                            Text(AutoUnlockText.shortDuration(seconds: seconds, locale: locale)).tag(seconds)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .fixedSize()
                }
                .font(.callout)

                if coordinator.appState.isLocked {
                    Button("Stop Cleaning", action: coordinator.stopCleaning)
                        .controlSize(.extraLarge)
                } else {
                    Button(action: coordinator.startCleaning) {
                        Text("Start Cleaning")
                            .font(.headline)
                            .padding(.horizontal, 20)
                    }
                    .controlSize(.extraLarge)
                    .prominentButtonStyle()
                    .tint(.brandAccent)
                    .keyboardShortcut(.defaultAction)
                    // New button per language, so the glass matches the new title's width.
                    .id(locale.identifier)
                }

                Text("Unlock early: hold the mouse button or Left ⌘ + Right ⌘ for 3 seconds.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                if let error = coordinator.appState.lastLockError {
                    VStack(spacing: 6) {
                        Label(LockErrorText.message(for: error, locale: locale), systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.orange)
                            .multilineTextAlignment(.center)

                        if case .inputBlockingFailed = error {
                            Button("Open System Settings", action: coordinator.openPermissionSettings)
                                .buttonStyle(.link)
                        }
                    }
                    .font(.footnote)
                }
            }
            .padding(.horizontal, 48)
            .frame(maxHeight: .infinity)

            Divider()

            HStack {
                Link(destination: Self.repositoryURL) {
                    Label("Made by @oemurlu", systemImage: "chevron.left.forwardslash.chevron.right")
                }
                Spacer()
                if coordinator.stats.count > 0 {
                    Text("^[\(coordinator.stats.count) clean](inflect: true) so far")
                }
                Spacer()
                Button("Options…") {
                    openSettings()
                    coordinator.auxiliaryWindowDidOpen()
                }
                .buttonStyle(.link)
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 18)
            .frame(height: 38)
        }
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
                permission: PermissionMonitor(checker: AccessibilityPermission()),
                overlay: PreviewOverlay(),
                activation: PreviewActivation(),
                sounds: SilentSounds(),
                touchID: NoTouchID(),
                stats: CleanStats()
            )
        )
}
