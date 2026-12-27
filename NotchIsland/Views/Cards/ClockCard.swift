import SwiftUI

/// الساعة: the live clock, the Gregorian date and the Hijri date.
///
/// The time ticks every second from `AppModel`; the two dates are recomputed
/// only when the calendar day changes.
struct ClockCard: View {
    @ObservedObject var model: AppModel
    var compact: Bool

    private var palette: Palette { Palette.island }

    var body: some View {
        CardShell(title: "الساعة", trailing: nil) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(model.clockTime)
                        .font(.system(size: compact ? 30 : 38, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(palette.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)

                    Text(model.clockMeridiem)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(palette.secondaryText)
                }

                Text(model.gregorianDate)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(palette.secondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Spacer(minLength: 0)

                Text(model.hijriDate)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(IslandAccent.green)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
    }
}
