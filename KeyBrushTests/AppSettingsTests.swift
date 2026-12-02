import Foundation
import Testing
@testable import KeyBrush

@MainActor
struct AppSettingsTests {
    private let suiteName = "AppSettingsTests-\(UUID().uuidString)"

    private func makeDefaults() -> UserDefaults {
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    @Test func defaultsWhenNothingIsStored() {
        let settings = AppSettings(defaults: makeDefaults())

        #expect(settings.lockKeyboard)
        #expect(settings.lockPointer)
        #expect(settings.lockTouchBar)
        #expect(settings.screenStyle == .dimmed)
        #expect(settings.autoUnlockSeconds == 30)
        #expect(!settings.launchToClean)
        #expect(settings.appearance == .system)
        #expect(settings.unlockWithPointerHold)
        #expect(settings.unlockWithCommandHold)
        #expect(!settings.hasCompletedSetup)
    }

    @Test func changesAreStoredAndReloaded() {
        let defaults = makeDefaults()
        let settings = AppSettings(defaults: defaults)

        settings.lockKeyboard = false
        settings.lockPointer = false
        settings.lockTouchBar = false
        settings.screenStyle = .black
        settings.autoUnlockSeconds = 60
        settings.launchToClean = true
        settings.appearance = .dark
        settings.unlockWithPointerHold = false
        settings.unlockWithCommandHold = false

        let reloaded = AppSettings(defaults: defaults)
        #expect(!reloaded.lockKeyboard)
        #expect(!reloaded.lockPointer)
        #expect(!reloaded.lockTouchBar)
        #expect(reloaded.screenStyle == .black)
        #expect(reloaded.autoUnlockSeconds == 60)
        #expect(reloaded.launchToClean)
        #expect(reloaded.appearance == .dark)
        #expect(!reloaded.unlockWithPointerHold)
        #expect(!reloaded.unlockWithCommandHold)
    }

    @Test func invalidStoredValuesFallBackToDefaults() {
        let defaults = makeDefaults()
        defaults.set("neon", forKey: AppSettings.Key.screenStyle)
        defaults.set(7, forKey: AppSettings.Key.autoUnlockSeconds)

        let settings = AppSettings(defaults: defaults)

        #expect(settings.screenStyle == .dimmed)
        #expect(settings.autoUnlockSeconds == 30)
    }

    @Test func oldOffValueBecomesTheDefault() {
        let defaults = makeDefaults()
        defaults.set(0, forKey: AppSettings.Key.autoUnlockSeconds)

        #expect(AppSettings(defaults: defaults).autoUnlockSeconds == 30)
    }
}
