import SwiftUI

/// The five cards, right to left: player, clock, prayer, habits, tasks.
///
/// The environment is right-to-left, so the first card in this `HStack` is the
/// rightmost one on screen. There is no manual flipping anywhere.
struct DashboardView: View {
    @ObservedObject var model: AppModel
    var expanded: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            PlayerCard(track: model.track, compact: !expanded)
                .frame(width: 196)

            ClockCard(model: model, compact: !expanded)
                .frame(width: 150)

            PrayerCard(prayers: model.prayers, nextPrayer: model.nextPrayer, compact: !expanded)
                .frame(maxWidth: .infinity)

            HabitsCard(habits: model.habits, compact: !expanded)
                .frame(width: 190)

            TasksCard(tasks: model.tasks, compact: !expanded)
                .frame(width: 240)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
