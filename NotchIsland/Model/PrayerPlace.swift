import Foundation

/// The place the prayer card is calculated for: where it is, which angles, which
/// clock, and the name the card shows.
///
/// The time zone belongs in here. The card says القاهرة, so the day boundary, the
/// UTC offset and the six printed times all have to come from Cairo's zone and
/// never from whatever zone the Mac happens to be in. A Mac set to Tokyo still
/// shows Cairo's times, and the two sides of the calculation cannot drift apart
/// because they both read this one value.
struct PrayerPlace {

    /// The name on the card.
    var name: String
    var coordinates: PrayerMath.Coordinates
    var parameters: PrayerMath.Parameters
    /// The zone the times are calculated and printed in.
    var timeZone: TimeZone

    static let cairo: PrayerPlace = {
        // Africa/Cairo is always in the system database; the fixed offset is only
        // a fallback so this can never be nil.
        let zone = TimeZone(identifier: "Africa/Cairo")
            ?? TimeZone(secondsFromGMT: 2 * 3600)
            ?? TimeZone.current

        return PrayerPlace(
            name: "القاهرة",
            coordinates: .cairo,
            parameters: .egyptianGeneralAuthority,
            timeZone: zone
        )
    }()

    /// A Gregorian calendar fixed to this place's zone.
    var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }

    /// The schedule for the day this moment falls in, in this place's zone.
    func schedule(for moment: Date) -> PrayerSchedule? {
        PrayerSchedule.make(
            day: moment,
            coordinates: coordinates,
            parameters: parameters,
            timeZone: timeZone,
            calendar: calendar
        )
    }

    /// The next day's schedule, for the countdown that wraps after Isha.
    func scheduleForTomorrow(after moment: Date) -> PrayerSchedule? {
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: moment) else { return nil }
        return schedule(for: tomorrow)
    }

    /// The card's state, with the six times printed on this place's clock.
    func snapshot(schedule: PrayerSchedule, now: Date, next: PrayerEntry?) -> PrayerSnapshot {
        PrayerSnapshot.make(
            schedule: schedule,
            now: now,
            next: next,
            timeZone: timeZone
        )
    }

    /// Which day this moment is, in the place's own zone.
    func dayKey(for moment: Date) -> String {
        DayKey.key(for: moment, calendar: calendar)
    }
}
