import XCTest
@testable import NotchIsland

/// The task rules: what the input field, the circle and the x button do to the
/// list, and what the card's two numbers read afterwards.
final class TaskReducerTests: XCTestCase {

    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    func testAddingATaskTrimsIt() {
        var tasks: [TaskItem] = []

        let added = TaskReducer.add("  اقرأ ١٠ صفحات \n", to: &tasks, now: now)

        XCTAssertTrue(added)
        XCTAssertEqual(tasks.count, 1)
        XCTAssertEqual(tasks.first?.title, "اقرأ ١٠ صفحات")
        XCTAssertEqual(tasks.first?.createdAt, now)
        XCTAssertEqual(tasks.first?.isDone, false)
        XCTAssertNil(tasks.first?.completedAt)
    }

    func testAddingBlankDoesNothing() {
        var tasks: [TaskItem] = []

        XCTAssertFalse(TaskReducer.add("", to: &tasks, now: now))
        XCTAssertFalse(TaskReducer.add("   ", to: &tasks, now: now))
        XCTAssertFalse(TaskReducer.add("\n\t", to: &tasks, now: now))
        XCTAssertTrue(tasks.isEmpty)
    }

    func testNewTasksGoToTheEndOfTheList() {
        var tasks: [TaskItem] = []

        TaskReducer.add("الأولى", to: &tasks, now: now)
        TaskReducer.add("الثانية", to: &tasks, now: now.addingTimeInterval(60))

        XCTAssertEqual(tasks.map { $0.title }, ["الأولى", "الثانية"])
    }

    func testTogglingStampsAndClearsTheCompletionTime() {
        var tasks: [TaskItem] = []
        TaskReducer.add("الجيم", to: &tasks, now: now)
        let id = tasks[0].id

        TaskReducer.toggle(id, in: &tasks, now: now.addingTimeInterval(300))
        XCTAssertTrue(tasks[0].isDone)
        XCTAssertEqual(tasks[0].completedAt, now.addingTimeInterval(300))

        TaskReducer.toggle(id, in: &tasks, now: now.addingTimeInterval(600))
        XCTAssertFalse(tasks[0].isDone)
        XCTAssertNil(tasks[0].completedAt, "un-ticking a task must not leave a completion time behind")
    }

    func testTogglingAnUnknownIDChangesNothing() {
        var tasks: [TaskItem] = []
        TaskReducer.add("الجيم", to: &tasks, now: now)

        TaskReducer.toggle(UUID(), in: &tasks, now: now)

        XCTAssertEqual(tasks.count, 1)
        XCTAssertFalse(tasks[0].isDone)
    }

    func testDeletingRemovesOnlyThatTask() {
        var tasks: [TaskItem] = []
        TaskReducer.add("الأولى", to: &tasks, now: now)
        TaskReducer.add("الثانية", to: &tasks, now: now)
        TaskReducer.add("الثالثة", to: &tasks, now: now)

        let doomed = tasks[1].id
        TaskReducer.delete(doomed, in: &tasks)

        XCTAssertEqual(tasks.map { $0.title }, ["الأولى", "الثالثة"])
    }

    func testStatsFollowTheRealList() {
        var tasks: [TaskItem] = []
        XCTAssertEqual(TaskReducer.stats(tasks).done, 0)
        XCTAssertEqual(TaskReducer.stats(tasks).total, 0)
        XCTAssertEqual(TaskReducer.stats(tasks).progress, 0, accuracy: 0.0001)
        XCTAssertTrue(TaskReducer.stats(tasks).isEmpty)

        TaskReducer.add("الأولى", to: &tasks, now: now)
        TaskReducer.add("الثانية", to: &tasks, now: now)
        TaskReducer.add("الثالثة", to: &tasks, now: now)

        TaskReducer.toggle(tasks[0].id, in: &tasks, now: now)

        let stats = TaskReducer.stats(tasks)
        XCTAssertEqual(stats.done, 1)
        XCTAssertEqual(stats.total, 3)
        XCTAssertEqual(stats.progress, 1.0 / 3.0, accuracy: 0.0001)
        XCTAssertFalse(stats.isEmpty)
        XCTAssertEqual(stats.summary, "١ من ٣ خلصوا")
    }

    func testCompletionsCountTheLastSevenDays() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current

        var tasks: [TaskItem] = []
        TaskReducer.add("قديمة", to: &tasks, now: now)
        TaskReducer.add("اليوم", to: &tasks, now: now)

        TaskReducer.toggle(tasks[0].id, in: &tasks, now: now.addingTimeInterval(-8 * 24 * 3600))
        TaskReducer.toggle(tasks[1].id, in: &tasks, now: now)

        let counts = TaskReducer.completions(tasks, endingAt: now, days: 7, calendar: calendar)

        XCTAssertEqual(counts.count, 7)
        XCTAssertEqual(counts.last, 1, "today's completion is the last bar")
        XCTAssertEqual(counts.reduce(0, +), 1, "the one from eight days ago is outside the week")
    }
}
