# Notch Island — milestone 2

A native macOS notch island: a borderless panel that sits under the MacBook
notch, shows a live clock, expands into a five-card Arabic dashboard on hover
and opens wider on click. The cards are real now: prayer times calculated for
Cairo, a task list you can add to and tick off, habits that count, and a player
whose transport toggles. What you create is saved to disk and comes back after a
relaunch.

Swift + SwiftUI, with the window itself done in AppKit (`NSPanel`). Not a web
view, not Flutter, not a menu bar extra pretending to be a window.

Target: **macOS 14.0**, Apple Silicon or Intel, **no App Sandbox**, **no signing
team**, **no third-party dependency**.

---

## Run it in Xcode

```bash
brew install xcodegen
xcodegen generate
open NotchIsland.xcodeproj
```

Then pick the **NotchIsland** scheme and press **Cmd-R**. **Cmd-U** runs the
tests.

The project file is generated from `project.yml` on purpose: a hand-written
`.xcodeproj` is fragile, and `project.yml` is a file you can actually read and
diff. `project.yml` lists whole folders (`NotchIsland`, `Tests`), so a new source
file is picked up by `xcodegen generate` with no edit. There is no `.xcodeproj`
in this repo.

Xcode may ask about signing the first time. Nothing is needed: the project is
set to `CODE_SIGNING_ALLOWED = NO` with no development team. If Xcode still
complains, set Signing to **Sign to Run Locally** and pick no team.

---

## Or let GitHub build it

`.github/workflows/build.yml` builds and tests on a `macos-14` runner:

1. push this folder to a GitHub repository;
2. open the **Actions** tab, the **Build** workflow runs on every push (or run it
   by hand with **Run workflow**);
3. when it finishes, download the **NotchIsland-macOS** artifact, unzip it and
   you have `NotchIsland.app`.

macOS minutes need a payment method on the GitHub account. Without one the
macOS job is cancelled a few seconds after it starts and nothing is built, so on
a free account the build has to be the local one above.

The app inside the zip is ad-hoc signed, not notarized, so Gatekeeper will
refuse it on first launch. Either right-click the app and choose **Open**, or:

```bash
xattr -dr com.apple.quarantine /path/to/NotchIsland.app
```

---

## The five cards

**Prayer times, calculated.** No network, no API key, no table of dates. The
solar equations in `Model/PrayerMath.swift` give the sun's declination and the
equation of time, and from those the hour angle at which the sun sits at each
prayer's altitude. The parameters are the **Egyptian General Authority of
Survey**: 19.5° at Fajr, 17.5° at Isha, the Shafi'i shadow factor at Asr. The
coordinates are Cairo (30.0444, 31.2357), and the UTC offset is read from the
date, so the summer time shift comes out right.

The card says القاهرة, so it is pinned to Cairo's clock: the day boundary, the
UTC offset and the six printed times all come from `Africa/Cairo`, never from the
Mac's zone. A Mac set to Tokyo still shows Cairo's times. The coordinates, the
angles, the zone and the name live together in one `PrayerPlace` value, so the
schedule and the printed times cannot drift apart.

The six rows are Fajr, الضحى, Dhuhr, Asr, Maghrib and Isha. A row that has passed
is tinted, filled green with a check; the header counts down to the next one in
hours and minutes and keeps counting while the panel is open. After Isha it
counts down to tomorrow's Fajr.

الضحى is not sunrise. The row carries the moment the mid-morning prayer begins,
sunrise plus **25 minutes**, which is what Dar al-Ifta al-Misriyya's fatwa of 25
December 2023 gives for Egypt, attributing the figure to the Egyptian General
Authority for Survey, whose angles this card already uses:
<https://www.dar-alifta.org/ar/fatwa/details/19998>. The offset lives in one
constant, `PrayerDuha.minutesAfterSunrise`, and is applied in one place,
`PrayerSchedule.rows()`, so the row, the passed marks and the countdown cannot
disagree. The astronomical sunrise stays in the schedule, which is what the
reference test checks against.

The six rows are drawn as equal cells rather than as six loose columns. This is
the only card that takes the dashboard's leftover width, about 344pt on hover and
about 504pt open, and six small columns spread across that read as a sparse
table; the cell is what makes the extra width deliberate, and a tinted cell is
easier to scan across than a check on its own.

Checked against a published reference for Cairo on two dates, one in winter and
one in summer, in `Tests/PrayerTimesTests.swift`. That test is the guard: if the
maths ever drifts, it goes red instead of showing a wrong time.

**Tasks.** Type in the field and press Return (or the + button) to add. Tap the
circle to tick it done, the x to delete it. The ring, the header count and the
"N من M خلصوا" line are all computed from the list itself, so they cannot drift
from it.

**Habits.** One tap on a habit counts one for today; once the daily target is
reached the next tap clears the day back to zero, so a miscount is one tap away
from undone. The seven dots are the last seven days finished or not, the bars are
the last seven days' progress, and the flame is the streak of consecutive
finished days. A day that is not finished yet does not break the streak, so it
does not reset at midnight.

**Clock.** Ticks every second. The Gregorian line and the Hijri date are
recomputed only when the calendar day changes. The Hijri date uses the Umm
al-Qura calendar with Arabic month names and Arabic-Indic digits.

**Player.** Still a fixed track, and it says so. The middle transport button
toggles play and pause, and the header follows it. The skip arrows follow the
layout direction rather than being flipped by hand: in Arabic the rightmost
button is previous and points right, the leftmost is next and points left, which
is the direction the progress bar fills in.

---

## What you create is saved

`~/Library/Application Support/NotchIsland/state.json`

One small JSON document holding the tasks and the habits, written whole and
**atomically** after every change and read once at launch. No `UserDefaults` for
either collection: a defaults domain is for settings, and a list you built
deserves a file you can read, copy and back up.

The failure paths are deliberate, because a store that loses a week of lists is
worse than one that forgets an afternoon:

- no file yet → the first launch seeds the three habits and no tasks;
- a file that cannot be read → moved aside to `state.unreadable.json`, never
  silently overwritten, and the app starts on the defaults;
- a file written by a newer build → treated the same way, not half-read;
- a folder that cannot be written → the app keeps working in memory and logs it.

Habit history is capped at the last 60 days, so the file stays small forever.

---

## Tests

`Cmd-U` runs them. The suite covers what can be checked without a screen:

| File | What it pins down |
| --- | --- |
| `DateFormattingTests` | Arabic digits, clock, Hijri conversion, day keys |
| `NotchLayoutTests` | frame maths: centring on the notch, top edge, clamping |
| `PrayerTimesTests` | Cairo against a published reference (winter and summer), order of the six, next prayer, wrap to tomorrow, the card's passed marks, countdown text, no schedule inside the polar circle, الضحى at sunrise plus 25 minutes, and that the printed times do not move when the Mac's zone changes |
| `TaskReducerTests` | add/trim/refuse blank, tick and untick, delete, the count and the ring, the week's completions |
| `HabitReducerTests` | tap up to target, tap past it, zero target, history pruning, streak with and without today, the seven dots and bars |
| `PersistenceTests` | round trip through the real file, first launch, damaged file kept, newer version refused, unwritable folder, stats from the stored list |
| `HijriDateTests` | 27 December 2026 against the Umm al-Qura reference (18 Rajab 1448), and that the month walks forward a day at a time |
| `TransportGlyphTests` | the transport arrows point the way they move in both layout directions |

---

## Layout

```
project.yml                          XcodeGen manifest: targets, scheme, settings
Info.plist                           generated by xcodegen, not checked in
NotchIsland/
  App/main.swift                     plain AppKit entry point
  App/AppDelegate.swift              builds the panel and the status item
  App/StatusItemController.swift     menu bar item, Quit
  Panel/NotchPanel.swift             the NSPanel subclass
  Panel/PanelController.swift        positioning, resizing, hover/click/Escape
  Panel/NotchLayout.swift            pure geometry maths, no AppKit
  Panel/NotchGeometry.swift          reads the notch out of NSScreen
  Model/AppModel.swift               view model: state, clock, prayer schedule, player
  Model/IslandState.swift            collapsed / hover / expanded
  Model/Palette.swift                the one dark surface, accents, animation timing
  Model/DateFormatting.swift         Arabic digits, clock, dates, countdown
  Model/DayKey.swift                 "2026-12-27" day keys, sortable as strings
  Model/TransportGlyph.swift         which way the skip arrows point, per layout direction
  Model/PrayerMath.swift             the solar maths, no dates, no UI
  Model/PrayerPlace.swift            the city: coordinates, angles, zone, name
  Model/PrayerSchedule.swift         a day of times, the next prayer, the card's state
  Model/Tasks.swift                  TaskItem, the task rules, the two numbers
  Model/Habits.swift                 HabitItem, the habit rules, the streak
  Model/PersistedState.swift         the shape of the JSON file
  Model/IslandStore.swift            the file: load, save, add, tick, delete, count
  Model/SampleData.swift             the fixed track, the habits a first launch starts with
  Views/IslandRootView.swift         root, RTL environment, hover, surface tap
  Views/CollapsedView.swift          the pill
  Views/DashboardView.swift          the five cards
  Views/ExpandedView.swift           dashboard plus tab strip
  Views/TabBarView.swift             the tab strip
  Views/Cards/*.swift                one file per card
  Views/Components/*.swift           card frame, island shape, ring, bars, day dots
Tests/
  DateFormattingTests.swift
  NotchLayoutTests.swift
  PrayerTimesTests.swift
  HijriDateTests.swift
  TaskReducerTests.swift
  HabitReducerTests.swift
  TransportGlyphTests.swift
  PersistenceTests.swift
```

---

## Things worth knowing

- **Escape needs the panel to be key.** While the panel is open it becomes key,
  which is the only way a keystroke can reach it without asking for Accessibility
  permission. Collapsed and hover states never take the keyboard.
- **The task field needs the open panel.** A text field in a window that is not
  key cannot take typing, so on hover the card shows an *إضافة مهمة* button that
  opens the panel instead of a field that would look alive and do nothing.
- **Clicks.** The tap that opens the island sits on the panel surface, not on the
  cards, so the buttons, the field and each card's own tap never compete with it.
  Clicking outside, or Escape, closes it.
- **Clicking outside** is detected with a global mouse monitor. Mouse monitors
  need no Accessibility permission, and they never see clicks that land on the
  island itself.
- **الضحى is sunrise plus 25 minutes**, from the Egyptian fatwa above, not the
  sunrise time. If a printed Cairo table shows a different الضحى, it is using a
  different margin; the number is one constant in `PrayerDuha`.
- **Two clocks, on purpose.** The clock card follows the Mac's time zone; the
  prayer card follows Cairo's, because that is the city it names. Only the
  prayer card is pinned, and a test flips the process zone to prove it.
- **The Hijri date** comes from Foundation's Umm al-Qura table, which is
  calculated rather than sighted. It can differ by a day from a local
  announcement of the month.
- **No sandbox, no entitlements, no team.** Nothing here needs them yet.

## If the first build complains

- `xcodegen: command not found` — `brew install xcodegen`.
- `no such module 'NotchIsland'` in the test target — the app target has to
  build first; run the NotchIsland scheme, not the test target on its own.
- A source file you renamed is missing from the project — run
  `xcodegen generate` again.
- The prayer times look off by an hour — check the Mac's time zone. The
  calculation follows the system zone for the date, which is what makes Cairo's
  summer time come out right.
