import SwiftUI

/// The resting state: a pill the width of the notch with the live clock in the
/// strip under it. The notch itself covers the top of the pill.
struct CollapsedView: View {
    @ObservedObject var model: AppModel

    private var palette: Palette { Palette.island }

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(IslandAccent.green)
                .frame(width: 5, height: 5)

            Spacer(minLength: 0)

            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(model.clockTime)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(palette.primaryText)
                    .lineLimit(1)

                Text(model.clockMeridiem)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(palette.secondaryText)
            }

            Spacer(minLength: 0)

            Text(model.hijriShortDate)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(palette.tertiaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 12)
        .frame(height: 30)
    }
}
