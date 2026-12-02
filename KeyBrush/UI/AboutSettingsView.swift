import SwiftUI

/// Settings › About: who made KeyBrush and where the source lives.
struct AboutSettingsView: View {
    private static let authorURL = URL(string: "https://github.com/oemurlu")!
    private static let issuesURL = URL(string: "https://github.com/oemurlu/KeyBrush/issues")!

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–"
    }

    var body: some View {
        VStack(spacing: 12) {
            MascotPlaceholder()
                .frame(width: 60, height: 60)
                .frame(width: 88, height: 88)
                .background(Color.brandTile, in: .rect(cornerRadius: 22))

            Text("KeyBrush")
                .font(.title2.weight(.bold))

            Text("Version \(version) · Free and open source (MIT)")
                .font(.callout)
                .foregroundStyle(.secondary)

            HStack(spacing: 4) {
                Text("Made by")
                Link("@oemurlu", destination: Self.authorURL)
            }

            HStack(spacing: 10) {
                Link("View on GitHub", destination: MainView.repositoryURL)
                Text("·").foregroundStyle(.secondary)
                Link("Report a problem", destination: Self.issuesURL)
            }
            .font(.callout)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }
}
