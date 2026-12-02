import SwiftUI

/// Setup › Welcome.
struct SetupWelcomeView: View {
    var body: some View {
        VStack(spacing: 16) {
            MascotView()
                .frame(width: 104, height: 104)

            Text("Welcome to KeyBrush")
                .font(.title.weight(.bold))

            Text("KeyBrush stops your keyboard, mouse and trackpad for a short time, so you can wipe them without pressing anything by accident.")
                .foregroundStyle(.secondary)
            HStack(spacing: 6) {
                Image(systemName: "globe")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                LanguagePicker()
                    .fixedSize()
            }
            .padding(.top, 6)
        }
    }
}
