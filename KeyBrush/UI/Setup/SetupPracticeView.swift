import SwiftUI

/// Setup › Try the unlock: hold the circle, or hold Left ⌘ + Right ⌘, for 3 seconds.
struct SetupPracticeView: View {
    let model: SetupViewModel
    @State private var commandKeys = CommandKeyMonitor()

    var body: some View {
        VStack(spacing: 16) {
            Text("Try the unlock")
                .font(.title2.weight(.bold))

            Text("During a clean, hold the mouse button — or Left ⌘ + Right ⌘ — for 3 seconds. Try it on the circle.")
                .foregroundStyle(.secondary)

            TimelineView(.animation(minimumInterval: 0.05, paused: !model.isPracticeHolding)) { _ in
                let progress = model.practiceProgress()
                UnlockProgressRing(progress: progress, color: .brandAccent)
                    .contentShape(.circle)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { _ in if !model.isPracticeHolding { model.practicePointerDown() } }
                            .onEnded { _ in model.practicePointerUp() }
                    )
                    .onChange(of: progress >= 1) { _, reached in
                        if reached { model.completePracticeIfHeldLongEnough() }
                    }
                    .accessibilityAddTraits(.isButton)
                    .accessibilityHint("Press and hold for 3 seconds")
            }

            Text(model.practiceCompleted ? "Unlocked! That is all there is to it." : "This is only a practice — nothing is locked yet.")
                .font(.footnote)
                .foregroundStyle(model.practiceCompleted ? .green : .secondary)
        }
        .onAppear {
            commandKeys.start { left, right in
                model.practiceCommandKeys(left: left, right: right)
            }
        }
        .onDisappear(perform: commandKeys.stop)
    }
}
