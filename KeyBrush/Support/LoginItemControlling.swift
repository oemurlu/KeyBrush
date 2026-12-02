/// Opening at login, behind a protocol so the settings logic can be tested without touching the system.
protocol LoginItemControlling {
    var status: LoginItemStatus { get }
    func register() throws
    func unregister() throws
    func openSystemSettings()
}
