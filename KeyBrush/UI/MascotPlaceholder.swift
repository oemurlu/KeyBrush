import SwiftUI

/// Placeholder mascot: a keycap with brush-bristle hair. Replaced by real artwork in #23.
struct MascotPlaceholder: View {
    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 78
            context.scaleBy(x: scale, y: scale)
            let ink = GraphicsContext.Shading.color(.primary)

            var bristles = Path()
            for (x, top) in [(22.0, 12.0), (28, 8), (34, 6), (40, 6), (46, 7), (52, 10), (58, 14)] {
                bristles.move(to: CGPoint(x: x, y: 26))
                bristles.addLine(to: CGPoint(x: x, y: top))
            }
            context.stroke(bristles, with: .color(.brandAccent), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))

            let cap = Path(roundedRect: CGRect(x: 14, y: 24, width: 50, height: 40), cornerRadius: 11)
            context.fill(cap, with: .color(.brandKeycap))
            context.stroke(cap, with: ink, lineWidth: 3)

            context.fill(Path(ellipseIn: CGRect(x: 27.8, y: 38.8, width: 6.4, height: 6.4)), with: ink)
            context.fill(Path(ellipseIn: CGRect(x: 43.8, y: 38.8, width: 6.4, height: 6.4)), with: ink)

            var smile = Path()
            smile.move(to: CGPoint(x: 32, y: 51))
            smile.addQuadCurve(to: CGPoint(x: 46, y: 51), control: CGPoint(x: 39, y: 56))
            context.stroke(smile, with: ink, style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    MascotPlaceholder()
        .frame(width: 120, height: 120)
        .padding()
}
