import SwiftUI

/// Circular progress for the unlock hold, with a lock icon that opens when the hold completes.
struct UnlockProgressRing: View {
    /// 0…1
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.15), lineWidth: 8)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(.white, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.05), value: progress)

            Image(systemName: progress >= 1 ? "lock.open.fill" : "lock.fill")
                .font(.system(size: 36, weight: .semibold))
                .foregroundStyle(.white)
                .contentTransition(.symbolEffect(.replace))
        }
        .frame(width: 120, height: 120)
        .accessibilityElement()
        .accessibilityLabel("Unlock progress")
        .accessibilityValue(Text(progress, format: .percent.precision(.fractionLength(0))))
    }
}

#Preview {
    HStack(spacing: 40) {
        UnlockProgressRing(progress: 0)
        UnlockProgressRing(progress: 0.6)
        UnlockProgressRing(progress: 1)
    }
    .padding(40)
    .background(.black)
}
