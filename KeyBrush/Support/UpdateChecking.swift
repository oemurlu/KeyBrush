/// Checks for and installs new versions of the app. Sparkle in the app, fakes in tests and previews.
protocol UpdateChecking: AnyObject {
    /// False while a check is already running or the updater could not start.
    var canCheckForUpdates: Bool { get }
    /// Called on the main actor whenever `canCheckForUpdates` changes.
    var onCanCheckChange: ((Bool) -> Void)? { get set }
    /// Daily background checks. Stored by the updater itself.
    var automaticallyChecksForUpdates: Bool { get set }
    /// A check the user asked for: shows progress and the result in the updater's own window.
    func checkForUpdates()
}
