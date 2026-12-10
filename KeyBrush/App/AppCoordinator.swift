import AppKit
import Observation

/// Owns app flow: the main window's Dock presence, starting and stopping a lock, quitting.
///
/// Views call into the coordinator instead of talking to AppKit or the engine directly.
@Observable
final class AppCoordinator {
    let appState: AppState
    let settings: AppSettings
    let session: LockSession
    let permission: PermissionMonitor
    let touchID: any BiometricUnlocking
    let stats: CleanStats
    let updates: UpdateModel
    /// The language this run started in. The app menu (built by macOS at launch) stays in it until the next launch.
    let launchLanguage: AppLanguage

    @ObservationIgnored private let overlay: any OverlayPresenting
    @ObservationIgnored private let activation: any ActivationControlling
    @ObservationIgnored private let sounds: any SoundPlaying
    @ObservationIgnored private var terminationObserver: (any NSObjectProtocol)?
    @ObservationIgnored private let systemLanguages: () -> [String]

    init(
        appState: AppState,
        settings: AppSettings,
        session: LockSession,
        permission: PermissionMonitor,
        overlay: any OverlayPresenting,
        activation: any ActivationControlling,
        sounds: any SoundPlaying,
        touchID: any BiometricUnlocking,
        stats: CleanStats,
        updates: UpdateModel = UpdateModel(updater: NoUpdates()),
        systemLanguages: @escaping () -> [String] = SystemLanguages.preferred,
        launchLanguages: [String] = Bundle.main.preferredLocalizations
    ) {
        self.appState = appState
        self.settings = settings
        self.session = session
        self.permission = permission
        self.overlay = overlay
        self.activation = activation
        self.sounds = sounds
        self.touchID = touchID
        self.stats = stats
        self.updates = updates
        self.systemLanguages = systemLanguages
        launchLanguage = AppLanguage.bestMatch(for: launchLanguages)

        activation.setAppearance(settings.appearance)

        session.onEnd = { [weak self] reason in
            self?.lockDidEnd(reason)
        }
        // Restore hotkeys and presentation if the app quits during a lock.
        terminationObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.session.stop(.stopped)
            }
        }
    }

    /// The live app: real event tap, CGS hotkeys and kiosk presentation.
    static func live() -> AppCoordinator {
        let session = LockSession(
            inputBlocker: EventTap(),
            hotKeys: CGSSystemHotKeys(),
            presentation: KioskPresentation()
        )
        let appState = AppState()
        // Unit tests run inside the app: keep Sparkle (and its network checks) out of them.
        let updater: any UpdateChecking = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil
            ? SparkleUpdater(mayCheck: { appState.lockState.allowsUpdateChecks })
            : NoUpdates()
        let coordinator = AppCoordinator(
            appState: appState,
            settings: AppSettings(),
            session: session,
            permission: PermissionMonitor(checker: AccessibilityPermission()),
            overlay: OverlayController(session: session),
            activation: AppKitActivation(),
            sounds: SystemSoundPlayer(),
            touchID: TouchIDUnlock(),
            stats: CleanStats(),
            updates: UpdateModel(updater: updater)
        )
        coordinator.appDidLaunch()
        return coordinator
    }

    // MARK: Language

    /// The supported language that matches the Mac's language list.
    var macLanguage: AppLanguage {
        AppLanguage.bestMatch(for: systemLanguages())
    }

    /// The language the app's own views show right now.
    var displayLanguage: AppLanguage {
        settings.language == .system ? macLanguage : settings.language
    }

    /// Locale for the app's views. Keeps the Mac's region formats while the language is unchanged.
    var locale: Locale {
        displayLanguage == launchLanguage ? .current : Locale(identifier: displayLanguage.rawValue)
    }

    // MARK: Main window

    /// The main window became visible: show the Dock icon and bring the app forward.
    func mainWindowDidOpen() {
        activation.setShowsInDock(true)
        activation.activate()
    }

    /// The main window closed: keep running from the menu bar only.
    func mainWindowDidClose() {
        activation.setShowsInDock(false)
    }

    /// Settings and other windows opened: bring the app forward.
    func auxiliaryWindowDidOpen() {
        activation.activate()
    }

    // MARK: Setup

    /// The main window shows the setup flow instead of its normal content.
    var showsSetup: Bool {
        !settings.hasCompletedSetup || appState.needsPermission
    }

    /// The setup flow only needs the permission step (setup was done before, permission is gone).
    var setupNeedsOnlyPermission: Bool {
        settings.hasCompletedSetup && appState.needsPermission
    }

    func finishSetup() {
        settings.hasCompletedSetup = true
        appState.needsPermission = false
    }

    // MARK: Permission

    /// Sends the user to System Settings and watches for the switch to flip.
    func openPermissionSettings() {
        permission.openSystemSettings()
        permission.start()
    }

    // MARK: Appearance

    func setAppearance(_ mode: AppearanceMode) {
        settings.appearance = mode
        activation.setAppearance(mode)
    }

    // MARK: Lock

    func startCleaning() {
        guard appState.lockState == .idle else { return }

        permission.refresh()
        guard permission.isGranted else {
            appState.needsPermission = true
            return
        }
        appState.needsPermission = false

        appState.lockState = .locking
        appState.lastLockError = nil
        appState.finishedCleanNumber = nil
        appState.lastEndReason = nil

        let policy = LockPolicy(
            lockKeyboard: settings.lockKeyboard,
            lockPointer: settings.lockPointer,
            lockTouchBar: settings.lockTouchBar
        )
        let timeout = TimeInterval(settings.autoUnlockSeconds)

        do {
            try session.start(
                policy: policy,
                autoUnlockAfter: timeout,
                maximumDuration: min(timeout + LockSession.safetyMargin, LockSession.maximumDuration),
                detector: UnlockDetector(
                    allowsPointerHold: settings.unlockWithPointerHold,
                    allowsCommandHold: settings.unlockWithCommandHold
                )
            )
            let usesTouchID = settings.unlockWithTouchID && touchID.isAvailable
            // Start Touch ID first: its inline prompt view goes into the lock screen.
            let touchIDPrompt = usesTouchID
                ? touchID.begin { [weak self] in self?.session.stop(.unlockedByUser) }
                : nil
            overlay.show(
                style: settings.screenStyle,
                emptyTouchBar: policy.touchBar,
                unlockMethods: UnlockMethods(
                    pointerHold: settings.unlockWithPointerHold,
                    commandHold: settings.unlockWithCommandHold,
                    touchID: usesTouchID
                ),
                touchIDPrompt: touchIDPrompt,
                locale: locale
            )
            appState.lockState = .locked
            playSound(.lock)
        } catch {
            appState.lockState = .idle
            appState.lastLockError = error
        }
    }

    /// Delay before "Start cleaning when KeyBrush opens" kicks in, so the user sees what is happening.
    static let launchToCleanDelay: Duration = .seconds(2)

    /// Call once after launch. Starts a lock when the user turned on "Start cleaning when KeyBrush opens".
    func appDidLaunch(delay: Duration = AppCoordinator.launchToCleanDelay) {
        guard settings.launchToClean else { return }
        Task { [weak self] in
            try? await Task.sleep(for: delay)
            self?.startCleaning()
        }
    }

    func stopCleaning() {
        session.stop(.stopped)
    }

    private func lockDidEnd(_ reason: LockEndReason) {
        touchID.cancel()
        overlay.hide()
        appState.lockState = .idle
        appState.lastEndReason = reason
        if reason != .failed {
            appState.finishedCleanNumber = stats.recordClean()
        }
        playSound(.unlock)
    }

    /// The user closed the "nice work" banner.
    func dismissCleanBanner() {
        appState.finishedCleanNumber = nil
    }

    private func playSound(_ cue: SoundCue) {
        guard settings.playsSounds else { return }
        sounds.play(cue)
    }

    // MARK: Updates

    /// No update window may open over the lock screen.
    var canCheckForUpdates: Bool {
        updates.canCheckForUpdates && appState.lockState.allowsUpdateChecks
    }

    func checkForUpdates() {
        guard canCheckForUpdates else { return }
        updates.checkForUpdates()
    }

    // MARK: App

    func quit() {
        activation.terminate()
    }

    func relaunch() {
        activation.relaunch()
    }
}
