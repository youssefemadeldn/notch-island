import SwiftUI

/// المهام: today's list, with the count and the ring taken straight from it.
///
/// The input field only appears once the panel is open, because that is the only
/// state where the panel takes the keyboard: a field you can see but cannot type
/// into would be worse than no field. On hover the card offers a button that
/// opens the panel instead.
struct TasksCard: View {
    @ObservedObject var store: IslandStore
    var compact: Bool
    var onRequestExpand: () -> Void
    var onTap: (() -> Void)? = nil

    @State private var draft: String = ""

    private var palette: Palette { Palette.island }
    private var stats: TaskStats { store.taskStats }

    var body: some View {
        CardShell(title: "المهام", trailing: trailing, onTap: onTap) {
            VStack(alignment: .leading, spacing: 7) {
                header
                inputRow
                list

                Spacer(minLength: 0)
            }
        }
    }

    private var trailing: String {
        "\(ArabicDateFormat.arabicDigits(stats.done))/\(ArabicDateFormat.arabicDigits(stats.total))"
    }

    private var header: some View {
        HStack(spacing: 10) {
            ProgressRing(
                progress: stats.progress,
                color: IslandAccent.pink,
                size: compact ? 30 : 38,
                lineWidth: compact ? 4 : 5
            )

            VStack(alignment: .leading, spacing: 2) {
                Text("اليوم")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(palette.primaryText)

                Text(stats.isEmpty ? "لا مهام بعد" : stats.summary)
                    .font(.system(size: 9))
                    .foregroundStyle(palette.tertiaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }

            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var inputRow: some View {
        if compact {
            Button(action: onRequestExpand) {
                HStack(spacing: 4) {
                    Image(systemName: "plus")
                        .font(.system(size: 9, weight: .bold))

                    Text("إضافة مهمة")
                        .font(.system(size: 10, weight: .medium))

                    Spacer(minLength: 0)
                }
                .foregroundStyle(palette.secondaryText)
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(palette.cardRaised)
                )
            }
            .buttonStyle(.plain)
        } else {
            HStack(spacing: 5) {
                TextField("مهمة جديدة", text: $draft)
                    .textFieldStyle(.plain)
                    .font(.system(size: 10))
                    .foregroundStyle(palette.primaryText)
                    .onSubmit(commit)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(palette.cardRaised)
                    )

                Button(action: commit) {
                    Image(systemName: "plus")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(canCommit ? IslandAccent.green : palette.tertiaryText)
                        .frame(width: 20, height: 20)
                        .background(
                            Circle().fill(palette.cardRaised)
                        )
                }
                .buttonStyle(.plain)
                .disabled(!canCommit)
            }
        }
    }

    private var canCommit: Bool {
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func commit() {
        let text = draft
        draft = ""
        store.addTask(text)
    }

    @ViewBuilder
    private var list: some View {
        if compact {
            VStack(alignment: .leading, spacing: 3) {
                ForEach(store.tasks.prefix(2)) { task in
                    row(for: task)
                }

                if store.tasks.count > 2 {
                    Text("+\(ArabicDateFormat.arabicDigits(store.tasks.count - 2))")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(palette.tertiaryText)
                        .padding(.horizontal, 6)
                }
            }
        } else {
            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 3) {
                    ForEach(store.tasks) { task in
                        row(for: task)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 96)
        }
    }

    private func row(for task: TaskItem) -> some View {
        HStack(spacing: 6) {
            Button {
                store.toggleTask(task.id)
            } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(task.isDone ? IslandAccent.green : palette.tertiaryText)
            }
            .buttonStyle(.plain)

            Text(task.title)
                // strikethrough first: it is a Text method, and the modifiers
                // after it can hand back a plain View.
                .strikethrough(task.isDone, pattern: .solid, color: palette.tertiaryText)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(task.isDone ? palette.tertiaryText : palette.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Spacer(minLength: 0)

            if !compact {
                Button {
                    store.deleteTask(task.id)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(palette.tertiaryText)
                        .frame(width: 16, height: 16)
                }
                .buttonStyle(.plain)
                .help("حذف")
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(task.isDone ? Color.clear : palette.cardFill)
        )
    }
}
