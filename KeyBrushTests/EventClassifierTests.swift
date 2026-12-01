import CoreGraphics
import Testing
@testable import KeyBrush

struct EventClassifierTests {
    @Test func keyboardEvents() {
        #expect(EventClassifier.kind(type: CGEventType.keyDown.rawValue, subtype: 0) == .key)
        #expect(EventClassifier.kind(type: CGEventType.keyUp.rawValue, subtype: 0) == .key)
        #expect(EventClassifier.kind(type: CGEventType.flagsChanged.rawValue, subtype: 0) == .modifier)
    }

    @Test func systemDefinedEventsUseTheSubtype() {
        let type = EventClassifier.systemDefinedType
        #expect(EventClassifier.kind(type: type, subtype: 8) == .mediaKey)
        #expect(EventClassifier.kind(type: type, subtype: 7) == .pointerButton)
        #expect(EventClassifier.kind(type: type, subtype: 211) == .modifier)
        #expect(EventClassifier.kind(type: type, subtype: 42) == .other)
    }

    @Test func pointerEvents() {
        #expect(EventClassifier.kind(type: CGEventType.mouseMoved.rawValue, subtype: 0) == .pointerMove)
        #expect(EventClassifier.kind(type: CGEventType.leftMouseDragged.rawValue, subtype: 0) == .pointerMove)
        #expect(EventClassifier.kind(type: CGEventType.leftMouseDown.rawValue, subtype: 0) == .pointerButton)
        #expect(EventClassifier.kind(type: CGEventType.otherMouseUp.rawValue, subtype: 0) == .pointerButton)
        #expect(EventClassifier.kind(type: CGEventType.scrollWheel.rawValue, subtype: 0) == .scroll)
    }

    @Test(arguments: [18, 19, 20, 29, 30, 31, 32, 34, 37, 38] as [UInt32])
    func trackpadGestures(_ type: UInt32) {
        #expect(EventClassifier.kind(type: type, subtype: 0) == .gesture)
    }

    @Test func unknownTypesAreOther() {
        #expect(EventClassifier.kind(type: 0, subtype: 0) == .other)
        #expect(EventClassifier.kind(type: 99, subtype: 0) == .other)
    }

    @Test func buttonDirection() {
        #expect(EventClassifier.isPointerButtonDown(type: CGEventType.rightMouseDown.rawValue))
        #expect(!EventClassifier.isPointerButtonDown(type: CGEventType.rightMouseUp.rawValue))
        #expect(EventClassifier.isPointerButtonUp(type: CGEventType.leftMouseUp.rawValue))
        #expect(EventClassifier.isFlagsChanged(type: CGEventType.flagsChanged.rawValue))
    }
}
