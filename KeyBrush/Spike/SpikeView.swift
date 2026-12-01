// Phase 0 feasibility spike. Throwaway code.

import SwiftUI

struct SpikeView: View {
    @State private var model = SpikeViewModel()

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Form {
                Section("Tap") {
                    Picker("Mode", selection: $model.mode) {
                        ForEach(TapMode.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Picker("Location", selection: $model.location) {
                        ForEach(TapLocation.allCases) { Text($0.rawValue).tag($0) }
                    }
                    Toggle("Block keyboard (incl. media keys)", isOn: $model.blockKeyboard)
                    Toggle("Block mouse / trackpad", isOn: $model.blockPointer)
                    Stepper("Auto-unlock after \(Int(model.duration)) s",
                            value: $model.duration, in: 5...30, step: 5)
                }

                Section("System shortcuts") {
                    Toggle("Kiosk mode (presentationOptions)", isOn: $model.kioskMode)
                    Toggle("Disable system hotkeys (CGS, private)", isOn: $model.disableHotKeys)
                }

                Section("HID seize (IOKit)") {
                    Toggle("Seize keyboards", isOn: $model.seizeKeyboard)
                    Toggle("Seize mice / trackpads", isOn: $model.seizePointer)
                    ForEach(model.seizeResults) { result in
                        Text(result.line)
                            .font(.system(.caption, design: .monospaced))
                            .textSelection(.enabled)
                    }
                }

                Section {
                    Button(action: model.startTest) {
                        Text(buttonTitle).frame(maxWidth: .infinity)
                    }
                    .controlSize(.large)
                    .buttonStyle(.borderedProminent)
                    .disabled(model.phase != .idle)

                    if case .running(let since, let until) = model.phase {
                        Text(timerInterval: since...until, countsDown: true)
                            .font(.title.monospacedDigit())
                    }
                    if let error = model.lastError {
                        Text(error).foregroundStyle(.red)
                    }
                }

                Section("Permissions") {
                    statusRow("Accessibility", model.permissions.accessibility)
                    statusRow("Input Monitoring (listen)", model.permissions.listenEvents)
                    statusRow("Post events", model.permissions.postEvents)
                    statusRow("Secure input active", model.permissions.secureInput)
                    HStack {
                        Button("Ask Accessibility", action: model.requestAccessibility)
                        Button("Ask Input Monitoring", action: model.requestInputMonitoring)
                    }
                    HStack {
                        Button("Open Accessibility") { model.openSettings("Privacy_Accessibility") }
                        Button("Open Input Monitoring") { model.openSettings("Privacy_ListenEvent") }
                        Button("Refresh", action: model.refreshPermissions)
                    }
                }
            }
            .formStyle(.grouped)
            .frame(width: 420)

            Divider()

            VStack(alignment: .leading) {
                Text("Events (seen / blocked) · re-enabled: \(model.snapshot.reenableCount)")
                    .font(.headline)
                List(model.snapshot.counts.keys.sorted(), id: \.self) { type in
                    let entry = model.snapshot.counts[type]!
                    HStack {
                        Text(EventTapSpike.name(of: type))
                        Spacer()
                        Text("\(entry.seen) / \(entry.blocked)").monospacedDigit()
                    }
                }
                .frame(minHeight: 180)

                Text("Recent").font(.headline)
                List(Array(model.snapshot.recent.enumerated()), id: \.offset) { item in
                    Text(item.element).font(.system(.caption, design: .monospaced))
                }
            }
            .padding()
            .frame(minWidth: 360)
        }
        .frame(minHeight: 560)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            model.refreshPermissions()
        }
    }

    private var buttonTitle: String {
        switch model.phase {
        case .idle: "Test Lock"
        case .arming: "Starting…"
        case .running: "Locked"
        }
    }

    private func statusRow(_ title: String, _ value: Bool) -> some View {
        LabeledContent(title) {
            Image(systemName: value ? "checkmark.circle.fill" : "xmark.circle")
                .foregroundStyle(value ? .green : .secondary)
        }
    }
}

#Preview {
    SpikeView()
}
