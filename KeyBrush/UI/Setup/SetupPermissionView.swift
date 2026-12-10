import SwiftUI

/// Setup › Permission: why it is needed, live status, and the way to System Settings.
/// The page name and steps follow the macOS version (`PermissionPage`).
struct SetupPermissionView: View {
    let model: SetupViewModel
    @State private var isShowingHelp = false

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

            explanation
                .foregroundStyle(.secondary)

            Label(
                model.permission.isGranted ? "Allowed — thank you!" : "Not allowed yet",
                systemImage: model.permission.isGranted ? "checkmark.circle.fill" : "circle.dashed"
            )
            .foregroundStyle(model.permission.isGranted ? .green : .orange)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.background.secondary, in: .rect(cornerRadius: 10))

            if model.permission.isLimited {
                limitedHelp
            } else if !model.permission.isGranted {
                Button("Open System Settings", action: model.openSystemSettings)
                hint
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button("Not working?") {
                    isShowingHelp = true
                }
                .buttonStyle(.link)
                .font(.footnote)
                .popover(isPresented: $isShowingHelp, arrowEdge: .bottom) {
                    PermissionHelpView(page: model.permissionPage)
                }
            }
        }
        .onAppear(perform: model.permission.start)
        .onDisappear(perform: model.permission.stop)
    }

    @ViewBuilder private var explanation: some View {
        switch model.permissionPage {
        case .accessibility:
            Text("macOS calls this **Accessibility**. KeyBrush only uses it to stop keys and clicks during a clean. It reads nothing and sends nothing anywhere.")
        case .deviceControl:
            Text("macOS calls this **Device Control and Data Access**. KeyBrush only uses it to stop keys and clicks during a clean. It reads nothing and sends nothing anywhere.")
        case .protectionOverride:
            Text("macOS calls this **System & App Protection Override**. KeyBrush only uses it to stop keys and clicks during a clean. It reads nothing and sends nothing anywhere.")
        }
    }

    @ViewBuilder private var hint: some View {
        switch model.permissionPage {
        case .accessibility, .deviceControl:
            Text("Turn on KeyBrush in the list. This page updates by itself.")
        case .protectionOverride:
            Text("Click **+**, add KeyBrush and choose **Override System Protections**.")
        }
    }

    /// macOS 27.3: KeyBrush is in the list, but the grant needs a relaunch (or "Choose Apps" was picked).
    private var limitedHelp: some View {
        VStack(spacing: 10) {
            Text("Relaunch KeyBrush to use the new permission. Still not allowed after that? You may have picked **Choose Apps**: remove KeyBrush with **−**, add it again and pick **Override System Protections**.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            HStack {
                Button("Open System Settings", action: model.openSystemSettings)
                Button("Relaunch KeyBrush", action: model.relaunch)
                    .prominentButtonStyle()
            }
        }
    }
}
