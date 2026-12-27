import SwiftUI

/// المهام: today's tasks, the one running now highlighted.
struct TasksCard: View {
    var tasks: [TaskItem]
    var compact: Bool

    private var palette: Palette { Palette.island }

    var body: some View {
        CardShell(title: "المهام", trailing: "٢/٦") {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 10) {
                    ProgressRing(
                        progress: 0.33,
                        color: IslandAccent.pink,
                        size: compact ? 30 : 38,
                        lineWidth: compact ? 4 : 5
                    )

                    VStack(alignment: .leading, spacing: 2) {
                        Text("اليوم")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(palette.primaryText)

                        Text("٢ من ٦ خلصوا")
                            .font(.system(size: 9))
                            .foregroundStyle(palette.tertiaryText)
                    }

                    Spacer(minLength: 0)
                }

                ForEach(tasks) { task in
                    row(for: task)
                }

                Spacer(minLength: 0)
            }
        }
    }

    private func row(for task: TaskItem) -> some View {
        HStack(spacing: 6) {
            Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(task.isDone ? IslandAccent.green : palette.tertiaryText)

            Text(task.title)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(task.isNow ? IslandAccent.green : palette.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Spacer(minLength: 0)

            Text(task.window)
                .font(.system(size: 9))
                .foregroundStyle(palette.tertiaryText)
                .lineLimit(1)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(task.isNow ? IslandAccent.green.opacity(0.12) : Color.clear)
        )
    }
}
