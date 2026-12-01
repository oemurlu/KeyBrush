import Testing
@testable import KeyBrush

extension RealMacTests {
    @MainActor
    struct CursorControlTests {
        @Test func hideAndShowAreBalanced() {
            let cursor = CursorControl()

            cursor.hide()
            cursor.hide()
            #expect(cursor.isHidden)

            cursor.show()
            cursor.show()
            #expect(!cursor.isHidden)
        }
    }
}
