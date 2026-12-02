import SwiftUI

/// The KeyBrush mascot as shown in the app icon: a smiling keycap with a brush tuft on a blue tile.
/// Drawn in a 100-point design space where the tile spans 10...90, so it scales to any square frame.
struct MascotView: View {
    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 80
            context.scaleBy(x: scale, y: scale)
            context.translateBy(x: -10, y: -10)

            drawTile(in: &context)

            // Same margin as the app icon artwork (86 % around the character's centre).
            context.translateBy(x: 50, y: 52)
            context.scaleBy(x: 0.86, y: 0.86)
            context.translateBy(x: -50, y: -52)

            drawBubbles(in: &context)
            drawTuft(in: &context)
            drawKeycap(in: &context)
            drawFace(in: &context)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }

    private static let ink = Color(red: 19 / 255, green: 35 / 255, blue: 63 / 255)
    private static let keycapTop: CGFloat = 34

    private func drawTile(in context: inout GraphicsContext) {
        let rect = CGRect(x: 10, y: 10, width: 80, height: 80)
        let tile = Path(roundedRect: rect, cornerRadius: 18, style: .continuous)
        context.fill(tile, with: .linearGradient(
            Gradient(colors: [Color(red: 91 / 255, green: 147 / 255, blue: 1), Color(red: 30 / 255, green: 79 / 255, blue: 216 / 255)]),
            startPoint: CGPoint(x: 50, y: 10),
            endPoint: CGPoint(x: 50, y: 90)
        ))
        context.fill(tile, with: .radialGradient(
            Gradient(colors: [.white.opacity(0.45), .white.opacity(0)]),
            center: CGPoint(x: 34, y: 22),
            startRadius: 0,
            endRadius: 70
        ))
    }

    private func drawBubbles(in context: inout GraphicsContext) {
        for (x, y, r, opacity) in [(74.0, 28.0, 5.0, 0.55), (25, 40, 3, 0.5), (80, 44, 2.2, 0.5), (73, 27, 1.4, 1)] {
            context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(.white.opacity(opacity)))
        }
    }

    private func drawTuft(in context: inout GraphicsContext) {
        let shading = GraphicsContext.Shading.linearGradient(
            Gradient(colors: [.white, Color(red: 169 / 255, green: 200 / 255, blue: 1)]),
            startPoint: CGPoint(x: 0, y: 21),
            endPoint: CGPoint(x: 0, y: 40)
        )
        for (x, top) in [(39.0, 27.0), (43.5, 23), (48, 21), (52.5, 21), (57, 23), (61.5, 27)] {
            let strand = CGRect(x: x - 1.9, y: top, width: 3.8, height: 40 - top)
            context.fill(Path(roundedRect: strand, cornerRadius: 1.9), with: shading)
        }
    }

    private func drawKeycap(in context: inout GraphicsContext) {
        let y = Self.keycapTop
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 2.2))
            layer.fill(Path(ellipseIn: CGRect(x: 28, y: y + 42.4, width: 44, height: 7.2)), with: .color(Self.ink.opacity(0.28)))
        }
        let base = Path(roundedRect: CGRect(x: 27, y: y, width: 46, height: 44), cornerRadius: 12, style: .continuous)
        context.fill(base, with: .color(Color(red: 185 / 255, green: 199 / 255, blue: 230 / 255)))
        let top = Path(roundedRect: CGRect(x: 29.5, y: y + 1, width: 41, height: 36), cornerRadius: 10, style: .continuous)
        context.fill(top, with: .linearGradient(
            Gradient(colors: [.white, Color(red: 233 / 255, green: 238 / 255, blue: 248 / 255)]),
            startPoint: CGPoint(x: 0, y: y + 1),
            endPoint: CGPoint(x: 0, y: y + 37)
        ))
        context.fill(Path(roundedRect: CGRect(x: 33, y: y + 3, width: 22, height: 3), cornerRadius: 1.5), with: .color(.white.opacity(0.55)))
    }

    private func drawFace(in context: inout GraphicsContext) {
        let y = Self.keycapTop + 18
        for x in [43.5, 56.5] {
            context.fill(Path(ellipseIn: CGRect(x: x - 2.5, y: y - 2.5, width: 5, height: 5)), with: .color(Self.ink))
        }
        let blush = Color(red: 1, green: 157 / 255, blue: 181 / 255).opacity(0.6)
        for x in [38.5, 61.5] {
            context.fill(Path(ellipseIn: CGRect(x: x - 3, y: y + 2.7, width: 6, height: 3.6)), with: .color(blush))
        }
        var smile = Path()
        smile.move(to: CGPoint(x: 46.5, y: y + 5))
        smile.addQuadCurve(to: CGPoint(x: 53.5, y: y + 5), control: CGPoint(x: 50, y: y + 8))
        context.stroke(smile, with: .color(Self.ink), style: StrokeStyle(lineWidth: 2, lineCap: .round))
    }
}

#Preview {
    MascotView()
        .frame(width: 128, height: 128)
        .padding()
}
