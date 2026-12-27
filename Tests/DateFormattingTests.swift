import XCTest
@testable import NotchIsland

/// These cover the two things that can be checked without a screen: the Arabic
/// digits and clock formatting, and the Hijri conversion.
final class DateFormattingTests: XCTestCase {

    private let cairo: TimeZone = TimeZone(identifier: "Africa/Cairo")
        ?? TimeZone(secondsFromGMT: 7200)!

    private func makeDate(
        year: Int = 2026,
        month: Int = 12,
        day: Int = 27,
        hour: Int = 9,
        minute: Int = 41
    ) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = cairo

        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute

        guard let date = calendar.date(from: components) else {
            XCTFail("Could not build a date for \(year)-\(month)-\(day) \(hour):\(minute)")
            return Date()
        }
        return date
    }

    private func gregorianCalendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = cairo
        return calendar
    }

    private func hijriCalendar() -> Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = cairo
        return calendar
    }

    // MARK: Digits

    func testArabicDigits() {
        XCTAssertEqual(ArabicDateFormat.arabicDigits(0), "٠")
        XCTAssertEqual(ArabicDateFormat.arabicDigits(7), "٧")
        XCTAssertEqual(ArabicDateFormat.arabicDigits(1448), "١٤٤٨")
        XCTAssertEqual(ArabicDateFormat.arabicDigits(2026), "٢٠٢٦")
    }

    // MARK: Clock

    func testMorningClock() {
        let clock = ArabicDateFormat.clockTime(from: makeDate(hour: 9, minute: 5), calendar: gregorianCalendar())
        XCTAssertEqual(clock.time, "9:05")
        XCTAssertEqual(clock.meridiem, "ص")
    }

    func testAfternoonClock() {
        let clock = ArabicDateFormat.clockTime(from: makeDate(hour: 13, minute: 45), calendar: gregorianCalendar())
        XCTAssertEqual(clock.time, "1:45")
        XCTAssertEqual(clock.meridiem, "م")
    }

    func testMidnightIsTwelve() {
        let clock = ArabicDateFormat.clockTime(from: makeDate(hour: 0, minute: 30), calendar: gregorianCalendar())
        XCTAssertEqual(clock.time, "12:30")
        XCTAssertEqual(clock.meridiem, "ص")
    }

    func testNoonIsTwelve() {
        let clock = ArabicDateFormat.clockTime(from: makeDate(hour: 12, minute: 0), calendar: gregorianCalendar())
        XCTAssertEqual(clock.time, "12:00")
        XCTAssertEqual(clock.meridiem, "م")
    }

    // MARK: Gregorian date

    func testGregorianLine() {
        // 27 December 2026 is a Sunday.
        let line = ArabicDateFormat.gregorianLine(
            for: makeDate(),
            calendar: gregorianCalendar()
        )
        XCTAssertTrue(line.contains("27"), "expected the day number in \(line)")
        XCTAssertTrue(line.contains("ديسمبر"), "expected the Arabic month name in \(line)")
        XCTAssertTrue(line.contains("الأحد"), "expected the Arabic weekday in \(line)")
    }

    // MARK: Hijri date

    func testHijriYearForLate2026() {
        // 1448 AH runs from about June 2026 to about June 2027, so any day in
        // December 2026 has to land in 1448.
        let parts = ArabicDateFormat.hijriComponents(
            for: makeDate(),
            calendar: hijriCalendar()
        )
        XCTAssertEqual(parts.year, 1448)
        XCTAssertTrue((1...12).contains(parts.month), "month out of range: \(parts.month)")
        XCTAssertTrue((1...30).contains(parts.day), "day out of range: \(parts.day)")
    }

    func testHijriRoundTrip() {
        let hijri = hijriCalendar()
        let date = makeDate()
        let parts = ArabicDateFormat.hijriComponents(for: date, calendar: hijri)

        var components = DateComponents()
        components.year = parts.year
        components.month = parts.month
        components.day = parts.day

        guard let back = hijri.date(from: components) else {
            XCTFail("Umm al-Qura calendar could not rebuild its own components")
            return
        }

        let again = ArabicDateFormat.hijriComponents(for: back, calendar: hijri)
        XCTAssertEqual(again.year, parts.year)
        XCTAssertEqual(again.month, parts.month)
        XCTAssertEqual(again.day, parts.day)
    }

    func testHijriLineShape() {
        let line = ArabicDateFormat.hijriLine(for: makeDate(), calendar: hijriCalendar())
        XCTAssertTrue(line.hasSuffix("هـ"), "expected the Hijri suffix in \(line)")

        let parts = ArabicDateFormat.hijriComponents(for: makeDate(), calendar: hijriCalendar())
        let monthName = ArabicDateFormat.hijriMonthNames[parts.month - 1]
        XCTAssertTrue(line.contains(monthName), "expected \(monthName) in \(line)")
    }

    func testHijriShortHasNoYear() {
        let short = ArabicDateFormat.hijriShort(for: makeDate(), calendar: hijriCalendar())
        XCTAssertFalse(short.contains("هـ"))
        XCTAssertTrue(short.contains(" "))
    }

    // MARK: Day key

    func testDayKeyChangesAtMidnight() {
        let lateNight = makeDate(day: 27, hour: 23, minute: 59)
        let nextMorning = makeDate(day: 28, hour: 0, minute: 1)
        let sameDay = makeDate(day: 27, hour: 6, minute: 0)

        XCTAssertEqual(
            ArabicDateFormat.dayKey(for: lateNight, calendar: gregorianCalendar()),
            ArabicDateFormat.dayKey(for: sameDay, calendar: gregorianCalendar())
        )
        XCTAssertNotEqual(
            ArabicDateFormat.dayKey(for: lateNight, calendar: gregorianCalendar()),
            ArabicDateFormat.dayKey(for: nextMorning, calendar: gregorianCalendar())
        )
    }
}
