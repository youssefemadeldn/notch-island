import SwiftUI
import Combine

/// The view model: island state, the live clock and the Hijri date.
///
/// The state lives here so both the views and `PanelController` read the same
/// value; the controller is the only thing that writes it.
final class AppModel: ObservableObject {

    // MARK: Island

    @Published var state: IslandState = .collapsed

    /// Height of the notch (or the menu bar on a Mac without one), published by
    /// `PanelController` whenever the screen changes, so views can inset their
    /// content below the physical cutout.
    @Published var notchHeight: CGFloat = 32

    // MARK: Live clock

    @Published private(set) var clockTime: String = "9:41"
    @Published private(set) var clockMeridiem: String = "م"
    @Published private(set) var gregorianDate: String = ""
    @Published private(set) var hijriDate: String = ""
    @Published private(set) var hijriShortDate: String = ""

    // MARK: Sample content (milestone 1)

    let track = SampleData.track
    let prayers = SampleData.prayers
    let habits = SampleData.habits
    let tasks = SampleData.tasks
    let nextPrayer = SampleData.nextPrayer

    private var clockTimer: Timer?
    private var currentDayKey: String = ""

    init() {
        refreshClock()
        startClock()
    }

    deinit {
        clockTimer?.invalidate()
    }

    func setState(_ newState: IslandState) {
        guard state != newState else { return }
        state = newState
    }

    // MARK: Clock

    private func startClock() {
        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.refreshClock()
        }
        // .common keeps the clock ticking while the window is being resized or
        // a menu is tracking, which is exactly when the island is on screen.
        RunLoop.main.add(timer, forMode: .common)
        clockTimer = timer
    }

    private func refreshClock() {
        let now = Date()

        let clock = ArabicDateFormat.clockTime(from: now)
        if clockTime != clock.time { clockTime = clock.time }
        if clockMeridiem != clock.meridiem { clockMeridiem = clock.meridiem }

        // The dates only change at midnight; formatting them once a second
        // would publish needless updates to every card.
        let dayKey = ArabicDateFormat.dayKey(for: now)
        if dayKey != currentDayKey {
            currentDayKey = dayKey
            gregorianDate = ArabicDateFormat.gregorianLine(for: now)
            hijriDate = ArabicDateFormat.hijriLine(for: now)
            hijriShortDate = ArabicDateFormat.hijriShort(for: now)
        }
    }
}
