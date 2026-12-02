import Testing
@testable import KeyBrush

@MainActor
struct LoginItemModelTests {
    private final class FakeLoginItem: LoginItemControlling {
        struct Failure: Error {}

        var status: LoginItemStatus = .disabled
        var statusAfterRegister: LoginItemStatus = .enabled
        var fails = false
        var registerCount = 0
        var unregisterCount = 0

        func register() throws {
            registerCount += 1
            if fails { throw Failure() }
            status = statusAfterRegister
        }

        func unregister() throws {
            unregisterCount += 1
            if fails { throw Failure() }
            status = .disabled
        }

        func openSystemSettings() {}
    }

    private let service = FakeLoginItem()

    @Test func readsTheSystemStateAtStart() {
        service.status = .enabled

        #expect(LoginItemModel(service: service).isEnabled)
    }

    @Test func turningOnRegisters() {
        let model = LoginItemModel(service: service)

        model.isEnabled = true
        model.apply()

        #expect(service.registerCount == 1)
        #expect(model.isEnabled)
        #expect(!model.registrationFailed)
    }

    @Test func turningOffUnregisters() {
        service.status = .enabled
        let model = LoginItemModel(service: service)

        model.isEnabled = false
        model.apply()

        #expect(service.unregisterCount == 1)
        #expect(!model.isEnabled)
    }

    @Test func applyDoesNothingWhenAlreadyInSync() {
        let model = LoginItemModel(service: service)

        model.apply()

        #expect(service.registerCount == 0)
        #expect(service.unregisterCount == 0)
    }

    @Test func failureFlipsTheToggleBack() {
        service.fails = true
        let model = LoginItemModel(service: service)

        model.isEnabled = true
        model.apply()

        #expect(!model.isEnabled)
        #expect(model.registrationFailed)
    }

    @Test func needsApprovalCountsAsOnAndIsShown() {
        service.statusAfterRegister = .needsApproval
        let model = LoginItemModel(service: service)

        model.isEnabled = true
        model.apply()

        #expect(model.isEnabled)
        #expect(model.needsApproval)
    }

    @Test func refreshPicksUpAChangeMadeInSystemSettings() {
        let model = LoginItemModel(service: service)

        service.status = .enabled
        model.refresh()

        #expect(model.isEnabled)
    }
}
