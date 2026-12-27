import SwiftUI

/// الصلاة: the next prayer and its countdown, the six times for today, and
/// which of them have already passed.
///
/// Every number here comes from `PrayerSnapshot`, which is built from the
/// astronomical calculation in `PrayerMath` for Cairo. No network, no key.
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

                HStack(spacing: 4) {
                    ForEach(snapshot.times) { time in
                        column(for: time)
                    }
                }

                Spacer(minLength: 0)

                if !compact {
                    footer
                }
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

            VStack(alignment: .leading, spacing: 2) {
                Text(nextLine)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(IslandAccent.green)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text(passedLine)
                    .font(.system(size: 9))
                    .foregroundStyle(palette.tertiaryText)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
    }

    private var nextLine: String {
        if snapshot.nextName.isEmpty { return "خلصت صلوات اليوم" }
        return "\(snapshot.nextName) بعد \(snapshot.remaining)"
    }

    private var passedLine: String {
        "\(ArabicDateFormat.arabicDigits(snapshot.passedCount)) من \(ArabicDateFormat.arabicDigits(snapshot.total))"
    }

    private var footer: some View {
        HStack(spacing: 4) {
            Image(systemName: "location.fill")
                .font(.system(size: 8, weight: .semibold))

            Text(place)
                .font(.system(size: 9, weight: .medium))

            Spacer(minLength: 0)

            Text("حساب فلكي")
                .font(.system(size: 9))
                .foregroundStyle(palette.tertiaryText)
        }
        .foregroundStyle(palette.secondaryText)
    }

    private func column(for time: PrayerTime) -> some View {
        VStack(spacing: 4) {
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
            .frame(width: 16, height: 16)

            Text(time.name)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(palette.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(time.time)
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(time.hasPassed ? palette.primaryText : palette.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }
}
