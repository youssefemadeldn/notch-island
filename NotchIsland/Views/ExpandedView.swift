import SwiftUI

/// The open state: the dashboard with more room, plus the tab strip.
struct ExpandedView: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(spacing: 8) {
            DashboardView(model: model, store: model.store, expanded: true, onTap: nil)

            TabBarView(activeIndex: 0)
        }
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
