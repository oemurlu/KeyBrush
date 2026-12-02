import SwiftUI

extension View {
    /// The app's main call-to-action style: Liquid Glass on macOS 26 and later,
    /// the classic bordered prominent button before that.
    @ViewBuilder
    func prominentButtonStyle() -> some View {
        if #available(macOS 26, *) {
            buttonStyle(.glassProminent)
        } else {
            buttonStyle(.borderedProminent)
        }
    }
}
