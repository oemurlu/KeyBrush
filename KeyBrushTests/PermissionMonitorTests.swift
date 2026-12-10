import Testing
@testable import KeyBrush

@MainActor
struct PermissionMonitorTests {
    private let checker = FakePermission()

    @Test func readsTheStateAtStart() {
        checker.isGranted = false

        #expect(!PermissionMonitor(checker: checker).isGranted)
    }

    @Test func refreshPicksUpAChange() {
        checker.isGranted = false
        let monitor = PermissionMonitor(checker: checker)

        checker.isGranted = true
        monitor.refresh()

        #expect(monitor.isGranted)
    }

    @Test func pollingNoticesTheSwitchFlipping() async throws {
        checker.isGranted = false
        let monitor = PermissionMonitor(checker: checker, interval: .milliseconds(10))
        monitor.start()
        defer { monitor.stop() }

        checker.isGranted = true
        for _ in 0..<50 where !monitor.isGranted {
            try await Task.sleep(for: .milliseconds(10))
        }

        #expect(monitor.isGranted)
    }

    @Test func noticesARevokedPermission() async throws {
        let monitor = PermissionMonitor(checker: checker, interval: .milliseconds(10))
        monitor.start()
        defer { monitor.stop() }

        checker.isGranted = false
        for _ in 0..<50 where monitor.isGranted {
            try await Task.sleep(for: .milliseconds(10))
        }

        #expect(!monitor.isGranted)
    }

    @Test func openSystemSettingsGoesToTheChecker() {
        let monitor = PermissionMonitor(checker: checker)

        monitor.openSystemSettings()

        #expect(checker.openCount == 1)
    }

    @Test func reportsALimitedGrant() {
        checker.isGranted = false
        checker.isLimited = true
        let monitor = PermissionMonitor(checker: checker)
        monitor.refresh()

        #expect(monitor.isLimited)

        checker.isGranted = true
        monitor.refresh()

        #expect(!monitor.isLimited)
    }
}
