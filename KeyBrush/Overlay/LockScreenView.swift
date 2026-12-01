import SwiftUI

/// Content of each lock screen window.
struct LockScreenView: View {
    let session: LockSession
    let style: ScreenStyle

    var body: some View {
        ZStack {
            Color.black
                .opacity(style == .black ? 1 : 0.8)
                .ignoresSafeArea()

            VStack {
                Spacer()
                SecureInputWarning()
                    .padding(.bottom, 48)
            }
        }
    }
}

/// Shown while another app keeps secure input on.
private struct SecureInputWarning: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            if SecureInput.isEnabled {
                Label(
                    "Another app has secure input on. Key presses stay on this screen and do nothing.",
                    systemImage: "lock.shield"
                )
                .font(.callout)
                .foregroundStyle(.white.opacity(0.7))
            }
        }
    }
}

#Preview {
    LockScreenView(
        session: LockSession(inputBlocker: EventTap(), hotKeys: CGSSystemHotKeys(), presentation: KioskPresentation()),
        style: .dimmed
    )
    .frame(width: 800, height: 500)
}
