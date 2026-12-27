import SwiftUI

/// The island's root view. Everything inside is right-to-left; the window is
/// sized by `PanelController` and this view fills it.
struct IslandRootView: View {
    @ObservedObject var model: AppModel
    var onHover: (Bool) -> Void
    var onTap: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            // The tap lives on the panel surface itself, never above the cards.
            // That way a button, the task field or a card's own tap gets its
            // click and nothing else does: no gesture is competing with them.
            IslandBackground()
                .contentShape(Rectangle())
                .onTapGesture(perform: onTap)

            content
                .padding(.top, model.notchHeight)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                // The resting pill is decoration: a click anywhere on it has to
                // reach the surface underneath and open the island.
                .allowsHitTesting(model.state != .collapsed)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .environment(\.layoutDirection, .rightToLeft)
        .contentShape(Rectangle())
        .onHover(perform: onHover)
        .animation(IslandAnimation.state, value: model.state)
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .collapsed:
            CollapsedView(model: model)

        case .hover:
            DashboardView(model: model, store: model.store, expanded: false, onTap: onTap)

        case .expanded:
            ExpandedView(model: model)
        }
    }
}
