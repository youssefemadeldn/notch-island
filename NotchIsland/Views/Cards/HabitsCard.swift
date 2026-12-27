import SwiftUI

/// العادات: today's habits with their counters, and the week's bars when open.
struct HabitsCard: View {
    var habits: [HabitItem]
    var compact: Bool

    private var palette: Palette { Palette.island }

    var body: some View {
        CardShell(title: "العادات", trailing: "١/٣") {
            VStack(alignment: .leading, spacing: 7) {
                ForEach(habits) { habit in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(habit.color)
                                .frame(width: 7, height: 7)

                            Text(habit.name)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(palette.primaryText)
                                .lineLimit(1)

                            Spacer(minLength: 0)

                            Text("\(habit.done)/\(habit.target)")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(palette.tertiaryText)
                        }

                        if !compact {
                            MiniBars(values: habit.week, color: habit.color, height: 14)
                        }
                    }
                }

                Spacer(minLength: 0)
            }
        }
    }
}
