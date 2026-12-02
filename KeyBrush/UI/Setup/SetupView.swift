import SwiftUI

/// First-launch setup flow (approved design A), shown inside the main window.
struct SetupView: View {
    @State private var model: SetupViewModel
    @Environment(\.locale) private var locale

    init(model: SetupViewModel) {
        _model = State(initialValue: model)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Spacer()
                ForEach(1...model.stepCount, id: \.self) { number in
                    Circle()
                        .fill(number <= model.stepNumber ? Color.brandAccent : Color.secondary.opacity(0.3))
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .accessibilityElement()
            .accessibilityLabel("Step \(model.stepNumber) of \(model.stepCount)")

            Group {
                switch model.step {
                case .welcome: SetupWelcomeView()
                case .permission: SetupPermissionView(model: model)
                case .practice: SetupPracticeView(model: model)
                case .done: SetupDoneView()
                }
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 64)
            .frame(maxHeight: .infinity)

            Divider()

            HStack {
                if model.canGoBack {
                    Button("Back", action: model.back)
                }
                Spacer()
                Button(nextTitle, action: model.next)
                    .prominentButtonStyle()
                    .tint(.brandAccent)
                    .controlSize(.large)
                    .disabled(!model.canContinue)
                    .keyboardShortcut(.defaultAction)
                    // A new button for each title (step or language): on macOS 26 the glass
                    // highlight otherwise keeps the width of the previous title.
                    .id("\(model.step)-\(model.practiceCompleted)-\(locale.identifier)")
            }
            .padding(.horizontal, 24)
            .frame(height: 64)
        }
    }

    private var nextTitle: LocalizedStringKey {
        if model.isLastStep {
            model.step == .permission ? "Done" : "Start Using KeyBrush"
        } else if model.step == .practice && !model.practiceCompleted {
            "Skip"
        } else {
            "Continue"
        }
    }
}
