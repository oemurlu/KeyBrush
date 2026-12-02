import SwiftUI

/// Setup › Welcome.
struct SetupWelcomeView: View {
    var body: some View {
        VStack(spacing: 16) {
            MascotPlaceholder()
                .frame(width: 70, height: 70)
                .frame(width: 104, height: 104)
                .background(Color.brandTile, in: .rect(cornerRadius: 26))

            Text("Welcome to KeyBrush")
                .font(.title.weight(.bold))

            Text("KeyBrush stops your keyboard, mouse and trackpad for a short time, so you can wipe them without pressing anything by accident.")
                .foregroundStyle(.secondary)
        }
    }
}
