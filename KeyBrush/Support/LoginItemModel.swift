import Observation

/// Backs the "Open at login" toggle and keeps it in line with the system setting.
///
/// The user can also change this in System Settings › Login Items, so the system is the
/// source of truth: call `refresh()` when the settings window appears.
@Observable
final class LoginItemModel {
    /// What the toggle shows. Set it, then call `apply()`.
    var isEnabled: Bool
    private(set) var needsApproval: Bool
    private(set) var registrationFailed = false

    @ObservationIgnored private let service: any LoginItemControlling

    init(service: any LoginItemControlling) {
        self.service = service
        let status = service.status
        self.isEnabled = status != .disabled
        self.needsApproval = status == .needsApproval
    }

    func refresh() {
        let status = service.status
        let enabled = status != .disabled
        if enabled != isEnabled { isEnabled = enabled }
        if (status == .needsApproval) != needsApproval { needsApproval = status == .needsApproval }
    }

    /// Registers or unregisters to match `isEnabled`. On failure the toggle goes back to the real state.
    func apply() {
        let systemEnabled = service.status != .disabled
        guard isEnabled != systemEnabled else { return }
        do {
            if isEnabled {
                try service.register()
            } else {
                try service.unregister()
            }
            registrationFailed = false
        } catch {
            registrationFailed = true
        }
        refresh()
    }

    func openSystemSettings() {
        service.openSystemSettings()
    }
}
