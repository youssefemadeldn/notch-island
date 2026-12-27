import SwiftUI

/// The island outline: square top corners so the panel sits flush against the
/// screen edge, rounded bottom corners only.
struct IslandShape: Shape {
    var bottomRadius: CGFloat = 18

    func path(in rect: CGRect) -> Path {
        let radius = min(bottomRadius, min(rect.width, rect.height) / 2)
        var path = Path()

        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - radius))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - radius, y: rect.maxY),
            control: CGPoint(x: rect.maxX, y: rect.maxY)
        )
        path.addLine(to: CGPoint(x: rect.minX + radius, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY - radius),
            control: CGPoint(x: rect.minX, y: rect.maxY)
        )
        path.closeSubpath()

        return path
    }
}

/// The panel surface, clipped to the island outline.
struct IslandBackground: View {
    var body: some View {
        let palette = Palette.island

        IslandShape(bottomRadius: 18)
            .fill(palette.panelFill)
            .overlay(
                IslandShape(bottomRadius: 18)
                    .stroke(palette.hairline, lineWidth: 1)
            )
    }
}
