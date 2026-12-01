import Testing
@testable import KeyBrush

extension RealMacTests {
    /// Turns the real system hotkeys off and back on, and reads the mode back from the WindowServer.
    /// Hotkeys are off only for a few milliseconds.
    @Suite(.serialized)
    struct SystemHotKeysSelfTests {
        private let hotKeys = CGSSystemHotKeys()

        @Test func disablesAndRestoresHotKeys() {
            // nil would mean the WindowServer did not report the mode.
            #expect(hotKeys.areHotKeysDisabled() == false)

            #expect(hotKeys.setHotKeysDisabled(true))
            let disabled = hotKeys.areHotKeysDisabled()

            #expect(hotKeys.setHotKeysDisabled(false))
            let restored = hotKeys.areHotKeysDisabled()

            #expect(disabled == true)
            #expect(restored == false)
        }
    }
}
