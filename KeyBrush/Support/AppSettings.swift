import Foundation
import Observation

/// User settings, stored in `UserDefaults`.
///
/// Each property writes itself back on change, so views can bind to it directly.
@Observable
final class AppSettings {
    enum Key {
        static let lockKeyboard = "lockKeyboard"
        static let lockPointer = "lockPointer"
        static let lockTouchBar = "lockTouchBar"
        static let screenStyle = "screenStyle"
        static let autoUnlockSeconds = "autoUnlockSeconds"
        static let launchToClean = "launchToClean"
        static let appearance = "appearance"
        static let unlockWithPointerHold = "unlockWithPointerHold"
        static let unlockWithCommandHold = "unlockWithCommandHold"
        static let hasCompletedSetup = "hasCompletedSetup"
        static let playsSounds = "playsSounds"
        static let unlockWithTouchID = "unlockWithTouchID"
        static let language = "language"
        /// The system key for an app's own language list. Set, it makes the next launch use that
        /// language everywhere (menus too); the same key System Settings › Language & Region writes.
        static let appleLanguages = "AppleLanguages"
    }

    /// Allowed values for `autoUnlockSeconds`. A lock always ends on its own, so there is no "off".
    static let autoUnlockChoices = [15, 30, 60, 120, 300]
    static let defaultAutoUnlockSeconds = 30

    @ObservationIgnored private let defaults: UserDefaults

    var lockKeyboard: Bool {
        didSet { defaults.set(lockKeyboard, forKey: Key.lockKeyboard) }
    }

    var lockPointer: Bool {
        didSet { defaults.set(lockPointer, forKey: Key.lockPointer) }
    }

    var lockTouchBar: Bool {
        didSet { defaults.set(lockTouchBar, forKey: Key.lockTouchBar) }
    }

    var screenStyle: ScreenStyle {
        didSet { defaults.set(screenStyle.rawValue, forKey: Key.screenStyle) }
    }

    /// Unlock automatically after this many seconds. One of `autoUnlockChoices`.
    var autoUnlockSeconds: Int {
        didSet { defaults.set(autoUnlockSeconds, forKey: Key.autoUnlockSeconds) }
    }

    /// Start a lock right after the app launches.
    var launchToClean: Bool {
        didSet { defaults.set(launchToClean, forKey: Key.launchToClean) }
    }

    /// Light, dark, or follow the Mac.
    var appearance: AppearanceMode {
        didSet { defaults.set(appearance.rawValue, forKey: Key.appearance) }
    }

    /// Holding a mouse/trackpad button for 3 s unlocks.
    var unlockWithPointerHold: Bool {
        didSet { defaults.set(unlockWithPointerHold, forKey: Key.unlockWithPointerHold) }
    }

    /// Holding Left ⌘ + Right ⌘ for 3 s unlocks.
    var unlockWithCommandHold: Bool {
        didSet { defaults.set(unlockWithCommandHold, forKey: Key.unlockWithCommandHold) }
    }

    /// Touch ID also ends a lock early. Off by default.
    var unlockWithTouchID: Bool {
        didSet { defaults.set(unlockWithTouchID, forKey: Key.unlockWithTouchID) }
    }

    /// Play a short sound when a lock starts and ends.
    var playsSounds: Bool {
        didSet { defaults.set(playsSounds, forKey: Key.playsSounds) }
    }

    /// The language KeyBrush shows. Also written as the app's `AppleLanguages`, so menus and
    /// window titles follow after the next launch.
    var language: AppLanguage {
        didSet {
            defaults.set(language.rawValue, forKey: Key.language)
            if language == .system {
                defaults.removeObject(forKey: Key.appleLanguages)
            } else {
                defaults.set([language.rawValue], forKey: Key.appleLanguages)
            }
        }
    }

    /// The first-launch setup flow was finished once.
    var hasCompletedSetup: Bool {
        didSet { defaults.set(hasCompletedSetup, forKey: Key.hasCompletedSetup) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        lockKeyboard = defaults.object(forKey: Key.lockKeyboard) as? Bool ?? true
        lockPointer = defaults.object(forKey: Key.lockPointer) as? Bool ?? true
        lockTouchBar = defaults.object(forKey: Key.lockTouchBar) as? Bool ?? true
        screenStyle = defaults.string(forKey: Key.screenStyle).flatMap(ScreenStyle.init) ?? .dimmed
        let seconds = defaults.object(forKey: Key.autoUnlockSeconds) as? Int ?? Self.defaultAutoUnlockSeconds
        autoUnlockSeconds = Self.autoUnlockChoices.contains(seconds) ? seconds : Self.defaultAutoUnlockSeconds
        launchToClean = defaults.object(forKey: Key.launchToClean) as? Bool ?? false
        appearance = defaults.string(forKey: Key.appearance).flatMap(AppearanceMode.init) ?? .system
        unlockWithPointerHold = defaults.object(forKey: Key.unlockWithPointerHold) as? Bool ?? true
        unlockWithCommandHold = defaults.object(forKey: Key.unlockWithCommandHold) as? Bool ?? true
        hasCompletedSetup = defaults.object(forKey: Key.hasCompletedSetup) as? Bool ?? false
        playsSounds = defaults.object(forKey: Key.playsSounds) as? Bool ?? true
        unlockWithTouchID = defaults.object(forKey: Key.unlockWithTouchID) as? Bool ?? false
        language = defaults.string(forKey: Key.language).flatMap(AppLanguage.init) ?? .system
    }
}
