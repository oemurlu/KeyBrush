import SwiftUI

/// Content of each lock screen window: unlock hint, progress ring and optional countdown.
struct LockScreenView: View {
    let session: LockSession
    let style: ScreenStyle

    var body: some View {
        ZStack {
            Color.black
                .opacity(style == .black ? 1 : 0.8)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                Text("Keyboard and mouse are locked")
                    .font(.title.weight(.semibold))

                UnlockProgressRing(progress: session.unlockProgress)

                VStack(spacing: 8) {
                    Text("To unlock, hold for 3 seconds:")
                    Text("the mouse or trackpad button  •  Left ⌘ + Right ⌘")
                        .fontWeight(.medium)
                }
                .font(.title3)
                .multilineTextAlignment(.center)

                AutoUnlockCountdown(session: session)
            }
            .foregroundStyle(.white)

            VStack {
                Spacer()
                SecureInputWarning()
                    .padding(.bottom, 48)
            }
        }
    }
}

/// Large time left until auto-unlock, with a straight bar that runs down to zero.
private struct AutoUnlockCountdown: View {
    let session: LockSession

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.1)) { _ in
            if let remaining = session.remainingTime(), let fraction = session.remainingFraction() {
                VStack(spacing: 10) {
                    Text(CountdownText.string(for: remaining))
                        .font(.system(size: 56, weight: .semibold, design: .rounded).monospacedDigit())
                        .contentTransition(.numericText(countsDown: true))

                    CountdownBar(fraction: fraction)
                        .accessibilityHidden(true)

                    Text("Unlocks automatically")
                        .font(.callout)
                        .foregroundStyle(.white.opacity(0.6))
                }
                .accessibilityElement(children: .combine)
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
    .frame(width: 900, height: 560)
}
