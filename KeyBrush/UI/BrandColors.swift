import AppKit
import SwiftUI

/// KeyBrush colors that adapt to light and dark mode (from the approved mockup A).
extension Color {
    static let brandAccent = Color(light: 0x2563EB, dark: 0x3B7BFF)
    static let brandTile = Color(light: 0xE6EDFB, dark: 0x22304D)
    static let brandKeycap = Color(light: 0xFFFFFF, dark: 0x2A2D35)

    /// "Nice work" banner after a clean.
    static let cleanBannerBackground = Color(light: 0xDDF3E4, dark: 0x1C3527)
    static let cleanBannerText = Color(light: 0x17602F, dark: 0x8FE3AE)

    /// Lock screen tint for the dimmed style: dark blue, see-through.
    static let lockTint = Color(red: 8 / 255, green: 22 / 255, blue: 56 / 255)

    private init(light: UInt32, dark: UInt32) {
        self.init(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            return NSColor(hex: isDark ? dark : light)
        })
    }
}

private extension NSColor {
    convenience init(hex: UInt32) {
        self.init(
            srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
