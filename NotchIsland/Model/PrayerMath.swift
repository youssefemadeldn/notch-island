import Foundation

/// The astronomical half of the prayer time calculation.
///
/// These are the standard solar equations every prayer time table comes from:
/// the Julian day, the sun's declination and the equation of time, then the
/// hour angle at which the sun sits at each prayer's altitude. Nothing is
/// downloaded and no table is bundled, so the times are right for any date and
/// any city the caller passes in.
///
/// Times come back as fractional hours after local midnight.
struct PrayerMath {

    /// The angles a calculation method uses.
    struct Parameters: Equatable {
        /// How far below the horizon the sun is at Fajr, in degrees.
        var fajrAngle: Double
        /// How far below the horizon the sun is at Isha, in degrees.
        var ishaAngle: Double
        /// Shadow length at Asr, as a multiple of the object's shadow at noon.
        /// 1 is the Shafi'i, Maliki and Hanbali position, 2 is Hanafi.
        var asrShadowFactor: Double
        /// How far below the horizon sunrise and sunset are counted, in degrees.
        var sunriseAltitude: Double

        /// Egyptian General Authority of Survey: 19.5° at Fajr, 17.5° at Isha,
        /// the Shafi'i shadow factor. This is what the Cairo tables use.
        static let egyptianGeneralAuthority = Parameters(
            fajrAngle: 19.5,
            ishaAngle: 17.5,
            asrShadowFactor: 1.0,
            sunriseAltitude: 0.833
        )
    }

    /// A place on earth, in degrees.
    struct Coordinates: Equatable {
        var latitude: Double
        var longitude: Double

        static let cairo = Coordinates(latitude: 30.0444, longitude: 31.2357)
    }

    var parameters: Parameters
    var coordinates: Coordinates
    /// Hours the local clock is ahead of UTC on that date: 2 for Cairo in
    /// winter, 3 in summer. Passing the real offset is what makes the daylight
    /// saving shift come out right.
    var timeZoneOffsetHours: Double

    /// The six times for one calendar day, in fractional hours after local
    /// midnight. A prayer whose angle the sun never reaches is left out.
    func times(year: Int, month: Int, day: Int) -> [Prayer: Double] {
        let jd = PrayerMath.julianDay(year: year, month: month, day: day)
            - coordinates.longitude / (15 * 24)

        // Each time is evaluated with the sun's position at the previous
        // estimate of that time. Three passes settle it to well under a second.
        var guesses: [Prayer: Double] = [
            .fajr: 5, .sunrise: 6, .dhuhr: 12, .asr: 13, .maghrib: 18, .isha: 18
        ]
        var computed: [Prayer: Double] = [:]

        for _ in 0..<3 {
            var pass: [Prayer: Double] = [:]

            if let value = sunAngleTime(angle: parameters.fajrAngle, jd: jd, guess: guesses[.fajr] ?? 5, afterNoon: false) {
                pass[.fajr] = value
            }
            if let value = sunAngleTime(angle: parameters.sunriseAltitude, jd: jd, guess: guesses[.sunrise] ?? 6, afterNoon: false) {
                pass[.sunrise] = value
            }
            pass[.dhuhr] = midDay(jd: jd, guess: guesses[.dhuhr] ?? 12)
            if let value = asrTime(jd: jd, guess: guesses[.asr] ?? 13) {
                pass[.asr] = value
            }
            if let value = sunAngleTime(angle: parameters.sunriseAltitude, jd: jd, guess: guesses[.maghrib] ?? 18, afterNoon: true) {
                pass[.maghrib] = value
            }
            if let value = sunAngleTime(angle: parameters.ishaAngle, jd: jd, guess: guesses[.isha] ?? 18, afterNoon: true) {
                pass[.isha] = value
            }

            computed = pass
            for (prayer, value) in pass {
                guesses[prayer] = value
            }
        }

        var local: [Prayer: Double] = [:]
        for (prayer, value) in computed {
            local[prayer] = value + timeZoneOffsetHours - coordinates.longitude / 15
        }
        return local
    }

    // MARK: Solar position

    /// Julian day at 00:00 UTC of a Gregorian calendar date.
    static func julianDay(year: Int, month: Int, day: Int) -> Double {
        var y = Double(year)
        var m = Double(month)
        let d = Double(day)
        if m <= 2 {
            y -= 1
            m += 12
        }
        let a = (y / 100).rounded(.down)
        let b = 2 - a + (a / 4).rounded(.down)
        return (365.25 * (y + 4716)).rounded(.down)
            + (30.6001 * (m + 1)).rounded(.down)
            + d + b - 1524.5
    }

    /// Declination in degrees and the equation of time in hours.
    static func sunPosition(julianDay jd: Double) -> (declination: Double, equationOfTime: Double) {
        let elapsed = jd - 2451545.0
        let meanAnomaly = fixAngle(357.529 + 0.98560028 * elapsed)
        let meanLongitude = fixAngle(280.459 + 0.98564736 * elapsed)
        let eclipticLongitude = fixAngle(
            meanLongitude + 1.915 * sinDeg(meanAnomaly) + 0.020 * sinDeg(2 * meanAnomaly)
        )
        let obliquity = 23.439 - 0.00000036 * elapsed

        let rightAscension = fixHour(
            atan2Deg(cosDeg(obliquity) * sinDeg(eclipticLongitude), cosDeg(eclipticLongitude)) / 15
        )
        let equationOfTime = meanLongitude / 15 - rightAscension
        let declination = asinDeg(sinDeg(obliquity) * sinDeg(eclipticLongitude))
        return (declination, equationOfTime)
    }

    // MARK: Individual times

    /// Solar noon in hours.
    private func midDay(jd: Double, guess: Double) -> Double {
        let equationOfTime = PrayerMath.sunPosition(julianDay: jd + guess / 24).equationOfTime
        return PrayerMath.fixHour(12 - equationOfTime)
    }

    /// The hour the sun reaches `angle` degrees, before or after solar noon.
    /// Nil when the sun never gets there, which is what happens to Fajr and
    /// Isha inside the polar circles.
    private func sunAngleTime(angle: Double, jd: Double, guess: Double, afterNoon: Bool) -> Double? {
        let declination = PrayerMath.sunPosition(julianDay: jd + guess / 24).declination
        let noon = midDay(jd: jd, guess: guess)

        let numerator = -PrayerMath.sinDeg(angle)
            - PrayerMath.sinDeg(declination) * PrayerMath.sinDeg(coordinates.latitude)
        let denominator = PrayerMath.cosDeg(declination) * PrayerMath.cosDeg(coordinates.latitude)

        guard abs(denominator) > 0.000001 else { return nil }
        let ratio = numerator / denominator
        guard ratio >= -1, ratio <= 1 else { return nil }

        let offset = PrayerMath.acosDeg(ratio) / 15
        return noon + (afterNoon ? offset : -offset)
    }

    /// Asr: when an object's shadow has grown by the method's factor.
    private func asrTime(jd: Double, guess: Double) -> Double? {
        let declination = PrayerMath.sunPosition(julianDay: jd + guess / 24).declination
        let angle = -PrayerMath.acotDeg(
            parameters.asrShadowFactor + PrayerMath.tanDeg(abs(coordinates.latitude - declination))
        )
        return sunAngleTime(angle: angle, jd: jd, guess: guess, afterNoon: true)
    }

    // MARK: Degree helpers

    private static func sinDeg(_ degrees: Double) -> Double { sin(degrees * Double.pi / 180) }
    private static func cosDeg(_ degrees: Double) -> Double { cos(degrees * Double.pi / 180) }
    private static func tanDeg(_ degrees: Double) -> Double { tan(degrees * Double.pi / 180) }
    private static func asinDeg(_ value: Double) -> Double { asin(value) * 180 / Double.pi }
    private static func acosDeg(_ value: Double) -> Double { acos(value) * 180 / Double.pi }
    private static func atan2Deg(_ y: Double, _ x: Double) -> Double { atan2(y, x) * 180 / Double.pi }

    private static func acotDeg(_ value: Double) -> Double {
        guard abs(value) > 0.000001 else { return 90 }
        return atan(1 / value) * 180 / Double.pi
    }

    private static func fixAngle(_ value: Double) -> Double {
        value - 360 * (value / 360).rounded(.down)
    }

    private static func fixHour(_ value: Double) -> Double {
        value - 24 * (value / 24).rounded(.down)
    }
}
