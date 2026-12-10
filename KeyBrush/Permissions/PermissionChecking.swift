/// The one permission KeyBrush needs (its name changes per macOS version, see `PermissionPage`).
/// Behind a protocol so the app flow can be tested with a fake.
protocol PermissionChecking: AnyObject {
    /// Whether KeyBrush may block input with an active event tap right now.
    var isGranted: Bool { get }
    /// KeyBrush is in the list but without full control (macOS 27.3 "Choose Apps"),
    /// or the grant only shows after a relaunch.
    var isLimited: Bool { get }
    /// Opens the right System Settings page (and adds KeyBrush to its list where macOS allows).
    func openSystemSettings()
}
