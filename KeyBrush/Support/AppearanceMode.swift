import Foundation

/// The app's light/dark appearance. `system` follows the Mac.
enum AppearanceMode: String, CaseIterable, Sendable {
    case system
    case light
    case dark
}
