import XCTest
@testable import NotchIsland

/// The habit rules: one tap, the seven days the card draws, and the streak.
final class HabitReducerTests: XCTestCase {

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return calendar
    }

    /// Noon, so stepping a day back and forth never lands on a clock change.
    private let today = Date(timeIntervalSince1970: 1_800_000_000)

    private func day(_ offset: Int) -> Date {
        calendar.date(byAdding: .day, value: offset, to: today) ?? today
    }

    private func habit(target: Int, days: [Int: Int] = [:]) -> HabitItem {
        var item = HabitItem(name: "القراءة", target: target, accent: "green")
        for (offset, count) in days {
            item.days[DayKey.key(for: day(offset), calendar: calendar)] = count
        }
        return item
    }

    // MARK: One tap

    func testTapCountsUpToTheTarget() {
        var item = habit(target: 3)

        HabitReducer.increment(&item, on: today, calendar: calendar)
        XCTAssertEqual(HabitReducer.count(item, on: today, calendar: calendar), 1)

        HabitReducer.increment(&item, on: today, calendar: calendar)
        HabitReducer.increment(&item, on: today, calendar: calendar)
        XCTAssertEqual(HabitReducer.count(item, on: today, calendar: calendar), 3)
        XCTAssertTrue(HabitReducer.isComplete(item, on: today, calendar: calendar))
    }

    func testTapPastTheTargetClearsTheDay() {
        var item = habit(target: 1)

        HabitReducer.increment(&item, on: today, calendar: calendar)
        XCTAssertEqual(HabitReducer.count(item, on: today, calendar: calendar), 1)

        HabitReducer.increment(&item, on: today, calendar: calendar)
        XCTAssertEqual(HabitReducer.count(item, on: today, calendar: calendar), 0, "one more tap undoes the day")
        XCTAssertFalse(HabitReducer.isComplete(item, on: today, calendar: calendar))
    }

    func testZeroTargetStillCounts() {
        // A hand-edited file could say target 0; that must not divide by zero or
        // make every tap a no-op.
        var item = habit(target: 0)
        XCTAssertEqual(item.effectiveTarget, 1)

        HabitReducer.increment(&item, on: today, calendar: calendar)
        XCTAssertEqual(HabitReducer.count(item, on: today, calendar: calendar), 1)
        XCTAssertTrue(HabitReducer.isComplete(item, on: today, calendar: calendar))
    }

    func testOldDaysArePruned() {
        var item = habit(target: 1, days: [-90: 5])

        HabitReducer.increment(&item, on: today, calendar: calendar)

        XCTAssertNil(item.days[DayKey.key(for: day(-90), calendar: calendar)],
                     "history beyond the kept window is dropped so the file stays small")
        XCTAssertEqual(HabitReducer.count(item, on: today, calendar: calendar), 1)
    }

    // MARK: Streak

    func testStreakCountsConsecutiveDaysIncludingToday() {
        let item = habit(target: 1, days: [0: 1, -1: 1, -2: 1])

        XCTAssertEqual(HabitReducer.streak(item, endingAt: today, calendar: calendar), 3)
    }

    func testStreakSurvivesADayThatIsNotFinishedYet() {
        // Today not done yet, the three days before it done: the streak is not
        // broken just because it is only 9am.
        let item = habit(target: 1, days: [-1: 1, -2: 1, -3: 1])

        XCTAssertEqual(HabitReducer.streak(item, endingAt: today, calendar: calendar), 3)
    }

    func testStreakStopsAtTheGap() {
        let item = habit(target: 1, days: [0: 1, -1: 1, -3: 1, -4: 1])

        XCTAssertEqual(HabitReducer.streak(item, endingAt: today, calendar: calendar), 2)
    }

    func testStreakOfNothingIsZero() {
        XCTAssertEqual(HabitReducer.streak(habit(target: 1), endingAt: today, calendar: calendar), 0)
    }

    func testPartialDayDoesNotCountAsComplete() {
        let item = habit(target: 3, days: [0: 2, -1: 3])

        XCTAssertFalse(HabitReducer.isComplete(item, on: today, calendar: calendar))
        XCTAssertEqual(HabitReducer.streak(item, endingAt: today, calendar: calendar), 1)
    }

    // MARK: The week the card draws

    func testWeekHasSevenDaysEndingToday() {
        let item = habit(target: 2, days: [0: 1, -1: 2, -6: 2, -7: 2])

        let values = HabitReducer.weekValues(item, endingAt: today, calendar: calendar)
        XCTAssertEqual(values.count, 7)
        XCTAssertEqual(values.last ?? 0, 0.5, accuracy: 0.0001, "today is the last bar")
        XCTAssertEqual(values[5], 1, "yesterday met the target")
        XCTAssertEqual(values[0], 1, "six days ago met the target")
        XCTAssertEqual(values[1], 0, "seven days ago is outside the week")

        let completions = HabitReducer.weekCompletions(item, endingAt: today, calendar: calendar)
        XCTAssertEqual(completions.count, 7)
        XCTAssertEqual(completions.last, false)
        XCTAssertEqual(completions[5], true)
    }

    func testSnapshotCarriesTheRealNumbers() {
        let item = habit(target: 2, days: [0: 2, -1: 2])

        let snapshot = HabitReducer.snapshot(item, at: today, calendar: calendar)

        XCTAssertEqual(snapshot.name, "القراءة")
        XCTAssertEqual(snapshot.done, 2)
        XCTAssertEqual(snapshot.target, 2)
        XCTAssertTrue(snapshot.isComplete)
        XCTAssertEqual(snapshot.streak, 2)
        XCTAssertEqual(snapshot.countText, "٢/٢")
        XCTAssertEqual(snapshot.weekValues.count, 7)
        XCTAssertEqual(snapshot.weekCompletions.count, 7)
    }

    // MARK: Day keys

    func testDayKeysAreOrderedAndPadded() {
        let keys = DayKey.keys(endingAt: today, count: 3, calendar: calendar)

        XCTAssertEqual(keys.count, 3)
        XCTAssertEqual(keys, keys.sorted(), "string order has to match day order")
        XCTAssertEqual(keys.last, DayKey.key(for: today, calendar: calendar))
        XCTAssertEqual(keys.last?.count, 10, "yyyy-mm-dd")
    }
}
