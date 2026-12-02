import SwiftUI

/// Green "nice work" strip shown at the top of the main window after a clean (approved design A).
struct CleanBanner: View {
    let number: Int
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .accessibilityHidden(true)
            Text("\(Text(CleanMessage.headline(forClean: number)).bold()) \(CleanMessage.detail(forClean: number))")
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Dismiss", systemImage: "xmark", action: onDismiss)
                .labelStyle(.iconOnly)
                .buttonStyle(.plain)
        }
        .font(.callout)
        .foregroundStyle(Color.cleanBannerText)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.cleanBannerBackground, in: .rect(cornerRadius: 10))
    }
}
