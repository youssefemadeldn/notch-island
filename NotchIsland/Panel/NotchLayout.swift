import CoreGraphics

/// Pure geometry for the island window, with no AppKit dependency, so it can be
/// unit tested without a screen.
///
/// Everything is in Cocoa screen coordinates: origin bottom-left, y grows up.
/// The island hangs from the top edge, so its top edge is always the screen's
/// `maxY` and its bottom corners are the only rounded ones.
struct NotchLayout: Equatable {

    /// The screen this island belongs to, in global coordinates.
    var screenFrame: CGRect
    /// Width of the physical notch. Zero when the Mac has no notch.
    var notchWidth: CGFloat
    /// Height of the notch, or of the menu bar on a Mac without one.
    var notchHeight: CGFloat
    /// Horizontal centre of the notch (the screen centre on a Mac without one).
    var notchCenterX: CGFloat
    /// False on an external display or an older MacBook.
    var hasNotch: Bool

    /// How wide the window gets, and how much room is left under the notch.
    func panelSize(for state: IslandState) -> CGSize {
        let available = max(screenFrame.width - 40, 320)

        switch state {
        case .collapsed:
            let base = hasNotch ? notchWidth : 240
            let width = min(max(base, 190), available)
            return CGSize(width: width, height: notchHeight + 30)

        case .hover:
            let width = min(1180, available)
            return CGSize(width: width, height: notchHeight + 156)

        case .expanded:
            let width = min(1340, available)
            return CGSize(width: width, height: notchHeight + 292)
        }
    }

    /// The window frame for a state: centred on the notch, flush with the top
    /// edge, never running off either side of the screen.
    func frame(for state: IslandState) -> CGRect {
        let size = panelSize(for: state)

        var x = (notchCenterX - size.width / 2).rounded()
        let leftLimit = screenFrame.minX
        let rightLimit = screenFrame.maxX - size.width
        if x < leftLimit { x = leftLimit }
        if x > rightLimit { x = rightLimit }

        let y = (screenFrame.maxY - size.height).rounded()
        return CGRect(x: x, y: y, width: size.width, height: size.height)
    }
}
