import CoreGraphics

/// Maps raw `CGEvent` data to an `InputKind` without AppKit.
///
/// `NSEvent(cgEvent:)` must not be used on the tap thread: for Caps Lock it calls into
/// HIToolbox, which asserts the main queue and crashes. So this reads raw values only.
nonisolated enum EventClassifier {
    /// `NSEvent.EventType.systemDefined`.
    static let systemDefinedType: UInt32 = 14

    /// Undocumented raw `CGEvent` fields, confirmed in the Phase 0 spike.
    static let subtypeField = CGEventField(rawValue: 99)!
    static let data1Field = CGEventField(rawValue: 149)!

    /// Device-dependent modifier bits in `CGEventFlags` (`NX_DEVICELCMDKEYMASK`, `NX_DEVICERCMDKEYMASK`).
    static let leftCommandMask: UInt64 = 0x08
    static let rightCommandMask: UInt64 = 0x10

    private static let mediaKeySubtype: Int64 = 8
    private static let auxMouseButtonSubtype: Int64 = 7
    private static let capsLockSubtype: Int64 = 211

    private static let keyTypes: Set<UInt32> = [10, 11]                 // keyDown, keyUp
    private static let modifierTypes: Set<UInt32> = [12]                // flagsChanged
    private static let pointerMoveTypes: Set<UInt32> = [5, 6, 7, 27, 23, 24] // moved, drags, tablet
    private static let buttonDownTypes: Set<UInt32> = [1, 3, 25]
    private static let buttonUpTypes: Set<UInt32> = [2, 4, 26]
    private static let scrollTypes: Set<UInt32> = [22]
    // rotate, begin/end gesture, gesture, magnify, swipe, smart magnify, pressure, direct touch, change mode
    private static let gestureTypes: Set<UInt32> = [18, 19, 20, 29, 30, 31, 32, 34, 37, 38]

    /// - Parameters:
    ///   - type: raw `CGEventType` value.
    ///   - subtype: value of `subtypeField`; only used for `systemDefined` events.
    static func kind(type: UInt32, subtype: Int64) -> InputKind {
        if keyTypes.contains(type) { return .key }
        if modifierTypes.contains(type) { return .modifier }
        if pointerMoveTypes.contains(type) { return .pointerMove }
        if buttonDownTypes.contains(type) || buttonUpTypes.contains(type) { return .pointerButton }
        if scrollTypes.contains(type) { return .scroll }
        if gestureTypes.contains(type) { return .gesture }
        if type == systemDefinedType {
            switch subtype {
            case mediaKeySubtype: return .mediaKey
            case auxMouseButtonSubtype: return .pointerButton
            case capsLockSubtype: return .modifier
            default: return .other
            }
        }
        return .other
    }

    static func isPointerButtonDown(type: UInt32) -> Bool {
        buttonDownTypes.contains(type)
    }

    static func isPointerButtonUp(type: UInt32) -> Bool {
        buttonUpTypes.contains(type)
    }

    static func isFlagsChanged(type: UInt32) -> Bool {
        modifierTypes.contains(type)
    }
}
