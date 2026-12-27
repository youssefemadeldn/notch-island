import SwiftUI

/// The island's root view. Everything inside is right-to-left; the window is
/// sized by `PanelController` and this view fills it.
struct IslandRootView: View {
    @ObservedObject var model: AppModel
    var onHover: (Bool) -> Void
    var onTap: () -> Void

    var body: some View {
        ZStack(alignment: .top) {
            IslandBackground()

            content
                .padding(.top, model.notchHeight)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .environment(\.layoutDirection, .rightToLeft)
        .contentShape(Rectangle())
        .onHover(perform: onHover)
        .onTapGesture(perform: onTap)
        .animation(IslandAnimation.state, value: model.state)
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .collapsed:
            CollapsedView(model: model)

        case .hover:
            DashboardView(model: model, expanded: false)

        case .expanded:
            ExpandedView(model: model)
        }
    }
}
