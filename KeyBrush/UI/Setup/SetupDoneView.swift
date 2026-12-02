import SwiftUI

/// Setup › You're ready.
struct SetupDoneView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.green)
                .frame(width: 72, height: 72)
                .background(.green.opacity(0.15), in: .circle)
                .accessibilityHidden(true)

            Text("You're ready")
                .font(.title2.weight(.bold))

            Text("Start a clean from this window or from the keyboard icon in the menu bar. A clean lasts 30 seconds; you can change that any time.")
                .foregroundStyle(.secondary)
        }
    }
}
