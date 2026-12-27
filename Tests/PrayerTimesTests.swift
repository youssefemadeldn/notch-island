import XCTest
import Foundation
@testable import NotchIsland

/// The prayer times are checked against a published reference for Cairo, so a
/// mistake in the solar maths shows up as a red test rather than as a wrong time
/// on the card.
///
/// Reference: AlAdhan, Cairo (30.0444, 31.2357), method 5 "Egyptian General
/// Authority of Survey" (Fajr 19.5°, Isha 17.5°), time zone Africa/Cairo.
///   https://api.aladhan.com/v1/timings/27-12-2026?latitude=30.0444&longitude=31.2357&method=5&timezonestring=Africa/Cairo
///   https://api.aladhan.com/v1/timings/15-07-2026?latitude=30.0444&longitude=31.2357&method=5&timezonestring=Africa/Cairo
/// The tolerance is three minutes, which covers the rounding difference between
/// implementations; the calculation itself lands within one.
final class PrayerTimesTests: XCTestCase {

    private let cairoTimeZone: TimeZone = TimeZone(identifier: "Africa/Cairo")
        ?? TimeZone(secondsFromGMT: 7200)!

    private func calendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = cairoTimeZone
        return calendar
    }

    private func makeDate(
        year: Int = 2026,
        month: Int = 12,
        day: Int = 27,
        hour: Int = 12,
        minute: Int = 0
    ) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute

        guard let date = calendar().date(from: components) else {
            XCTFail("Could not build \(year)-\(month)-\(day) \(hour):\(minute)")
            return Date()
        }
        return date
    }

    private func minutesOfDay(_ date: Date) -> Int {
        let parts = calendar().dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    private func cairoSchedule(
        year: Int = 2026,
        month: Int = 12,
        day: Int = 27
    ) -> PrayerSchedule? {
        PrayerSchedule.make(
            day: makeDate(year: year, month: month, day: day, hour: 0, minute: 30),
            coordinates: .cairo,
            parameters: .egyptianGeneralAuthority,
            timeZone: cairoTimeZone,
            calendar: calendar()
        )
    }

    private func assertTime(
        _ schedule: PrayerSchedule?,
        _ prayer: Prayer,
        is reference: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        guard let schedule = schedule else {
            XCTFail("No schedule was calculated", file: file, line: line)
            return
        }
        guard let date = schedule.date(for: prayer) else {
            XCTFail("No time for \(prayer.rawValue)", file: file, line: line)
            return
        }

        let parts = reference.split(separator: ":")
        guard parts.count == 2,
              let hour = Int(parts[0]),
              let minute = Int(parts[1]) else {
            XCTFail("Bad reference time \(reference)", file: file, line: line)
            return
        }

        let expected = hour * 60 + minute
        let actual = minutesOfDay(date)
        XCTAssertLessThanOrEqual(
            abs(actual - expected),
            3,
            "\(prayer.rawValue): expected \(reference), calculated \(ArabicDateFormat.prayerClock(date, timeZone: cairoTimeZone))",
            file: file,
            line: line
        )
    }

    // MARK: Reference days

    func testCairoWinterReference() {
        let schedule = cairoSchedule()

        assertTime(schedule, .fajr, is: "05:17")
        assertTime(schedule, .sunrise, is: "06:49")
        assertTime(schedule, .dhuhr, is: "11:56")
        assertTime(schedule, .asr, is: "14:44")
        assertTime(schedule, .maghrib, is: "17:03")
        assertTime(schedule, .isha, is: "18:26")
    }

    func testCairoSummerReferenceWithDaylightSaving() {
        // July is UTC+3 in Cairo, so this also proves the offset is taken from
        // the date and not hard coded.
        let schedule = cairoSchedule(year: 2026, month: 7, day: 15)

        assertTime(schedule, .fajr, is: "04:21")
        assertTime(schedule, .sunrise, is: "06:04")
        assertTime(schedule, .dhuhr, is: "13:01")
        assertTime(schedule, .asr, is: "16:38")
        assertTime(schedule, .maghrib, is: "19:58")
        assertTime(schedule, .isha, is: "21:29")
    }

    // MARK: Shape of the day

    func testSixTimesInOrder() {
        guard let schedule = cairoSchedule() else {
            XCTFail("No schedule was calculated")
            return
        }

        XCTAssertEqual(schedule.entries.count, 6)
        XCTAssertEqual(schedule.entries.map { $0.prayer }, Prayer.allCases)

        for index in 1..<schedule.entries.count {
            XCTAssertLessThan(
                schedule.entries[index - 1].date,
                schedule.entries[index].date,
                "\(schedule.entries[index - 1].prayer.rawValue) should come before \(schedule.entries[index].prayer.rawValue)"
            )
        }
    }

    func testSummerNoonIsLaterThanWinterNoon() {
        guard let winter = cairoSchedule(),
              let summer = cairoSchedule(year: 2026, month: 7, day: 15),
              let winterNoon = winter.date(for: .dhuhr),
              let summerNoon = summer.date(for: .dhuhr) else {
            XCTFail("No schedule was calculated")
            return
        }

        // Dhuhr follows the equation of time, and in Cairo it sits about an hour
        // later in July than in December.
        XCTAssertGreaterThan(minutesOfDay(summerNoon) - minutesOfDay(winterNoon), 30)
    }

    func testPolarLatitudeHasNoScheduleInsteadOfNonsense() {
        // Tromsø in late December: the sun never reaches sunrise, so there is no
        // honest answer to give and the calculation says so.
        let tromso = PrayerMath.Coordinates(latitude: 69.6492, longitude: 18.9553)
        let schedule = PrayerSchedule.make(
            day: makeDate(month: 12, day: 21),
            coordinates: tromso,
            parameters: .egyptianGeneralAuthority,
            timeZone: cairoTimeZone,
            calendar: calendar()
        )

        XCTAssertNil(schedule)
    }

    // MARK: Next prayer

    func testNextPrayerBeforeFajr() {
        guard let schedule = cairoSchedule() else {
            XCTFail("No schedule was calculated")
            return
        }

        let next = schedule.next(after: makeDate(hour: 4, minute: 0))
        XCTAssertEqual(next?.prayer, .fajr)
    }

    func testNextPrayerAfterDhuhr() {
        guard let schedule = cairoSchedule() else {
            XCTFail("No schedule was calculated")
            return
        }

        // Dhuhr is 11:56 and Asr is 14:44, so 12:30 is between them.
        let next = schedule.next(after: makeDate(hour: 12, minute: 30))
        XCTAssertEqual(next?.prayer, .asr)
    }

    func testNextPrayerWrapsToTomorrowFajr() {
        guard let today = cairoSchedule(),
              let tomorrow = cairoSchedule(day: 28) else {
            XCTFail("No schedule was calculated")
            return
        }

        let lateNight = makeDate(hour: 23, minute: 30)
        XCTAssertNil(today.next(after: lateNight), "nothing is left of today after Isha")

        let next = PrayerTimeline.next(now: lateNight, today: today, tomorrow: tomorrow)
        XCTAssertEqual(next?.prayer, .fajr)
        XCTAssertEqual(next?.date, tomorrow.date(for: .fajr))
    }

    // MARK: Card state

    func testSnapshotMarksPassedPrayers() {
        guard let schedule = cairoSchedule() else {
            XCTFail("No schedule was calculated")
            return
        }

        let now = makeDate(hour: 12, minute: 30)
        let next = PrayerTimeline.next(now: now, today: schedule, tomorrow: nil)
        let snapshot = PrayerSnapshot.make(
            schedule: schedule,
            now: now,
            next: next,
            timeZone: cairoTimeZone
        )

        XCTAssertEqual(snapshot.times.count, 6)
        XCTAssertEqual(snapshot.times.map { $0.hasPassed }, [true, true, true, false, false, false])
        XCTAssertEqual(snapshot.passedCount, 3)
        XCTAssertEqual(snapshot.total, 6)
        XCTAssertEqual(snapshot.progress, 0.5, accuracy: 0.001)
        XCTAssertEqual(snapshot.nextName, "العصر")
        XCTAssertEqual(snapshot.passedSummary, "٣/٦")
    }

    func testSnapshotAfterIshaHasNothingNext() {
        guard let schedule = cairoSchedule() else {
            XCTFail("No schedule was calculated")
            return
        }

        let now = makeDate(hour: 23, minute: 0)
        let snapshot = PrayerSnapshot.make(
            schedule: schedule,
            now: now,
            next: PrayerTimeline.next(now: now, today: schedule, tomorrow: nil),
            timeZone: cairoTimeZone
        )

        XCTAssertEqual(snapshot.passedCount, 6)
        XCTAssertTrue(snapshot.nextName.isEmpty)
        XCTAssertTrue(snapshot.remaining.isEmpty)
    }

    // MARK: الضحى

    func testDuhaIsSunrisePlusTheEgyptianOffset() {
        guard let schedule = cairoSchedule() else {
            XCTFail("No schedule was calculated")
            return
        }
        guard let sunrise = schedule.date(for: .sunrise) else {
            XCTFail("No sunrise in the schedule")
            return
        }
        guard let duha = schedule.rows().first(where: { $0.prayer == .sunrise }) else {
            XCTFail("No row for الضحى")
            return
        }

        // Dar al-Ifta al-Misriyya, fatwa of 25 December 2023, attributing the
        // figure to the Egyptian General Authority for Survey: about 25 minutes
        // after sunrise. The number is written out here on purpose, so changing
        // the constant cannot pass silently.
        XCTAssertEqual(duha.date.timeIntervalSince(sunrise), 25 * 60, accuracy: 0.5)

        // Sunrise 06:49 becomes 07:14 on the card, and the row keeps its place
        // between Fajr and Dhuhr.
        let snapshot = PrayerSnapshot.make(
            schedule: schedule,
            now: makeDate(hour: 6, minute: 0),
            next: nil,
            timeZone: cairoTimeZone
        )
        XCTAssertEqual(snapshot.times.map { $0.name }, ["الفجر", "الضحى", "الظهر", "العصر", "المغرب", "العشاء"])
        XCTAssertEqual(snapshot.times.map { $0.time }, ["5:17", "7:14", "11:56", "2:44", "5:03", "6:26"])
    }

    func testTheCountdownAimsAtDuhaNotAtSunrise() {
        guard let schedule = cairoSchedule() else {
            XCTFail("No schedule was calculated")
            return
        }
        guard let next = schedule.next(after: makeDate(hour: 6, minute: 0)),
              let sunrise = schedule.date(for: .sunrise) else {
            XCTFail("No row to count down to")
            return
        }

        // 06:00 is after Fajr and before الضحى, so the card counts down to الضحى.
        XCTAssertEqual(next.prayer, .sunrise)
        XCTAssertEqual(next.date.timeIntervalSince(sunrise), 25 * 60, accuracy: 0.5)
    }

    // MARK: Pinned to Cairo, not to the Mac

    func testRenderedTimesDoNotMoveWhenTheSystemZoneChanges() {
        // 10:00 UTC is noon in Cairo on 27 December 2026. Built from UTC so the
        // test itself does not depend on the process zone.
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(secondsFromGMT: 0) ?? .current

        guard let moment = utc.date(from: DateComponents(year: 2026, month: 12, day: 27, hour: 10)) else {
            XCTFail("Could not build the test moment")
            return
        }

        let original = NSTimeZone.default
        defer { NSTimeZone.default = original }

        func renderedTimes(withSystemZone zone: String) -> [String] {
            NSTimeZone.default = TimeZone(identifier: zone) ?? original

            guard let schedule = PrayerPlace.cairo.schedule(for: moment) else { return [] }
            let tomorrow = PrayerPlace.cairo.scheduleForTomorrow(after: moment)
            let next = PrayerTimeline.next(now: moment, today: schedule, tomorrow: tomorrow)
            let snapshot = PrayerPlace.cairo.snapshot(schedule: schedule, now: moment, next: next)
            return snapshot.times.map { $0.time }
        }

        let tokyo = renderedTimes(withSystemZone: "Asia/Tokyo")
        let losAngeles = renderedTimes(withSystemZone: "America/Los_Angeles")

        XCTAssertEqual(tokyo, losAngeles, "the card must not follow the Mac's zone")
        XCTAssertEqual(
            tokyo,
            ["5:17", "6:49", "11:56", "2:44", "5:03", "6:26"],
            "the card shows Cairo's times whatever zone the Mac is in"
        )
    }

    func testPrayerPlaceKeepsTheZoneTheTimesArePrintedIn() {
        XCTAssertEqual(PrayerPlace.cairo.timeZone.identifier, "Africa/Cairo")
        XCTAssertEqual(PrayerPlace.cairo.name, "القاهرة")
        XCTAssertEqual(PrayerPlace.cairo.calendar.timeZone.identifier, "Africa/Cairo")
    }

    func testCountdownFormatting() {
        let now = makeDate(hour: 10, minute: 0)

        XCTAssertEqual(
            ArabicDateFormat.countdown(until: now.addingTimeInterval(2 * 3600 + 30 * 60), now: now),
            "2 س 30 د"
        )
        XCTAssertEqual(
            ArabicDateFormat.countdown(until: now.addingTimeInterval(40 * 60), now: now),
            "40 د"
        )
        XCTAssertEqual(
            ArabicDateFormat.countdown(until: now.addingTimeInterval(20), now: now),
            "1 د",
            "a few seconds still counts as a minute, never zero"
        )
    }

    func testPrayerClockFormatting() {
        XCTAssertEqual(ArabicDateFormat.prayerClock(makeDate(hour: 5, minute: 7), timeZone: cairoTimeZone), "5:07")
        XCTAssertEqual(ArabicDateFormat.prayerClock(makeDate(hour: 13, minute: 1), timeZone: cairoTimeZone), "1:01")
        XCTAssertEqual(ArabicDateFormat.prayerClock(makeDate(hour: 0, minute: 30), timeZone: cairoTimeZone), "12:30")
    }
}
