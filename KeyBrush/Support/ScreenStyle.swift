import Foundation

/// How the lock screen covers the displays.
enum ScreenStyle: String, CaseIterable, Sendable {
    /// The desktop stays visible behind a dark layer.
    case dimmed
    /// The displays turn fully black, so dirt is easier to see.
    case black
}
