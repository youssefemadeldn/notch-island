import SwiftUI

/// العادات: one tap on a habit counts it, and the dots, the bars and the streak
/// all come from what was actually counted.
struct HabitsCard: View {
    @ObservedObject var store: IslandStore
    var compact: Bool
    var onTap: (() -> Void)? = nil

    private var palette: Palette { Palette.island }

    private var snapshots: [HabitSnapshot] { store.habitSnapshots() }

    var body: some View {
        CardShell(title: "العادات", trailing: trailing, onTap: onTap) {
            VStack(alignment: .leading, spacing: 7) {
                ForEach(snapshots) { habit in
                    Button {
                        store.incrementHabit(habit.id)
                    } label: {
                        row(for: habit)
                    }
                    .buttonStyle(.plain)
                }

                Spacer(minLength: 0)
            }
        }
    }

    private var trailing: String {
        let complete = snapshots.filter { $0.isComplete }.count
        return "\(ArabicDateFormat.arabicDigits(complete))/\(ArabicDateFormat.arabicDigits(snapshots.count))"
    }

    private func row(for habit: HabitSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Circle()
                    .fill(habit.color)
                    .frame(width: 7, height: 7)

                Text(habit.name)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(palette.primaryText)
                    .lineLimit(1)

                if habit.streak > 0 {
                    HStack(spacing: 2) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 7))

                        Text(ArabicDateFormat.arabicDigits(habit.streak))
                            .font(.system(size: 8, weight: .semibold))
                    }
                    .foregroundStyle(IslandAccent.amber)
                }

                Spacer(minLength: 0)

                Text(habit.countText)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(habit.isComplete ? IslandAccent.green : palette.tertiaryText)
            }

            if !compact {
                HStack(alignment: .bottom, spacing: 8) {
                    DayDots(completions: habit.weekCompletions, color: habit.color)

                    MiniBars(values: habit.weekValues, color: habit.color, height: 14)

                    Spacer(minLength: 0)
                }
            }
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
    }
}
