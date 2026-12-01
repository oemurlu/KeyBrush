/// Kiosk-style app presentation during a lock: hides the Dock and menu bar and
/// disables app switching, Force Quit and log out while KeyBrush is frontmost.
protocol PresentationControlling: AnyObject {
    func enterKioskMode()
    /// Restores the options that were active before `enterKioskMode()`. Safe to call more than once.
    func exitKioskMode()
}
