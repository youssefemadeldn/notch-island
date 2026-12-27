import SwiftUI

/// One habit: a daily target, and the count reached on each day.
///
/// The days are stored by `DayKey` rather than as an array so a habit that was
/// not tapped for a week still shows a real zero for those days instead of
/// shifting the bars along.
struct HabitItem: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var target: Int
    /// Which accent the row uses: "green", "blue", "purple", "pink", "amber".
    var accent: String
    /// Counts per day, keyed by `DayKey.key`.
    var days: [String: Int]

    init(
        id: UUID = UUID(),
        name: String,
        target: Int,
        accent: String = "green",
        days: [String: Int] = [:]
    ) {
        self.id = id
        self.name = name
        self.target = target
        self.accent = accent
        self.days = days
    }

    var color: Color { IslandAccent.color(named: accent) }

    /// A target of zero would make every tap a divide by zero, so one is the
    /// floor everywhere the target is read.
    var effectiveTarget: Int { max(1, target) }
}

/// The habit rules: one tap, the week, and the streak.
enum HabitReducer {

    /// How many days of history are kept. Long enough for a streak to feel real,
    /// short enough that the JSON file stays small forever.
    static let historyDays = 60
    /// How many days the card draws.
    static let weekDays = 7

    /// One tap. Adds to today's count, and once the target is reached the next
    /// tap clears the day back to zero, so a miscount is one tap away from
    /// undone instead of needing a menu.
    static func increment(
        _ habit: inout HabitItem,
        on date: Date = Date(),
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) {
        let key = DayKey.key(for: date, calendar: calendar)
        let current = habit.days[key] ?? 0
        habit.days[key] = current >= habit.effectiveTarget ? 0 : current + 1
        prune(&habit, around: date, calendar: calendar)
    }

    static func count(_ habit: HabitItem, on date: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> Int {
        habit.days[DayKey.key(for: date, calendar: calendar)] ?? 0
    }

    static func isComplete(_ habit: HabitItem, on date: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> Bool {
        count(habit, on: date, calendar: calendar) >= habit.effectiveTarget
    }

    /// Consecutive complete days ending today. A day that is not finished yet
    /// does not break the streak, so it does not reset at midnight.
    static func streak(
        _ habit: HabitItem,
        endingAt date: Date = Date(),
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> Int {
        var length = 0

        for offset in 0..<historyDays {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: date) else { break }
            if isComplete(habit, on: day, calendar: calendar) {
                length += 1
            } else if offset == 0 {
                continue
            } else {
                break
            }
        }
        return length
    }

    /// The last seven days' progress, oldest first, each 0...1.
    static func weekValues(
        _ habit: HabitItem,
        endingAt date: Date = Date(),
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> [Double] {
        DayKey.keys(endingAt: date, count: weekDays, calendar: calendar).map { key in
            let done = habit.days[key] ?? 0
            return min(1, max(0, Double(done) / Double(habit.effectiveTarget)))
        }
    }

    /// The last seven days as finished-or-not, oldest first.
    static func weekCompletions(
        _ habit: HabitItem,
        endingAt date: Date = Date(),
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> [Bool] {
        DayKey.keys(endingAt: date, count: weekDays, calendar: calendar).map { key in
            (habit.days[key] ?? 0) >= habit.effectiveTarget
        }
    }

    static func snapshot(
        _ habit: HabitItem,
        at date: Date = Date(),
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> HabitSnapshot {
        HabitSnapshot(
            id: habit.id,
            name: habit.name,
            accent: habit.accent,
            done: count(habit, on: date, calendar: calendar),
            target: habit.effectiveTarget,
            isComplete: isComplete(habit, on: date, calendar: calendar),
            streak: streak(habit, endingAt: date, calendar: calendar),
            weekCompletions: weekCompletions(habit, endingAt: date, calendar: calendar),
            weekValues: weekValues(habit, endingAt: date, calendar: calendar)
        )
    }

    private static func prune(
        _ habit: inout HabitItem,
        around date: Date,
        calendar: Calendar
    ) {
        let keep = Set(DayKey.keys(endingAt: date, count: historyDays, calendar: calendar))
        habit.days = habit.days.filter { keep.contains($0.key) }
    }
}

/// Everything one habit row draws.
struct HabitSnapshot: Identifiable, Equatable {
    var id: UUID
    var name: String
    var accent: String
    var done: Int
    var target: Int
    var isComplete: Bool
    var streak: Int
    /// Last seven days, oldest first.
    var weekCompletions: [Bool]
    /// Last seven days as 0...1, oldest first.
    var weekValues: [Double]

    var color: Color { IslandAccent.color(named: accent) }

    /// "5/6"
    var countText: String {
        "\(ArabicDateFormat.arabicDigits(done))/\(ArabicDateFormat.arabicDigits(target))"
    }
}
