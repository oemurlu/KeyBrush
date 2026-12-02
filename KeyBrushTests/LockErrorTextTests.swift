import Testing
@testable import KeyBrush

struct LockErrorTextTests {
    @Test(arguments: [
        LockSessionError.nothingToLock,
        .alreadyActive,
        .inputBlockingFailed(.tapCreationFailed),
    ])
    func everyErrorHasAMessage(_ error: LockSessionError) {
        #expect(!LockErrorText.message(for: error).isEmpty)
    }
}
