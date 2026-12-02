import SwiftUI

/// Content of each lock screen window (approved design B): a see-through dark blue tint
/// with a glass card holding the unlock ring, the unlock methods and the countdown.
struct LockScreenView: View {
    let session: LockSession
    let style: ScreenStyle
    var unlockMethods = UnlockMethods.holdMethods
    /// Inline Touch ID prompt; only the main display's lock screen has one.
    var touchIDPrompt: NSView?

    var body: some View {
        ZStack {
            background
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Text("Keyboard and mouse are locked")
                    .font(.title2.weight(.semibold))

                UnlockProgressRing(progress: session.unlockProgress)

                UnlockMethodList(methods: unlockMethods, touchIDPrompt: touchIDPrompt)

                Rectangle()
                    .fill(.white.opacity(0.16))
                    .frame(height: 1)

                AutoUnlockCountdown(session: session)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 44)
            .padding(.top, 40)
            .padding(.bottom, 34)
            .frame(width: 500)
            .background { cardBackground }
            .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(.white.opacity(style == .black ? 0.14 : 0.22)))
            .environment(\.colorScheme, .dark)

            VStack {
                Spacer()
                SecureInputWarning()
                    .padding(.bottom, 48)
            }
        }
    }

    /// Dimmed: blue tinted glass over the desktop. Black: a plain dark gray card,
    /// so nothing blue or blurred sits on the black screen.
    @ViewBuilder
    private var cardBackground: some View {
        let shape = RoundedRectangle(cornerRadius: 28)
        switch style {
        case .dimmed:
            shape.fill(Color.lockTint.opacity(0.45))
                .background(.ultraThinMaterial, in: shape)
        case .black:
            shape.fill(Color.white.opacity(0.07))
        }
    }

    /// Dimmed: see-through dark blue, the desktop stays visible. Black: fully black so dust is easy to see.
    @ViewBuilder
    private var background: some View {
        switch style {
        case .dimmed: Color.lockTint.opacity(0.55)
        case .black: Color.black
        }
    }
}

/// The early-unlock methods that are turned on. Nothing is listed when all are off:
/// the countdown below already says the lock ends on its own.
private struct UnlockMethodList: View {
    let methods: UnlockMethods
    let touchIDPrompt: NSView?

    var body: some View {
        if methods.hasHoldMethod || methods.touchID {
            VStack(spacing: 10) {
                if methods.hasHoldMethod {
                    Text("To unlock, hold for 3 seconds")
                        .foregroundStyle(.white.opacity(0.85))
                    HStack(spacing: 10) {
                        if methods.pointerHold {
                            UnlockChip(text: "Mouse button")
                        }
                        if methods.pointerHold && methods.commandHold {
                            Text("or")
                                .foregroundStyle(.white.opacity(0.8))
                        }
                        if methods.commandHold {
                            UnlockChip(text: "Left ⌘ + Right ⌘")
                        }
                    }
                }
                if methods.touchID {
                    HStack(spacing: 8) {
                        if let touchIDPrompt {
                            HostedView(view: touchIDPrompt)
                                .frame(width: 32, height: 32)
                        } else {
                            Image(systemName: "touchid")
                        }
                        Text(methods.hasHoldMethod ? "Or touch Touch ID" : "To unlock, touch Touch ID")
                    }
                    .foregroundStyle(.white.opacity(0.85))
                }
            }
        }
    }
}

/// One unlock method, drawn like a key.
private struct UnlockChip: View {
    let text: LocalizedStringKey

    var body: some View {
        Text(text)
            .font(.callout.weight(.medium))
            .padding(.horizontal, 14)
            .frame(height: 34)
            .background(.white.opacity(0.14), in: .rect(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(.white.opacity(0.22)))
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
                        .font(.system(size: 60, weight: .semibold).monospacedDigit())
                        .contentTransition(.numericText(countsDown: true))

                    CountdownBar(fraction: fraction)
                        .accessibilityHidden(true)

                    Text("Unlocks automatically")
                        .font(.callout)
                        .foregroundStyle(.white.opacity(0.8))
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
