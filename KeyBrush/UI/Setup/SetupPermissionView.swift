import SwiftUI

/// Setup › Permission: why it is needed, live status, and the way to System Settings.
struct SetupPermissionView: View {
    let model: SetupViewModel

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.shield")
                .font(.system(size: 34))
                .foregroundStyle(Color.brandAccent)
                .frame(width: 72, height: 72)
                .background(Color.brandTile, in: .rect(cornerRadius: 20))
                .accessibilityHidden(true)

            Text("Allow KeyBrush to block input")
                .font(.title2.weight(.bold))

            Text("macOS calls this **Device Control and Data Access**. KeyBrush only uses it to stop keys and clicks during a clean. It reads nothing and sends nothing anywhere.")
                .foregroundStyle(.secondary)

            Label(
                model.permission.isGranted ? "Allowed — thank you!" : "Not allowed yet",
                systemImage: model.permission.isGranted ? "checkmark.circle.fill" : "circle.dashed"
            )
            .foregroundStyle(model.permission.isGranted ? .green : .orange)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.background.secondary, in: .rect(cornerRadius: 10))

            if !model.permission.isGranted {
                Button("Open System Settings", action: model.openSystemSettings)
                Text("Turn on KeyBrush in the list. This page updates by itself.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear(perform: model.permission.start)
        .onDisappear(perform: model.permission.stop)
    }
}
