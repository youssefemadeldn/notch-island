import SwiftUI

struct PlayerTrack {
    var title: String
    var artist: String
    var position: String
    var duration: String
    var progress: Double
}

struct PrayerTime: Identifiable {
    var name: String
    var time: String
    var isCompleted: Bool

    var id: String { name }
}

struct NextPrayer {
    var name: String
    var remaining: String
    var weekProgress: Double
    var weekPercent: Int
}

struct HabitItem: Identifiable {
    var name: String
    var done: Int
    var target: Int
    var color: Color
    var week: [Double]

    var id: String { name }
}

struct TaskItem: Identifiable {
    var title: String
    var window: String
    var isDone: Bool
    var isNow: Bool

    var id: String { title }
}

/// Static sample data for milestone 1.
///
/// The clock and the Hijri date are live; everything else here is the site's
/// demo data, so the shell can be judged on its layout before any of the real
/// sources (Music, prayer API, habits store, reminders) exist.
enum SampleData {

    static let track = PlayerTrack(
        title: "سورة الفاتحة",
        artist: "مشاري راشد العفاسي",
        position: "0:42",
        duration: "1:23",
        progress: 0.35
    )

    static let prayers: [PrayerTime] = [
        PrayerTime(name: "الفجر", time: "5:14", isCompleted: true),
        PrayerTime(name: "الضحى", time: "7:03", isCompleted: false),
        PrayerTime(name: "الظهر", time: "11:51", isCompleted: true),
        PrayerTime(name: "العصر", time: "2:36", isCompleted: true),
        PrayerTime(name: "المغرب", time: "4:55", isCompleted: true),
        PrayerTime(name: "العشاء", time: "6:19", isCompleted: false)
    ]

    static let nextPrayer = NextPrayer(
        name: "الفجر",
        remaining: "7 س 42 د",
        weekProgress: 0.75,
        weekPercent: 93
    )

    static let habits: [HabitItem] = [
        HabitItem(
            name: "القراءة",
            done: 5,
            target: 6,
            color: IslandAccent.green,
            week: [0.4, 0.6, 0.5, 0.8, 0.7, 0.3, 0.9]
        ),
        HabitItem(
            name: "رياضة",
            done: 1,
            target: 3,
            color: IslandAccent.blue,
            week: [0.2, 0.0, 0.6, 0.3, 0.0, 0.5, 0.1]
        ),
        HabitItem(
            name: "قيام الليل",
            done: 0,
            target: 1,
            color: IslandAccent.purple,
            week: [0.0, 0.0, 0.2, 0.0, 0.0, 0.1, 0.0]
        )
    ]

    static let tasks: [TaskItem] = [
        TaskItem(title: "تصميم ريل NotchAR", window: "9:30 – 10:30", isDone: true, isNow: false),
        TaskItem(title: "الجيم", window: "10:30 – 11:00", isDone: false, isNow: true),
        TaskItem(title: "اقرأ 10 صفحات", window: "11:00 – 11:30", isDone: false, isNow: false)
    ]

    static let completedPrayers = 4
    static let totalPrayers = 6
    static let completedTasks = 2
    static let totalTasks = 6
    static let completedHabits = 1
    static let totalHabits = 3
}
