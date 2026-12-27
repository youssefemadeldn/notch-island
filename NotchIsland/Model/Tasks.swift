import Foundation

/// One task on the card.
///
/// Stored as it looks: `isDone` and `completedAt` are the state, so the ring and
/// the count can be recomputed from the list at any time instead of being kept
/// in a second place that could drift.
struct TaskItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var createdAt: Date
    var isDone: Bool
    var completedAt: Date?

    init(
        id: UUID = UUID(),
        title: String,
        createdAt: Date = Date(),
        isDone: Bool = false,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.isDone = isDone
        self.completedAt = completedAt
    }
}

/// The only places the task list changes. Plain functions over the array, so the
/// rules can be tested without a window or a file.
enum TaskReducer {

    /// Trims the text and refuses an empty one, so the input field cannot add a
    /// blank row. Returns whether anything was added.
    @discardableResult
    static func add(_ title: String, to tasks: inout [TaskItem], now: Date = Date()) -> Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        tasks.append(TaskItem(title: trimmed, createdAt: now))
        return true
    }

    /// Ticks a task done or undone, and stamps or clears the completion time
    /// with it.
    static func toggle(_ id: UUID, in tasks: inout [TaskItem], now: Date = Date()) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        let done = !tasks[index].isDone
        tasks[index].isDone = done
        tasks[index].completedAt = done ? now : nil
    }

    static func delete(_ id: UUID, in tasks: inout [TaskItem]) {
        tasks.removeAll { $0.id == id }
    }

    static func stats(_ tasks: [TaskItem]) -> TaskStats {
        TaskStats(done: tasks.filter { $0.isDone }.count, total: tasks.count)
    }

    /// How many tasks were finished on each of the last `days` days, oldest
    /// first. Tasks deleted since are not counted, which is the honest answer
    /// for a list this size.
    static func completions(
        _ tasks: [TaskItem],
        endingAt date: Date,
        days: Int = 7,
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> [Int] {
        let keys = DayKey.keys(endingAt: date, count: days, calendar: calendar)
        var counts = Array(repeating: 0, count: keys.count)

        for task in tasks {
            guard let completedAt = task.completedAt else { continue }
            let key = DayKey.key(for: completedAt, calendar: calendar)
            if let index = keys.firstIndex(of: key) {
                counts[index] += 1
            }
        }
        return counts
    }
}

/// The two numbers the task card shows, both derived from the list itself.
struct TaskStats: Equatable {
    var done: Int
    var total: Int

    var progress: Double {
        total > 0 ? Double(done) / Double(total) : 0
    }

    var isEmpty: Bool { total == 0 }

    /// "٢ من ٦ خلصوا"
    var summary: String {
        "\(ArabicDateFormat.arabicDigits(done)) من \(ArabicDateFormat.arabicDigits(total)) خلصوا"
    }
}
