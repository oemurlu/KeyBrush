import LocalAuthentication
import Testing
@testable import KeyBrush

struct TouchIDUnlockTests {
    @Test(arguments: [LAError.Code.appCancel, .biometryNotAvailable, .biometryNotEnrolled, .biometryLockout, .passcodeNotSet])
    func stopsOnErrorsThatRetryingCannotFix(code: LAError.Code) {
        #expect(TouchIDUnlock.isFinal(code))
    }

    @Test(arguments: [LAError.Code.authenticationFailed, .userCancel, .systemCancel])
    func keepsWaitingAfterAFailedTry(code: LAError.Code) {
        #expect(!TouchIDUnlock.isFinal(code))
    }
}
