import SwiftUI

/// الصلاة: the next prayer, the week's ring and the five prayers plus الضحى.
struct PrayerCard: View {
    var prayers: [PrayerTime]
    var nextPrayer: NextPrayer
    var compact: Bool

    private var palette: Palette { Palette.island }

    var body: some View {
        CardShell(title: "الصلاة", trailing: "الرواتب ٠/١٢") {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    ProgressRing(
                        progress: nextPrayer.weekProgress,
                        color: IslandAccent.green,
                        size: compact ? 32 : 40,
                        lineWidth: compact ? 4 : 5
                    )

                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(nextPrayer.name) بعد \(nextPrayer.remaining)")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(IslandAccent.green)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)

                        Text("الأسبوع %\(nextPrayer.weekPercent)")
                            .font(.system(size: 9))
                            .foregroundStyle(palette.tertiaryText)
                    }

                    Spacer(minLength: 0)
                }

                HStack(spacing: 4) {
                    ForEach(prayers) { prayer in
                        column(for: prayer)
                    }
                }

                Spacer(minLength: 0)

                if !compact {
                    HStack(spacing: 5) {
                        chip("ورد قرآن", filled: true)
                        chip("أذكار الصباح", filled: true)
                        chip("الضحى", filled: false)
                        Spacer(minLength: 0)
                    }
                }
            }
        }
    }

    private func column(for prayer: PrayerTime) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(prayer.isCompleted ? IslandAccent.green : Color.clear)

                Circle()
                    .stroke(prayer.isCompleted ? Color.clear : palette.hairline, lineWidth: 1)

                if prayer.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 7, weight: .bold))
                        .foregroundStyle(Color.black)
                }
            }
            .frame(width: 16, height: 16)

            Text(prayer.name)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(palette.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(prayer.time)
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(palette.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    private func chip(_ text: String, filled: Bool) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .medium))
            .foregroundStyle(filled ? palette.primaryText : palette.secondaryText)
            .lineLimit(1)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(
                Capsule()
                    .fill(filled ? palette.cardRaised : Color.clear)
            )
            .overlay(
                Capsule()
                    .stroke(filled ? Color.clear : palette.hairline, lineWidth: 1)
            )
    }
}
