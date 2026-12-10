import Foundation
import Testing
@testable import KeyBrush

@MainActor
struct AppCoordinatorTests {
    private final class FakeActivation: ActivationControlling {
        var showsInDock: [Bool] = []
        var activateCount = 0
        var terminateCount = 0
        var relaunchCount = 0
        var appearances: [AppearanceMode] = []

        func setShowsInDock(_ showsInDock: Bool) { self.showsInDock.append(showsInDock) }
        func activate() { activateCount += 1 }
        func terminate() { terminateCount += 1 }
        func relaunch() { relaunchCount += 1 }
        func setAppearance(_ mode: AppearanceMode) { appearances.append(mode) }
    }

    private let activation = FakeActivation()
    private let blocker = FakeInputBlocker()
    private let hotKeys = FakeHotKeys()
    private let overlay = FakeOverlay()
    private let safetyTimer = FakeSafetyTimer()
    private let permission = FakePermission()
    private let sounds = FakeSounds()
    private let touchID = FakeTouchID()
    private let updater = FakeUpdater()
    private let stats = CleanStats(defaults: UserDefaults(suiteName: "CleanStats-\(UUID().uuidString)")!)
    private let settings = AppSettings(defaults: UserDefaults(suiteName: "AppCoordinatorTests-\(UUID().uuidString)")!)

    /// The Mac's language list for these tests.
    private let macLanguages = ["tr-TR", "en"]

    private func makeCoordinator() -> AppCoordinator {
        let session = LockSession(
            inputBlocker: blocker,
            hotKeys: hotKeys,
            presentation: FakePresentation(),
            safetyTimer: safetyTimer,
            pollInterval: .seconds(3600)
        )
        return AppCoordinator(
            appState: AppState(),
            settings: settings,
            session: session,
            permission: PermissionMonitor(checker: permission),
            overlay: overlay,
            activation: activation,
            sounds: sounds,
            touchID: touchID,
            stats: stats,
            updates: UpdateModel(updater: updater),
            systemLanguages: { [macLanguages] in macLanguages },
            launchLanguages: ["tr"]
        )
    }

    // MARK: Language

    @Test func followsTheMacByDefault() {
        let coordinator = makeCoordinator()

        #expect(coordinator.displayLanguage == .turkish)
        #expect(coordinator.locale == .current)
    }

    @Test func pickingAnotherLanguageChangesTheViewsLocale() {
        let coordinator = makeCoordinator()

        settings.language = .german

        #expect(coordinator.displayLanguage == .german)
        #expect(coordinator.locale.language.languageCode == .german)
    }

    // MARK: Window

    @Test func openingTheWindowShowsTheDockIconAndActivates() {
        let coordinator = makeCoordinator()

        coordinator.mainWindowDidOpen()

        #expect(activation.showsInDock == [true])
        #expect(activation.activateCount == 1)
    }

    @Test func closingTheWindowHidesTheDockIcon() {
        let coordinator = makeCoordinator()

        coordinator.mainWindowDidOpen()
        coordinator.mainWindowDidClose()

        #expect(activation.showsInDock == [true, false])
    }

    // MARK: Lock

    @Test func startCleaningLocksWithThePolicyFromSettings() {
        settings.lockPointer = false
        settings.screenStyle = .black
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(coordinator.appState.lockState == .locked)
        #expect(overlay.shownStyles == [.black])
        #expect(overlay.emptyTouchBarValues == [true])
        #expect(blocker.lastPolicy == LockPolicy(lockKeyboard: true, lockPointer: false, lockTouchBar: true))
    }

    @Test func noUpdateCheckDuringALock() {
        let coordinator = makeCoordinator()
        #expect(coordinator.canCheckForUpdates)

        coordinator.startCleaning()
        coordinator.checkForUpdates()

        #expect(!coordinator.canCheckForUpdates)
        #expect(updater.checkCount == 0)

        coordinator.stopCleaning()
        coordinator.checkForUpdates()

        #expect(updater.checkCount == 1)
    }

    @Test func touchBarSettingReachesTheOverlay() {
        settings.lockTouchBar = false
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(overlay.emptyTouchBarValues == [false])
    }

    @Test func autoUnlockSettingSetsTimeoutAndShortSafetyLimit() {
        settings.autoUnlockSeconds = 60
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(coordinator.session.remainingTime() != nil)
        #expect(safetyTimer.lastDelay == 60 + LockSession.safetyMargin)
    }

    @Test func defaultLockEndsWithinAMinute() {
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(safetyTimer.lastDelay == 30 + LockSession.safetyMargin)
    }

    @Test func stopCleaningReturnsToIdleWithReason() {
        let coordinator = makeCoordinator()
        coordinator.startCleaning()

        coordinator.stopCleaning()

        #expect(coordinator.appState.lockState == .idle)
        #expect(coordinator.appState.lastEndReason == .stopped)
        #expect(!hotKeys.isDisabled)
        #expect(overlay.hideCount == 1)
    }

    @Test func playsSoundsOnLockAndUnlock() {
        let coordinator = makeCoordinator()

        coordinator.startCleaning()
        coordinator.stopCleaning()

        #expect(sounds.played == [.lock, .unlock])
    }

    @Test func staysQuietWhenSoundsAreOff() {
        settings.playsSounds = false
        let coordinator = makeCoordinator()

        coordinator.startCleaning()
        coordinator.stopCleaning()

        #expect(sounds.played.isEmpty)
    }

    @Test func noSoundWhenTheLockFailsToStart() {
        blocker.startError = .tapCreationFailed
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(sounds.played.isEmpty)
    }

    @Test func lockScreenListsOnlyEnabledHoldMethods() {
        settings.unlockWithPointerHold = false
        settings.unlockWithCommandHold = true
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(overlay.unlockMethodValues == [UnlockMethods(pointerHold: false, commandHold: true, touchID: false)])
    }

    @Test func touchIDIsOffByDefault() {
        touchID.isAvailable = true
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(touchID.beginCount == 0)
        #expect(overlay.unlockMethodValues.map(\.touchID) == [false])
    }

    @Test func touchIDUnlocksWhenTurnedOn() {
        touchID.isAvailable = true
        settings.unlockWithTouchID = true
        let coordinator = makeCoordinator()

        coordinator.startCleaning()
        #expect(overlay.unlockMethodValues.map(\.touchID) == [true])
        #expect(overlay.touchIDPrompts.first.flatMap { $0 } === touchID.promptView)
        touchID.succeed()

        #expect(coordinator.appState.lockState == .idle)
        #expect(coordinator.appState.lastEndReason == .unlockedByUser)
    }

    @Test func touchIDIsSkippedWhenNotSetUp() {
        touchID.isAvailable = false
        settings.unlockWithTouchID = true
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(touchID.beginCount == 0)
        #expect(overlay.unlockMethodValues.map(\.touchID) == [false])
    }

    @Test func touchIDStopsWaitingWhenTheLockEnds() {
        touchID.isAvailable = true
        settings.unlockWithTouchID = true
        let coordinator = makeCoordinator()

        coordinator.startCleaning()
        coordinator.stopCleaning()

        #expect(touchID.cancelCount >= 1)
    }

    @Test func finishedCleanIsCountedAndShown() {
        let coordinator = makeCoordinator()

        coordinator.startCleaning()
        coordinator.stopCleaning()

        #expect(stats.count == 1)
        #expect(coordinator.appState.finishedCleanNumber == 1)
    }

    @Test func startingAgainHidesTheBanner() {
        let coordinator = makeCoordinator()
        coordinator.startCleaning()
        coordinator.stopCleaning()

        coordinator.startCleaning()

        #expect(coordinator.appState.finishedCleanNumber == nil)
    }

    @Test func dismissingHidesTheBannerButKeepsTheCount() {
        let coordinator = makeCoordinator()
        coordinator.startCleaning()
        coordinator.stopCleaning()

        coordinator.dismissCleanBanner()

        #expect(coordinator.appState.finishedCleanNumber == nil)
        #expect(stats.count == 1)
    }

    @Test func lockThatFailedToStartIsNotCounted() {
        blocker.startError = .tapCreationFailed
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(stats.count == 0)
    }

    @Test func lockEndingOnItsOwnReturnsToIdle() {
        let coordinator = makeCoordinator()
        coordinator.startCleaning()

        blocker.setStatus { $0.isUnlockRequested = true }
        coordinator.session.tick()

        #expect(coordinator.appState.lockState == .idle)
        #expect(coordinator.appState.lastEndReason == .unlockedByUser)
        #expect(overlay.hideCount == 1)
    }

    @Test func failedStartStaysIdleAndKeepsTheError() {
        blocker.startError = .tapCreationFailed
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(coordinator.appState.lockState == .idle)
        #expect(coordinator.appState.lastLockError == .inputBlockingFailed(.tapCreationFailed))
        #expect(overlay.shownStyles.isEmpty)
    }

    @Test func startCleaningIsIgnoredWhileNotIdle() {
        let coordinator = makeCoordinator()
        coordinator.appState.lockState = .locking

        coordinator.startCleaning()

        #expect(coordinator.appState.lockState == .locking)
        #expect(blocker.startCount == 0)
    }

    @Test func launchToCleanStartsALockAfterLaunch() async throws {
        settings.launchToClean = true
        let coordinator = makeCoordinator()

        coordinator.appDidLaunch(delay: .milliseconds(10))
        for _ in 0..<50 where coordinator.appState.lockState == .idle {
            try await Task.sleep(for: .milliseconds(10))
        }

        #expect(coordinator.appState.lockState == .locked)
    }

    @Test func noLockAtLaunchByDefault() async throws {
        let coordinator = makeCoordinator()

        coordinator.appDidLaunch(delay: .milliseconds(10))
        try await Task.sleep(for: .milliseconds(100))

        #expect(coordinator.appState.lockState == .idle)
        #expect(blocker.startCount == 0)
    }

    @Test func unlockMethodSettingsReachTheDetector() {
        settings.unlockWithPointerHold = false
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(blocker.lastDetector?.allowsPointerHold == false)
        #expect(blocker.lastDetector?.allowsCommandHold == true)
    }

    @Test func nothingToLockShowsAnError() {
        settings.lockKeyboard = false
        settings.lockPointer = false
        settings.lockTouchBar = false
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(coordinator.appState.lastLockError == .nothingToLock)
        #expect(coordinator.appState.lockState == .idle)
    }

    // MARK: Permission

    @Test func missingPermissionShowsSetupInsteadOfLocking() {
        permission.isGranted = false
        let coordinator = makeCoordinator()

        coordinator.startCleaning()

        #expect(coordinator.appState.needsPermission)
        #expect(coordinator.appState.lockState == .idle)
        #expect(blocker.startCount == 0)
    }

    @Test func grantingPermissionLetsTheNextStartLock() {
        permission.isGranted = false
        let coordinator = makeCoordinator()
        coordinator.startCleaning()

        permission.isGranted = true
        coordinator.startCleaning()

        #expect(!coordinator.appState.needsPermission)
        #expect(coordinator.appState.lockState == .locked)
    }

    @Test func openPermissionSettingsOpensSystemSettings() {
        let coordinator = makeCoordinator()

        coordinator.openPermissionSettings()
        coordinator.permission.stop()

        #expect(permission.openCount == 1)
    }

    // MARK: Setup

    @Test func firstLaunchShowsTheFullSetup() {
        let coordinator = makeCoordinator()

        #expect(coordinator.showsSetup)
        #expect(!coordinator.setupNeedsOnlyPermission)

        coordinator.finishSetup()
        #expect(!coordinator.showsSetup)
        #expect(settings.hasCompletedSetup)
    }

    @Test func revokedPermissionAfterSetupShowsOnlyThePermissionStep() {
        settings.hasCompletedSetup = true
        permission.isGranted = false
        let coordinator = makeCoordinator()
        #expect(!coordinator.showsSetup)

        coordinator.startCleaning()

        #expect(coordinator.showsSetup)
        #expect(coordinator.setupNeedsOnlyPermission)
    }

    @Test func appliesTheSavedAppearanceAtLaunch() {
        settings.appearance = .dark

        _ = makeCoordinator()

        #expect(activation.appearances == [.dark])
    }

    @Test func changingAppearanceSavesAndApplies() {
        let coordinator = makeCoordinator()

        coordinator.setAppearance(.light)

        #expect(settings.appearance == .light)
        #expect(activation.appearances == [.system, .light])
    }

    @Test func quitTerminatesTheApp() {
        let coordinator = makeCoordinator()

        coordinator.quit()

        #expect(activation.terminateCount == 1)
    }

    @Test func relaunchRestartsTheApp() {
        let coordinator = makeCoordinator()

        coordinator.relaunch()

        #expect(activation.relaunchCount == 1)
        #expect(activation.terminateCount == 0)
    }
}
