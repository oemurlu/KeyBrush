import ServiceManagement

/// Opens KeyBrush itself at login with `SMAppService.mainApp` (macOS 13+).
struct MainAppLoginItem: LoginItemControlling {
    private var service: SMAppService { .mainApp }

    var status: LoginItemStatus {
        switch service.status {
        case .enabled: .enabled
        case .requiresApproval: .needsApproval
        case .notRegistered, .notFound: .disabled
        @unknown default: .disabled
        }
    }

    func register() throws {
        try service.register()
    }

    func unregister() throws {
        try service.unregister()
    }

    func openSystemSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }
}
