import Foundation

/// The three visual states of the island.
///
/// The state is owned by `AppModel` and driven by `PanelController`, which is the
/// only place that also resizes the window to match.
enum IslandState: String, CaseIterable {
    /// Small pill under the notch, clock only.
    case collapsed
    /// Expanded horizontally into the five card dashboard (mouse over).
    case hover
    /// Opened by a click: wider panel with the tab bar.
    case expanded
}
