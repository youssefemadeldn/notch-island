import SwiftUI

/// The five cards, right to left: player, clock, prayer, habits, tasks.
///
/// The environment is right-to-left, so the first card in this `HStack` is the
/// rightmost one on screen. There is no manual flipping anywhere.
struct DashboardView: View {
    @ObservedObject var model: AppModel
    @ObservedObject var store: IslandStore
    var expanded: Bool
    var onTap: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            PlayerCard(
                track: model.track,
                isPlaying: model.isPlaying,
                onTogglePlayback: model.togglePlayback,
                compact: !expanded,
                onTap: tapAction
            )
            .frame(width: 196)

            ClockCard(model: model, compact: !expanded)
                .frame(width: 150)
                .opensIsland(tapAction)

            PrayerCard(
                snapshot: model.prayer,
                place: model.prayerPlace.name,
                compact: !expanded,
                onTap: tapAction
            )
            .frame(maxWidth: .infinity)

            HabitsCard(store: store, compact: !expanded, onTap: tapAction)
                .frame(width: 190)

            TasksCard(
                store: store,
                compact: !expanded,
                onRequestExpand: { onTap?() },
                onTap: tapAction
            )
            .frame(width: 240)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    /// Tapping a card opens the island while it is on hover, and does nothing
    /// once it is already open.
    private var tapAction: (() -> Void)? {
        expanded ? nil : onTap
    }
}

private extension View {
    /// Attaches the open-the-island tap only when there is something to open,
    /// so an open panel has no tap gesture competing with its controls.
    @ViewBuilder
    func opensIsland(_ action: (() -> Void)?) -> some View {
        if let action = action {
            self
                .contentShape(Rectangle())
                .onTapGesture(perform: action)
        } else {
            self
        }
    }
}
