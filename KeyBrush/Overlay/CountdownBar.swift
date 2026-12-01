import SwiftUI

/// Straight bar that shows the share of auto-unlock time left; same style as `UnlockProgressRing`.
struct CountdownBar: View {
    /// 1 = full time left, 0 = unlocking now.
    let fraction: Double

    var body: some View {
        Capsule()
            .fill(.white.opacity(0.15))
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(.white)
                        .frame(width: proxy.size.width * min(1, max(0, fraction)))
                        .animation(.linear(duration: 0.1), value: fraction)
                }
            }
            .frame(width: 320, height: 8)
    }
}

#Preview {
    VStack(spacing: 20) {
        CountdownBar(fraction: 1)
        CountdownBar(fraction: 0.5)
        CountdownBar(fraction: 0.1)
    }
    .padding(40)
    .background(.black)
}
