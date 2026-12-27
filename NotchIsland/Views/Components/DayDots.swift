import SwiftUI

/// Seven dots: which of the last seven days this habit was finished on, oldest
/// first. In a right-to-left environment the oldest sits on the right, so the
/// week reads in the same direction as the text.
struct DayDots: View {
    var completions: [Bool]
    var color: Color

    var body: some View {
        HStack(spacing: 3) {
            ForEach(completions.indices, id: \.self) { index in
                Circle()
                    .fill(completions[index] ? color : color.opacity(0.18))
                    .frame(width: 5, height: 5)
            }
        }
    }
}
