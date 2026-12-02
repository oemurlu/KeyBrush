/// The one permission KeyBrush needs: "Device Control and Data Access" on macOS 27,
/// "Accessibility" on macOS 15.6–26. Behind a protocol so the app flow can be tested with a fake.
protocol PermissionChecking: AnyObject {
    /// Whether KeyBrush may create an active event tap right now.
    var isGranted: Bool { get }
    /// Opens the right System Settings page and adds KeyBrush to its list.
    func openSystemSettings()
}
