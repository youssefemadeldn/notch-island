import SwiftUI

/// A small ring, used for the prayer and task completion numbers.
struct ProgressRing: View {
    var progress: Double
    var color: Color
    var size: CGFloat = 34
    var lineWidth: CGFloat = 4

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.18), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: max(0.001, min(1, progress)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: size, height: size)
    }
}

/// Seven tiny bars, the weekly strip under each habit.
struct MiniBars: View {
    var values: [Double]
    var color: Color
    var height: CGFloat = 18

    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(values.indices, id: \.self) { index in
                Capsule()
                    .fill(color.opacity(0.25 + 0.75 * min(1, max(0, values[index]))))
                    .frame(height: max(2, height * min(1, max(0, values[index]))))
            }
        }
        .frame(height: height, alignment: .bottom)
    }
}
