/// App-level window and Dock behaviour, behind a protocol so the coordinator can be unit tested.
protocol ActivationControlling {
    /// Shows the app in the Dock and app switcher (`true`) or makes it a menu bar–only app (`false`).
    func setShowsInDock(_ showsInDock: Bool)
    /// Brings the app to the front.
    func activate()
    /// Quits the app.
    func terminate()
    /// Quits and opens the app again, e.g. so menus pick up a new language.
    func relaunch()
    /// Forces light or dark for all windows, or follows the Mac.
    func setAppearance(_ mode: AppearanceMode)
}
