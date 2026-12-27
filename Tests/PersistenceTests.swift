import XCTest
@testable import NotchIsland

/// The store: what the user creates has to be there after a relaunch, a missing
/// file has to be a first launch rather than a crash, and a damaged file has to
/// be kept rather than overwritten.
final class PersistenceTests: XCTestCase {

    private var directory: URL!
    private var fileURL: URL!

    override func setUpWithError() throws {
        try super.setUpWithError()
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("NotchIslandTests-\(UUID().uuidString)", isDirectory: true)
        fileURL = directory.appendingPathComponent("state.json", isDirectory: false)
    }

    override func tearDownWithError() throws {
        if let directory = directory {
            try? FileManager.default.removeItem(at: directory)
        }
        try super.tearDownWithError()
    }

    private func makeStore(now: Date = Date(timeIntervalSince1970: 1_800_000_000)) -> IslandStore {
        IslandStore(fileURL: fileURL, now: { now })
    }

    // MARK: First launch

    func testFirstLaunchSeedsTheHabitsAndNoTasks() {
        let store = makeStore()

        XCTAssertTrue(store.tasks.isEmpty)
        XCTAssertEqual(store.habits.count, SampleData.defaultHabits.count)
        XCTAssertEqual(store.habits.map { $0.name }, SampleData.defaultHabits.map { $0.name })
        XCTAssertTrue(store.habits.allSatisfy { $0.days.isEmpty }, "nothing is counted until it is tapped")
    }

    func testFirstLaunchWritesAFile() {
        _ = makeStore()
        XCTAssertTrue(FileManager.default.fileExists(atPath: fileURL.path))
    }

    // MARK: Round trip

    func testTasksAndHabitsSurviveARelaunch() throws {
        let first = makeStore()

        XCTAssertTrue(first.addTask("تصميم ريل NotchAR"))
        XCTAssertTrue(first.addTask("اقرأ ١٠ صفحات"))

        guard let firstTask = first.tasks.first else {
            XCTFail("the task was not added")
            return
        }
        first.toggleTask(firstTask.id)

        guard let habit = first.habits.first else {
            XCTFail("no seeded habit to count")
            return
        }
        first.incrementHabit(habit.id)
        first.incrementHabit(habit.id)

        // A second store on the same file is what a relaunch does.
        let second = makeStore()

        XCTAssertEqual(second.tasks.count, 2)
        XCTAssertEqual(second.tasks.map { $0.title }, ["تصميم ريل NotchAR", "اقرأ ١٠ صفحات"])
        XCTAssertEqual(second.tasks.first?.id, firstTask.id)
        XCTAssertEqual(second.tasks.first?.isDone, true)
        XCTAssertNotNil(second.tasks.first?.completedAt)
        XCTAssertNil(second.tasks.last?.completedAt)

        guard let reloaded = second.habits.first else {
            XCTFail("the habit did not come back")
            return
        }
        XCTAssertEqual(reloaded.id, habit.id)
        XCTAssertEqual(reloaded.name, habit.name)
        XCTAssertEqual(reloaded.target, habit.target)
        XCTAssertEqual(reloaded.days, first.habits.first?.days)
        XCTAssertEqual(reloaded.days.values.reduce(0, +), 2)
    }

    func testDeletingATaskSurvivesARelaunch() {
        let first = makeStore()
        first.addTask("الأولى")
        first.addTask("الثانية")

        guard let doomed = first.tasks.first?.id else {
            XCTFail("the task was not added")
            return
        }
        first.deleteTask(doomed)

        let second = makeStore()
        XCTAssertEqual(second.tasks.map { $0.title }, ["الثانية"])
    }

    func testEveryChangeIsOnDiskImmediately() throws {
        let store = makeStore()
        store.addTask("مهمة")

        let data = try Data(contentsOf: fileURL)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

        XCTAssertNotNil(json)
        XCTAssertEqual(json?["version"] as? Int, PersistedState.currentVersion)
        XCTAssertEqual((json?["tasks"] as? [[String: Any]])?.count, 1)
        XCTAssertEqual((json?["habits"] as? [[String: Any]])?.count, SampleData.defaultHabits.count)
    }

    // MARK: Damage

    func testADamagedFileIsKeptAndTheAppStillStarts() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("not json at all".utf8).write(to: fileURL)

        let store = makeStore()

        XCTAssertTrue(store.tasks.isEmpty)
        XCTAssertEqual(store.habits.count, SampleData.defaultHabits.count)

        let kept = fileURL
            .deletingPathExtension()
            .appendingPathExtension("unreadable.json")
        XCTAssertTrue(
            FileManager.default.fileExists(atPath: kept.path),
            "the unreadable file is moved aside, never silently deleted"
        )
    }

    func testAFileFromANewerVersionIsNotReadAsThisOne() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let future = """
        {"version": 99, "tasks": [], "habits": []}
        """
        try Data(future.utf8).write(to: fileURL)

        let store = makeStore()

        XCTAssertEqual(store.habits.count, SampleData.defaultHabits.count,
                       "the defaults are used instead of half-reading a newer file")
    }

    func testAnEmptyFileDoesNotCrash() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data().write(to: fileURL)

        let store = makeStore()

        XCTAssertTrue(store.tasks.isEmpty)
        XCTAssertFalse(store.habits.isEmpty)
    }

    func testSavingToAnUnwritableFolderDoesNotCrash() {
        // A directory that cannot be created: the store keeps working in memory.
        let blocked = URL(fileURLWithPath: "/dev/null/notch-island/state.json")
        let store = IslandStore(fileURL: blocked, now: { Date(timeIntervalSince1970: 1_800_000_000) })

        XCTAssertTrue(store.addTask("مهمة"))
        XCTAssertEqual(store.tasks.count, 1)
    }

    // MARK: Stats over the store

    func testTaskStatsComeFromTheStoredList() {
        let store = makeStore()
        store.addTask("الأولى")
        store.addTask("الثانية")

        guard let first = store.tasks.first?.id else {
            XCTFail("the task was not added")
            return
        }
        store.toggleTask(first)

        XCTAssertEqual(store.taskStats.done, 1)
        XCTAssertEqual(store.taskStats.total, 2)
        XCTAssertEqual(store.taskStats.progress, 0.5, accuracy: 0.0001)
    }

    func testHabitSnapshotsUseTheStoreCalendar() {
        let store = makeStore()
        guard let habit = store.habits.first else {
            XCTFail("no seeded habit")
            return
        }
        store.incrementHabit(habit.id)

        let snapshots = store.habitSnapshots()
        XCTAssertEqual(snapshots.count, store.habits.count)
        XCTAssertEqual(snapshots.first?.done, 1)
        XCTAssertEqual(snapshots.first?.weekValues.count, 7)
    }
}
