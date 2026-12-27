import AppKit

/// Reads the notch out of `NSScreen`.
///
/// `safeAreaInsets.top` gives the notch height. `auxiliaryTopLeftArea` and
/// `auxiliaryTopRightArea` are the menu bar strips either side of the notch, so
/// the notch itself is what is left between them: that is where the width and
/// the centre come from. Both properties are macOS 12+, and both come back nil
/// or empty on a screen without a notch, which is the fallback case.
enum NotchGeometry {

    /// The notched built-in display if there is one, otherwise the main screen.
    static func preferredScreen() -> NSScreen? {
        let screens = NSScreen.screens

        if let notched = screens.first(where: { isNotched($0) }) {
            return notched
        }
        return NSScreen.main ?? screens.first
    }

    static func isNotched(_ screen: NSScreen) -> Bool {
        screen.safeAreaInsets.top > 0
            && screen.auxiliaryTopLeftArea != nil
            && screen.auxiliaryTopRightArea != nil
    }

    static func layout(for screen: NSScreen) -> NotchLayout {
        let frame = screen.frame
        let insets = screen.safeAreaInsets

        var notchWidth: CGFloat = 0
        var notchCenterX = frame.midX

        if let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea {
            let width = frame.width - left.width - right.width
            if width > 1 {
                notchWidth = width
                notchCenterX = (left.maxX + right.minX) / 2
            }
        }

        let hasNotch = insets.top > 0 && notchWidth > 1
        let notchHeight = hasNotch ? insets.top : menuBarHeight(for: screen)

        return NotchLayout(
            screenFrame: frame,
            notchWidth: hasNotch ? notchWidth : 0,
            notchHeight: notchHeight,
            notchCenterX: hasNotch ? notchCenterX : frame.midX,
            hasNotch: hasNotch
        )
    }

    /// Menu bar height, used as the notch height on a Mac without a notch.
    static func menuBarHeight(for screen: NSScreen) -> CGFloat {
        let height = screen.frame.maxY - screen.visibleFrame.maxY
        return height > 1 ? height : 24
    }
}
