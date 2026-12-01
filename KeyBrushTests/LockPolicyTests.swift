import Testing
@testable import KeyBrush

struct LockPolicyTests {
    @Test(arguments: InputKind.allCases)
    func fullPolicyBlocksEverything(_ kind: InputKind) {
        #expect(LockPolicy.full.blocks(kind))
    }

    @Test func keyboardOnlyLetsThePointerThrough() {
        let policy = LockPolicy(lockKeyboard: true, lockPointer: false, lockTouchBar: false)

        #expect(policy.blocks(.key))
        #expect(policy.blocks(.modifier))
        #expect(policy.blocks(.mediaKey))
        #expect(!policy.blocks(.pointerMove))
        #expect(!policy.blocks(.pointerButton))
        #expect(!policy.blocks(.scroll))
        #expect(!policy.blocks(.gesture))
        #expect(policy.blocks(.other))
        #expect(policy.needsSystemHotKeysOff)
    }

    @Test func pointerOnlyLetsTheKeyboardThrough() {
        let policy = LockPolicy(lockKeyboard: false, lockPointer: true, lockTouchBar: false)

        #expect(!policy.blocks(.key))
        #expect(!policy.blocks(.modifier))
        #expect(!policy.blocks(.mediaKey))
        #expect(policy.blocks(.pointerMove))
        #expect(policy.blocks(.gesture))
        #expect(!policy.needsSystemHotKeysOff)
    }

    @Test func emptyPolicyBlocksNothing() {
        let policy = LockPolicy(lockKeyboard: false, lockPointer: false, lockTouchBar: false)

        #expect(!policy.isLockingAnything)
        for kind in InputKind.allCases {
            #expect(!policy.blocks(kind))
        }
    }

    @Test func touchBarAloneStillCountsAsALock() {
        let policy = LockPolicy(lockKeyboard: false, lockPointer: false, lockTouchBar: true)

        #expect(policy.isLockingAnything)
        #expect(!policy.blocks(.key))
    }
}
