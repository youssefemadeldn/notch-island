import Foundation

/// The six rows on the prayer card, in the order they happen.
enum Prayer: String, CaseIterable, Codable, Hashable {
    case fajr
    case sunrise
    case dhuhr
    case asr
    case maghrib
    case isha

    /// الضحى is the mid-morning prayer that follows sunrise, which is the name
    /// the card uses. Its moment is sunrise plus `PrayerDuha`, not the sunrise
    /// itself: see `PrayerSchedule.rows()`.
    var arabicName: String {
        switch self {
        case .fajr: return "الفجر"
        case .sunrise: return "الضحى"
        case .dhuhr: return "الظهر"
        case .asr: return "العصر"
        case .maghrib: return "المغرب"
        case .isha: return "العشاء"
        }
    }
}

/// The extra minutes after sunrise that begin صلاة الضحى in Egypt.
///
/// Dar al-Ifta al-Misriyya, in a fatwa of 25 December 2023 on the start and end of
/// الضحى in Egypt, puts its start at about 25 minutes after sunrise and about 4
/// minutes before Dhuhr. The fatwa attributes the 25 minutes to the Egyptian
/// General Authority for Survey, which is the same authority whose Fajr and Isha
/// angles this calculation uses: a spear's length is about 5° of solar altitude at
/// Egypt's latitudes, at roughly 4 minutes a degree, plus a margin.
///
///   https://www.dar-alifta.org/ar/fatwa/details/19998
enum PrayerDuha {
    static let minutesAfterSunrise = 25

    static var offset: TimeInterval {
        TimeInterval(minutesAfterSunrise) * 60
    }
}

/// One prayer and the moment it falls on.
struct PrayerEntry: Equatable {
    var prayer: Prayer
    var date: Date
}

/// A full day of prayer times for one place.
struct PrayerSchedule: Equatable {

    /// Local midnight of the day this was calculated for, in the place's zone.
    var day: Date
    /// The six astronomical times, in order. Sunrise here is the real sunrise.
    var entries: [PrayerEntry]

    /// The astronomical moment of one time.
    func date(for prayer: Prayer) -> Date? {
        entries.first { $0.prayer == prayer }?.date
    }

    /// The six rows the card draws.
    ///
    /// The sunrise row carries the moment الضحى begins, which is a spear's length
    /// after sunrise, not sunrise itself. The offset is applied here, once, so the
    /// row, the passed marks and the countdown all agree. The astronomical sunrise
    /// stays untouched in `entries`.
    func rows(duhaOffset: TimeInterval = PrayerDuha.offset) -> [PrayerEntry] {
        entries.map { entry in
            guard entry.prayer == .sunrise else { return entry }
            return PrayerEntry(prayer: .sunrise, date: entry.date.addingTimeInterval(duhaOffset))
        }
    }

    /// The first row still to come today, or nil once Isha has passed.
    func next(after now: Date) -> PrayerEntry? {
        rows().first { $0.date > now }
    }

    /// Calculates a day. Nil when the place or the date cannot produce all six
    /// times, so the caller keeps the last good schedule instead of drawing a
    /// half-filled card.
    static func make(
        day: Date,
        coordinates: PrayerMath.Coordinates = .cairo,
        parameters: PrayerMath.Parameters = .egyptianGeneralAuthority,
        timeZone: TimeZone = .current,
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> PrayerSchedule? {
        var calendar = calendar
        calendar.timeZone = timeZone

        guard let midnight = calendar.dateInterval(of: .day, for: day)?.start else { return nil }
        let parts = calendar.dateComponents([.year, .month, .day], from: midnight)
        guard let year = parts.year, let month = parts.month, let dayOfMonth = parts.day else { return nil }

        let offset = Double(timeZone.secondsFromGMT(for: midnight)) / 3600
        let math = PrayerMath(
            parameters: parameters,
            coordinates: coordinates,
            timeZoneOffsetHours: offset
        )
        let hours = math.times(year: year, month: month, day: dayOfMonth)

        var entries: [PrayerEntry] = []
        for prayer in Prayer.allCases {
            guard let hour = hours[prayer] else { return nil }
            let seconds = Int((hour * 3600).rounded())
            guard let date = calendar.date(byAdding: .second, value: seconds, to: midnight) else { return nil }
            entries.append(PrayerEntry(prayer: prayer, date: date))
        }

        guard entries.count == Prayer.allCases.count else { return nil }
        return PrayerSchedule(day: midnight, entries: entries)
    }
}

/// Which row the card counts down to.
enum PrayerTimeline {

    /// Today's next row, and after Isha, tomorrow's Fajr.
    static func next(now: Date, today: PrayerSchedule, tomorrow: PrayerSchedule?) -> PrayerEntry? {
        if let entry = today.next(after: now) { return entry }
        return tomorrow?.rows().first
    }
}

/// One row of the prayer card.
struct PrayerTime: Identifiable, Equatable {
    var prayer: Prayer
    var time: String
    var hasPassed: Bool

    var id: Prayer { prayer }
    var name: String { prayer.arabicName }
}

/// Everything the prayer card draws, built from a real schedule.
struct PrayerSnapshot: Equatable {
    var times: [PrayerTime]
    var nextName: String
    var remaining: String
    var passedCount: Int
    var total: Int

    var progress: Double {
        total > 0 ? Double(passedCount) / Double(total) : 0
    }

    /// "٣/٦" for the card's title row.
    var passedSummary: String {
        "\(ArabicDateFormat.arabicDigits(passedCount))/\(ArabicDateFormat.arabicDigits(total))"
    }

    static let empty = PrayerSnapshot(
        times: [],
        nextName: "",
        remaining: "",
        passedCount: 0,
        total: 0
    )

    /// Builds the card's view state: which of the six have passed, and how long
    /// is left until the next one.
    static func make(
        schedule: PrayerSchedule,
        now: Date,
        next: PrayerEntry?,
        timeZone: TimeZone = .current
    ) -> PrayerSnapshot {
        let times = schedule.rows().map { entry in
            PrayerTime(
                prayer: entry.prayer,
                time: ArabicDateFormat.prayerClock(entry.date, timeZone: timeZone),
                hasPassed: entry.date <= now
            )
        }

        return PrayerSnapshot(
            times: times,
            nextName: next?.prayer.arabicName ?? "",
            remaining: next.map { ArabicDateFormat.countdown(until: $0.date, now: now) } ?? "",
            passedCount: times.filter { $0.hasPassed }.count,
            total: times.count
        )
    }
}
