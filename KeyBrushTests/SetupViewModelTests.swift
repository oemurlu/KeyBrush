import Testing
@testable import KeyBrush

@MainActor
struct SetupViewModelTests {
    private let permission = FakePermission()
    private let clock = TestClock()
    private let finished = FinishBox()

    final class FinishBox {
        var count = 0
    }

    private func makeModel(onlyPermission: Bool = false) -> SetupViewModel {
        let clock = clock
        let finished = finished
        return SetupViewModel(
            permission: PermissionMonitor(checker: permission),
            onlyPermission: onlyPermission,
            now: { clock.time },
            onFinish: { finished.count += 1 }
        )
    }

    @Test func walksThroughAllStepsAndFinishes() {
        let model = makeModel()
        #expect(model.step == .welcome)
        #expect(model.stepCount == 4)

        model.next()
        #expect(model.step == .permission)
        model.next()
        #expect(model.step == .practice)
        model.next()
        #expect(model.step == .done)
        #expect(model.isLastStep)
        model.next()

        #expect(finished.count == 1)
    }

    @Test func permissionStepBlocksUntilGranted() {
        permission.isGranted = false
        let model = makeModel()
        model.next()

        #expect(!model.canContinue)
        model.next()
        #expect(model.step == .permission)

        permission.isGranted = true
        model.permission.refresh()
        #expect(model.canContinue)
        model.next()
        #expect(model.step == .practice)
    }

    @Test func backGoesToThePreviousStepButNotFromDone() {
        let model = makeModel()
        #expect(!model.canGoBack)

        model.next()
        model.back()
        #expect(model.step == .welcome)

        model.next(); model.next(); model.next()
        #expect(model.step == .done)
        #expect(!model.canGoBack)
    }

    @Test func onlyPermissionShowsOneStep() {
        permission.isGranted = false
        let model = makeModel(onlyPermission: true)

        #expect(model.step == .permission)
        #expect(model.stepCount == 1)
        #expect(model.isLastStep)

        permission.isGranted = true
        model.permission.refresh()
        model.next()
        #expect(finished.count == 1)
    }

    @Test func holdingThePointerForThreeSecondsCompletesThePractice() {
        let model = makeModel()

        model.practicePointerDown()
        #expect(model.isPracticeHolding)
        clock.time += 1.5
        #expect(model.practiceProgress() == 0.5)

        clock.time += 1.5
        model.completePracticeIfHeldLongEnough()

        #expect(model.practiceCompleted)
        #expect(model.practiceProgress() == 1)
        #expect(!model.isPracticeHolding)
    }

    @Test func releasingEarlyDoesNotComplete() {
        let model = makeModel()

        model.practicePointerDown()
        clock.time += 2
        model.practicePointerUp()
        model.completePracticeIfHeldLongEnough()

        #expect(!model.practiceCompleted)
        #expect(model.practiceProgress() == 0)
    }

    @Test func bothCommandKeysCompleteThePractice() {
        let model = makeModel()

        model.practiceCommandKeys(left: true, right: true)
        clock.time += 3
        model.completePracticeIfHeldLongEnough()

        #expect(model.practiceCompleted)
    }

    @Test func relaunchGoesToTheApp() {
        var relaunches = 0
        let model = SetupViewModel(
            permission: PermissionMonitor(checker: permission),
            onRelaunch: { relaunches += 1 },
            onFinish: {}
        )

        model.relaunch()

        #expect(relaunches == 1)
    }
}
