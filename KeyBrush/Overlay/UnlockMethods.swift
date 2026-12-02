import Foundation

/// Which early-unlock methods the lock screen lists. Mirrors the Unlocking settings,
/// so a method the user turned off is not shown as an option.
struct UnlockMethods: Equatable, Sendable {
    var pointerHold: Bool
    var commandHold: Bool
    var touchID: Bool

    /// The default settings: both hold methods, no Touch ID.
    static let holdMethods = UnlockMethods(pointerHold: true, commandHold: true, touchID: false)

    /// At least one "hold for 3 seconds" method is on.
    var hasHoldMethod: Bool {
        pointerHold || commandHold
    }
}
