import SwiftUI

/// الصلاة: the next prayer and its countdown, and the six times for today.
///
/// Every number comes from `PrayerSnapshot`, which is built from the
/// astronomical calculation in `PrayerMath`, pinned to Cairo's clock by
/// `PrayerPlace`. No network, no key.
///
/// This is the only card that takes the dashboard's leftover width, about 344pt
/// on hover and about 504pt when open. Six small columns floating in that read as
/// a sparse table, so each row is drawn as an equal cell that fills its share:
/// the cell is what makes the extra width deliberate instead of empty, and the
/// passed ones are tinted, which is easier to read across the row than a check
/// alone.
struct PrayerCard: View {
    var snapshot: PrayerSnapshot
    var place: String
    var compact: Bool
    var onTap: (() -> Void)? = nil

    private var palette: Palette { Palette.island }

    var body: some View {
        CardShell(title: "الصلاة", trailing: snapshot.passedSummary, onTap: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                header

                HStack(spacing: compact ? 4 : 6) {
                    ForEach(snapshot.times) { time in
                        cell(for: time)
                    }
                }

                Spacer(minLength: 0)
            }
        }
    }

    private var header: some View {
        HStack(spacing: 10) {
            ProgressRing(
                progress: snapshot.progress,
                color: IslandAccent.green,
                size: compact ? 32 : 40,
                lineWidth: compact ? 4 : 5
            )

            Text(nextLine)
                .font(.system(size: compact ? 11 : 13, weight: .semibold))
                .foregroundStyle(IslandAccent.green)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Spacer(minLength: 0)

            // The city the times belong to, at the far end of the header, so the
            // card never has a wide empty half and the label travels with the
            // numbers it explains.
            HStack(spacing: 3) {
                Image(systemName: "location.fill")
                    .font(.system(size: 8, weight: .semibold))

                Text(place)
                    .font(.system(size: 9, weight: .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(palette.tertiaryText)
        }
    }

    private var nextLine: String {
        if snapshot.nextName.isEmpty { return "خلصت صلوات اليوم" }
        return "\(snapshot.nextName) بعد \(snapshot.remaining)"
    }

    private func cell(for time: PrayerTime) -> some View {
        VStack(spacing: compact ? 4 : 5) {
            ZStack {
                Circle()
                    .fill(time.hasPassed ? IslandAccent.green : Color.clear)

                Circle()
                    .stroke(time.hasPassed ? Color.clear : palette.hairline, lineWidth: 1)

                if time.hasPassed {
                    Image(systemName: "checkmark")
                        .font(.system(size: 7, weight: .bold))
                        .foregroundStyle(Color.black)
                }
            }
            .frame(width: compact ? 16 : 18, height: compact ? 16 : 18)

            Text(time.name)
                .font(.system(size: compact ? 9 : 10, weight: .medium))
                .foregroundStyle(time.hasPassed ? IslandAccent.green : palette.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(time.time)
                .font(.system(size: compact ? 9 : 11, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(time.hasPassed ? palette.primaryText : palette.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, compact ? 5 : 7)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(time.hasPassed ? IslandAccent.green.opacity(0.10) : palette.cardFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(time.hasPassed ? Color.clear : palette.hairline, lineWidth: 1)
        )
    }
}
