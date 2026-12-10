import SwiftUI

/// "Not working?" help for the permission step: how to add KeyBrush to the list by hand.
/// Needed when macOS does not open the right page by itself (for example when KeyBrush
/// was already in the list from an earlier install, or a macOS update moved the page).
/// The steps follow the macOS version, since each one names and shows the page differently.
struct PermissionHelpView: View {
    /// The Privacy & Security page itself, which every macOS version can open.
    private static let privacyURL = URL(string: "x-apple.systempreferences:com.apple.preference.security")

    let page: PermissionPage
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Add KeyBrush by hand")
                .font(.headline)

            VStack(alignment: .leading, spacing: 6) {
                Text("1. Open **Privacy & Security** in System Settings.")
                steps
            }
            .fixedSize(horizontal: false, vertical: true)

            trustNote

            if let url = Self.privacyURL {
                Button("Open Privacy & Security") {
                    openURL(url)
                }
            }
        }
        .padding(16)
        .frame(width: 340, alignment: .leading)
    }

    /// People may hesitate to allow this; say plainly what KeyBrush does with it.
    private var trustNote: some View {
        VStack(alignment: .leading, spacing: 6) {
            if page == .protectionOverride {
                Text("**Why the warnings?** macOS shows them for every app in this list. KeyBrush only uses this permission to stop keys and clicks while you clean. It reads nothing, saves nothing and sends nothing anywhere.")
            }
            Text("KeyBrush is open source, so anyone can check its code.")
            Link("View the source code", destination: MainView.repositoryURL)
        }
        .font(.callout)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var steps: some View {
        switch page {
        case .accessibility, .deviceControl:
            if page == .accessibility {
                Text("2. Click **Accessibility**.")
            } else {
                Text("2. Click **Device Control and Data Access**.")
            }
            Text("3. Click **+**, choose **KeyBrush** in Applications, and turn it on.")
            Text("If KeyBrush is already in the list, remove it with **−** and add it again.")
                .foregroundStyle(.secondary)
        case .protectionOverride:
            Text("2. Click **System & App Protection Override**.")
            Text("3. Click **+** and choose **KeyBrush** in Applications.")
            Text("4. Click **Override System Protections**, not Choose Apps. macOS then shows five warnings: click each red **OK**, then **Allow System & App Protection Override**.")
            Text("5. Relaunch KeyBrush.")
            Text("If you picked Choose Apps, remove KeyBrush with **−** and add it again.")
                .foregroundStyle(.secondary)
        }
    }
}
