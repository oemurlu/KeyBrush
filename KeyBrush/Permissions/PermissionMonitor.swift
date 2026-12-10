import Observation

/// Keeps `isGranted` and `isLimited` current while something is watching (setup screen, main window).
///
/// macOS sends no reliable notification when the user flips the switch in System Settings,
/// so this polls once a second, only between `start()` and `stop()`.
@Observable
final class PermissionMonitor {
    private(set) var isGranted: Bool
    /// In the list but without full control yet (see `PermissionChecking.isLimited`).
    private(set) var isLimited: Bool

    @ObservationIgnored private let checker: any PermissionChecking
    @ObservationIgnored private let interval: Duration
    @ObservationIgnored private var pollTask: Task<Void, Never>?

    init(checker: any PermissionChecking, interval: Duration = .seconds(1)) {
        self.checker = checker
        self.interval = interval
        self.isGranted = checker.isGranted
        self.isLimited = checker.isLimited
    }

    /// Reads the current state once.
    func refresh() {
        let granted = checker.isGranted
        if granted != isGranted { isGranted = granted }
        let limited = !granted && checker.isLimited
        if limited != isLimited { isLimited = limited }
    }

    func openSystemSettings() {
        checker.openSystemSettings()
    }

    func start() {
        guard pollTask == nil else { return }
        refresh()
        pollTask = Task { [weak self, interval] in
            while !Task.isCancelled {
                try? await Task.sleep(for: interval)
                self?.refresh()
            }
        }
    }

    func stop() {
        pollTask?.cancel()
        pollTask = nil
    }
}
