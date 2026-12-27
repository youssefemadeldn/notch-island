import Foundation

/// What the player card shows.
///
/// Still a fixed track: nothing reads Music or Spotify yet, so nothing here
/// pretends to. The transport buttons toggle a play state and that is all.
struct PlayerTrack {
    var title: String
    var artist: String
    var position: String
    var duration: String
    var progress: Double
}

/// The content a fresh install starts with.
enum SampleData {

    static let track = PlayerTrack(
        title: "سورة الفاتحة",
        artist: "مشاري راشد العفاسي",
        position: "0:42",
        duration: "1:23",
        progress: 0.35
    )

    /// The three habits the app opens with on a first launch, so the card has
    /// something real to count from day one. Everything about them is the
    /// user's from the first tap: the counts start empty and are only ever
    /// written by the counter.
    static let defaultHabits: [HabitItem] = [
        HabitItem(name: "القراءة", target: 6, accent: "green"),
        HabitItem(name: "رياضة", target: 3, accent: "blue"),
        HabitItem(name: "قيام الليل", target: 1, accent: "purple")
    ]
}
