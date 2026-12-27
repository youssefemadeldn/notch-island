import Foundation

/// Arabic formatting for the clock card.
///
/// Everything here is deterministic: no locale is allowed to decide whether we
/// get Arabic-Indic or Latin digits, and the Hijri month names are spelled out
/// rather than taken from a locale. That keeps the card identical on every Mac
/// and makes the date logic unit testable.
enum ArabicDateFormat {

    static let arabicLocale = Locale(identifier: "ar")

    /// Umm al-Qura month names, index 0 = Muharram.
    static let hijriMonthNames = [
        "محرم", "صفر", "ربيع الأول", "ربيع الآخر", "جمادى الأولى", "جمادى الآخرة",
        "رجب", "شعبان", "رمضان", "شوال", "ذو القعدة", "ذو الحجة"
    ]

    private static let arabicIndicDigits: [Character: Character] = [
        "0": "٠", "1": "١", "2": "٢", "3": "٣", "4": "٤",
        "5": "٥", "6": "٦", "7": "٧", "8": "٨", "9": "٩"
    ]

    /// 1448 -> "١٤٤٨"
    static func arabicDigits(_ value: Int) -> String {
        let text = String(abs(value))
        let converted = text.map { arabicIndicDigits[$0] ?? $0 }
        return String(converted)
    }

    /// 9:41 with the Arabic meridiem marker. 24 hour input, 12 hour output.
    static func clockTime(
        from date: Date,
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> (time: String, meridiem: String) {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        let hour24 = components.hour ?? 0
        let minute = components.minute ?? 0
        var hour12 = hour24 % 12
        if hour12 == 0 { hour12 = 12 }
        let time = String(format: "%d:%02d", hour12, minute)
        let meridiem = hour24 < 12 ? "ص" : "م"
        return (time, meridiem)
    }

    /// "السبت، 27 ديسمبر"
    static func gregorianLine(
        for date: Date,
        calendar: Calendar = Calendar(identifier: .gregorian),
        locale: Locale = arabicLocale
    ) -> String {
        let weekday = name(for: date, format: "EEEE", calendar: calendar, locale: locale)
        let month = name(for: date, format: "MMMM", calendar: calendar, locale: locale)
        let day = calendar.component(.day, from: date)
        return "\(weekday)، \(day) \(month)"
    }

    /// Hijri day, month and year in the Umm al-Qura calendar.
    static func hijriComponents(
        for date: Date,
        calendar: Calendar = Calendar(identifier: .islamicUmmAlQura)
    ) -> (day: Int, month: Int, year: Int) {
        let components = calendar.dateComponents([.day, .month, .year], from: date)
        return (components.day ?? 1, components.month ?? 1, components.year ?? 1448)
    }

    /// "٧ رجب ١٤٤٨ هـ"
    static func hijriLine(
        for date: Date,
        calendar: Calendar = Calendar(identifier: .islamicUmmAlQura)
    ) -> String {
        let parts = hijriComponents(for: date, calendar: calendar)
        let index = parts.month - 1
        let month = hijriMonthNames.indices.contains(index) ? hijriMonthNames[index] : ""
        return "\(arabicDigits(parts.day)) \(month) \(arabicDigits(parts.year)) هـ"
    }

    /// Short Hijri for the collapsed pill: "٧ رجب"
    static func hijriShort(
        for date: Date,
        calendar: Calendar = Calendar(identifier: .islamicUmmAlQura)
    ) -> String {
        let parts = hijriComponents(for: date, calendar: calendar)
        let index = parts.month - 1
        let month = hijriMonthNames.indices.contains(index) ? hijriMonthNames[index] : ""
        return "\(arabicDigits(parts.day)) \(month)"
    }

    /// "5:17" for the prayer card: twelve hour, no meridiem, because the six
    /// rows run in order and the half of the day is already clear from where a
    /// row sits.
    static func prayerClock(_ date: Date, timeZone: TimeZone = .current) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let components = calendar.dateComponents([.hour, .minute], from: date)
        let hour24 = components.hour ?? 0
        let minute = components.minute ?? 0
        var hour12 = hour24 % 12
        if hour12 == 0 { hour12 = 12 }
        return String(format: "%d:%02d", hour12, minute)
    }

    /// "7 س 42 د" left until a prayer.
    ///
    /// Rounds up, so it never reads "0 د" while there is still time to go.
    static func countdown(until date: Date, now: Date) -> String {
        let seconds = date.timeIntervalSince(now)
        guard seconds > 0 else { return "0 د" }

        let totalMinutes = max(1, Int((seconds / 60).rounded(.up)))
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 {
            return "\(hours) س \(minutes) د"
        }
        return "\(minutes) د"
    }

    /// A stable key for "which calendar day is this", used to avoid
    /// re-formatting the dates on every clock tick.
    static func dayKey(for date: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        let year = components.year ?? 0
        let month = components.month ?? 0
        let day = components.day ?? 0
        return "\(year)-\(month)-\(day)"
    }

    private static func name(for date: Date, format: String, calendar: Calendar, locale: Locale) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = locale
        formatter.dateFormat = format
        return formatter.string(from: date)
    }
}
