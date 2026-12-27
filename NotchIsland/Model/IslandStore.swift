import Foundation
import Combine

/// The two collections the user creates, and the file they live in.
///
/// The file is a small JSON document in Application Support, written whole and
/// atomically after every change and read once at launch. There is no
/// UserDefaults here on purpose: a defaults domain is for settings, and a list
/// the user built deserves a file that can be read, copied and backed up.
///
/// Nothing in here can crash the app: a missing file seeds the first run, a
/// damaged file is moved aside instead of being deleted, and a failed write
/// leaves the previous file untouched.
final class IslandStore: ObservableObject {

    /// The task list, newest last.
    @Published private(set) var tasks: [TaskItem] = []
    /// The habits, in the order the card draws them.
    @Published private(set) var habits: [HabitItem] = []

    /// Where the JSON lives. Exposed so a test can point it at a temporary file.
    let fileURL: URL

    private let calendar: Calendar
    private let now: () -> Date

    init(
        fileURL: URL = IslandStore.defaultFileURL(),
        calendar: Calendar = IslandStore.defaultCalendar(),
        now: @escaping () -> Date = Date.init
    ) {
        self.fileURL = fileURL
        self.calendar = calendar
        self.now = now
        load()
    }

    // MARK: Where the file lives

    static func defaultCalendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }

    /// `~/Library/Application Support/NotchIsland/state.json`
    ///
    /// If Application Support cannot be found, the temporary directory is used
    /// so the app still runs; it just forgets between launches.
    static func defaultFileURL() -> URL {
        let base = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)
            .first ?? FileManager.default.temporaryDirectory

        return base
            .appendingPathComponent("NotchIsland", isDirectory: true)
            .appendingPathComponent("state.json", isDirectory: false)
    }

    // MARK: Loading

    /// Reads the file. Called once from `init`.
    func load() {
        guard let data = try? Data(contentsOf: fileURL) else {
            // No file yet: this is the first launch.
            seedFirstLaunch()
            return
        }

        guard let state = try? IslandStore.decoder.decode(PersistedState.self, from: data),
              state.version <= PersistedState.currentVersion else {
            // A file we cannot read is kept, not overwritten: it may be the only
            // copy of a list the user spent a week building.
            moveAsideUnreadableFile()
            seedFirstLaunch()
            return
        }

        tasks = state.tasks
        habits = state.habits
    }

    private func seedFirstLaunch() {
        tasks = []
        habits = SampleData.defaultHabits
        save()
    }

    private func moveAsideUnreadableFile() {
        let backup = fileURL
            .deletingPathExtension()
            .appendingPathExtension("unreadable.json")
        try? FileManager.default.removeItem(at: backup)
        try? FileManager.default.moveItem(at: fileURL, to: backup)
    }

    // MARK: Saving

    /// Writes the whole document. Atomic, so a crash mid-write leaves the old
    /// file in place rather than a truncated one.
    func save() {
        let state = PersistedState(
            version: PersistedState.currentVersion,
            tasks: tasks,
            habits: habits
        )

        guard let data = try? IslandStore.encoder.encode(state) else {
            NSLog("NotchIsland: could not encode the store, keeping the file as it is")
            return
        }

        let directory = fileURL.deletingLastPathComponent()
        if !FileManager.default.fileExists(atPath: directory.path) {
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }

        do {
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            NSLog("NotchIsland: could not write the store: \(error.localizedDescription)")
        }
    }

    // MARK: Tasks

    @discardableResult
    func addTask(_ title: String) -> Bool {
        var updated = tasks
        guard TaskReducer.add(title, to: &updated, now: now()) else { return false }
        tasks = updated
        save()
        return true
    }

    func toggleTask(_ id: UUID) {
        var updated = tasks
        TaskReducer.toggle(id, in: &updated, now: now())
        tasks = updated
        save()
    }

    func deleteTask(_ id: UUID) {
        var updated = tasks
        TaskReducer.delete(id, in: &updated)
        tasks = updated
        save()
    }

    var taskStats: TaskStats {
        TaskReducer.stats(tasks)
    }

    // MARK: Habits

    func incrementHabit(_ id: UUID) {
        guard let index = habits.firstIndex(where: { $0.id == id }) else { return }
        var updated = habits
        HabitReducer.increment(&updated[index], on: now(), calendar: calendar)
        habits = updated
        save()
    }

    /// The habits as the card draws them, for one moment in time.
    func habitSnapshots(at date: Date? = nil) -> [HabitSnapshot] {
        let moment = date ?? now()
        return habits.map { HabitReducer.snapshot($0, at: moment, calendar: calendar) }
    }

    // MARK: Coding

    private static var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }

    private static var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
