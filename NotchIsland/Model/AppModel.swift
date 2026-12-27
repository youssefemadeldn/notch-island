import SwiftUI
import Combine

/// The view model: island state, the live clock, the prayer schedule and the
/// player's play state. The two collections live in `IslandStore`, which the
/// cards observe directly so a change saves and redraws in one step.
///
/// The island state is here so both the views and `PanelController` read the
/// same value; the controller is the only thing that writes it.
final class AppModel: ObservableObject {

    // MARK: Island

    @Published var state: IslandState = .collapsed

    /// Height of the notch (or the menu bar on a Mac without one), published by
    /// `PanelController` whenever the screen changes, so views can inset their
    /// content below the physical cutout.
    @Published var notchHeight: CGFloat = 32

    // MARK: Live clock

    /// The Mac's own clock, in the Mac's own zone. This is the one thing on the
    /// island that follows the system, because it is his clock.
    @Published private(set) var clockTime: String = "9:41"
    @Published private(set) var clockMeridiem: String = "م"
    @Published private(set) var gregorianDate: String = ""
    @Published private(set) var hijriDate: String = ""
    @Published private(set) var hijriShortDate: String = ""

    // MARK: Prayer

    /// Rebuilt from the schedule once a day and refreshed every tick. It only
    /// republishes when something visible actually changed, so the countdown
    /// moves once a minute instead of redrawing every card every second.
    @Published private(set) var prayer: PrayerSnapshot = .empty

    /// Where the card's times come from. The place carries its own time zone, so
    /// the day boundary, the UTC offset and the six printed times all come from
    /// Cairo's clock, never from the Mac's.
    let prayerPlace: PrayerPlace

    // MARK: Player

    @Published private(set) var isPlaying = false
    let track = SampleData.track

    // MARK: The collections

    let store: IslandStore

    // MARK: Private

    private let clockTimeZone: TimeZone
    private let clockCalendar: Calendar
    private var clockTimer: Timer?
    private var currentDayKey = ""
    private var prayerDayKey = ""
    private var todaySchedule: PrayerSchedule?
    private var tomorrowSchedule: PrayerSchedule?

    init(
        store: IslandStore = IslandStore(),
        clockTimeZone: TimeZone = .current,
        prayerPlace: PrayerPlace = .cairo
    ) {
        self.store = store
        self.clockTimeZone = clockTimeZone
        self.prayerPlace = prayerPlace

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = clockTimeZone
        self.clockCalendar = calendar

        refreshClock(now: Date())
        refreshPrayers(now: Date())
        startClock()
    }

    deinit {
        clockTimer?.invalidate()
    }

    func setState(_ newState: IslandState) {
        guard state != newState else { return }
        state = newState
    }

    func togglePlayback() {
        isPlaying.toggle()
    }

    // MARK: Clock

    private func startClock() {
        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        // .common keeps the clock ticking while the window is being resized or
        // a menu is tracking, which is exactly when the island is on screen.
        RunLoop.main.add(timer, forMode: .common)
        clockTimer = timer
    }

    private func tick() {
        let now = Date()
        refreshClock(now: now)
        refreshPrayers(now: now)
    }

    private func refreshClock(now: Date) {
        let clock = ArabicDateFormat.clockTime(from: now, calendar: clockCalendar)
        if clockTime != clock.time { clockTime = clock.time }
        if clockMeridiem != clock.meridiem { clockMeridiem = clock.meridiem }

        // The dates only change at midnight; formatting them once a second
        // would publish needless updates to every card.
        let dayKey = ArabicDateFormat.dayKey(for: now, calendar: clockCalendar)
        if dayKey != currentDayKey {
            currentDayKey = dayKey
            gregorianDate = ArabicDateFormat.gregorianLine(for: now, calendar: clockCalendar)
            hijriDate = ArabicDateFormat.hijriLine(for: now, calendar: hijriCalendar)
            hijriShortDate = ArabicDateFormat.hijriShort(for: now, calendar: hijriCalendar)
        }
    }

    // MARK: Prayer

    private var hijriCalendar: Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = clockTimeZone
        return calendar
    }

    /// Everything here goes through `prayerPlace`, so the schedule and the six
    /// printed times are pinned to the same zone by construction.
    private func refreshPrayers(now: Date) {
        let dayKey = prayerPlace.dayKey(for: now)

        if dayKey != prayerDayKey || todaySchedule == nil {
            prayerDayKey = dayKey
            todaySchedule = prayerPlace.schedule(for: now)
            tomorrowSchedule = prayerPlace.scheduleForTomorrow(after: now)
        }

        guard let today = todaySchedule else { return }

        let next = PrayerTimeline.next(now: now, today: today, tomorrow: tomorrowSchedule)
        let snapshot = prayerPlace.snapshot(schedule: today, now: now, next: next)
        if snapshot != prayer { prayer = snapshot }
    }
}
