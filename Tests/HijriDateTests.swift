import XCTest
@testable import NotchIsland

/// The Hijri date on the clock card, against the Umm al-Qura calendar.
///
/// Reference: 27 December 2026 is 18 Rajab 1448 in the Umm al-Qura calendar
/// (AlAdhan's Gregorian-to-Hijri conversion, method HJCoSA):
///   https://api.aladhan.com/v1/gToH/27-12-2026
///
/// Apple's table and that reference are built from the same official data, but a
/// table revision can move a day, so the day of the month is allowed one day of
/// slack. Being a month or a year out would still fail, which is the mistake
/// worth catching.
final class HijriDateTests: XCTestCase {

    private var hijriCalendar: Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = TimeZone(identifier: "Africa/Cairo") ?? .current
        return calendar
    }

    private func makeDate(year: Int, month: Int, day: Int, hour: Int = 12) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = hijriCalendar.timeZone

        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour

        guard let date = calendar.date(from: components) else {
            XCTFail("Could not build \(year)-\(month)-\(day)")
            return Date()
        }
        return date
    }

    func testLateDecember2026IsRajab1448() {
        let parts = ArabicDateFormat.hijriComponents(
            for: makeDate(year: 2026, month: 12, day: 27),
            calendar: hijriCalendar
        )

        XCTAssertEqual(parts.year, 1448)
        XCTAssertEqual(parts.month, 7, "Rajab")
        XCTAssertTrue(
            (17...19).contains(parts.day),
            "the reference says 18 Rajab 1448, the calendar says \(parts.day)"
        )
    }

    func testTheMonthWalksForwardOneDayAtATime() {
        // A calendar that dropped or repeated a day would show up here: each day
        // is either one more than the one before, or the first of the next month.
        let base = makeDate(year: 2026, month: 12, day: 27)
        var previous = ArabicDateFormat.hijriComponents(for: base, calendar: hijriCalendar)

        for offset in 1...30 {
            guard let day = hijriCalendar.date(byAdding: .day, value: offset, to: base) else {
                XCTFail("Could not step \(offset) days forward")
                return
            }
            let parts = ArabicDateFormat.hijriComponents(for: day, calendar: hijriCalendar)

            if parts.day == previous.day + 1 {
                XCTAssertEqual(parts.month, previous.month, "day \(parts.day) changed month without starting over")
            } else {
                XCTAssertEqual(parts.day, 1, "day \(previous.day) was followed by \(parts.day)")
                let expectedMonth = previous.month == 12 ? 1 : previous.month + 1
                XCTAssertEqual(parts.month, expectedMonth, "month did not advance after day \(previous.day)")
            }

            previous = parts
        }
    }
}
