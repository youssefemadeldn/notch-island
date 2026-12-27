import Foundation

/// What the JSON file on disk holds.
///
/// One flat snapshot of the two collections, with a version so a file written by
/// a later build is not read as if it were this one.
struct PersistedState: Codable, Equatable {

    static let currentVersion = 1

    var version: Int
    var tasks: [TaskItem]
    var habits: [HabitItem]

    init(
        version: Int = PersistedState.currentVersion,
        tasks: [TaskItem] = [],
        habits: [HabitItem] = []
    ) {
        self.version = version
        self.tasks = tasks
        self.habits = habits
    }
}
