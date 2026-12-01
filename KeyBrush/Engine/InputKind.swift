import Foundation

/// A category of input event, as seen by the lock engine.
///
/// `nonisolated` because the engine classifies events on the event tap thread.
nonisolated enum InputKind: CaseIterable, Sendable {
    /// Letter, number, symbol and arrow keys.
    case key
    /// ⌘ ⌥ ⌃ ⇧, Caps Lock, Fn.
    case modifier
    /// Brightness, volume, media and other special keys.
    case mediaKey
    /// Pointer movement and drags.
    case pointerMove
    /// Mouse and trackpad button presses.
    case pointerButton
    /// Scroll wheel and two-finger scroll.
    case scroll
    /// Trackpad gestures: swipe, pinch, rotate, force touch.
    case gesture
    /// Anything the engine does not recognise.
    case other
}
