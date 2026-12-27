import Foundation

/// Calendar days as strings, so a day can be a key in a dictionary that goes
/// straight into JSON.
///
/// Zero padded on purpose: "2026-12-27" sorts the same as the date does, which
/// is what makes a week of keys a plain array instead of a second date type.
enum DayKey {

    /// "2026-12-27" for the day this date falls on.
    static func key(
        for date: Date,
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let year = parts.year ?? 0
        let month = parts.month ?? 0
        let day = parts.day ?? 0
        return String(format: "%04d-%02d-%02d", year, month, day)
    }

    /// The keys for the last `count` days ending with the day of `date`, oldest
    /// first. Always returns exactly `count` keys unless the calendar cannot
    /// step back that far.
    static func keys(
        endingAt date: Date,
        count: Int,
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> [String] {
        guard count > 0 else { return [] }
        var keys: [String] = []
        for offset in stride(from: count - 1, through: 0, by: -1) {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: date) else { continue }
            keys.append(key(for: day, calendar: calendar))
        }
        return keys
    }
}
