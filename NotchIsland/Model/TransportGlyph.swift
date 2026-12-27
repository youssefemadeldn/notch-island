import SwiftUI

/// Which glyph each transport button draws.
///
/// The player card writes its controls in reading order: previous, play/pause,
/// next. In a right-to-left layout the first one written lands on the right, so
/// "previous" is the rightmost button and its arrow has to point right, the way
/// it moves; "next" is the leftmost and points left.
///
/// Choosing the symbol from the layout direction keeps that honest. Nothing is
/// flipped with a transform, and the arrows end up agreeing with the progress
/// bar, which fills from the leading edge: the right, in a right-to-left layout.
///
/// Play and pause are not direction-dependent and are left alone.
enum TransportGlyph {

    /// Rightmost control in Arabic, leftmost in English.
    static func previous(in direction: LayoutDirection) -> String {
        direction == .rightToLeft ? "forward.fill" : "backward.fill"
    }

    /// Leftmost control in Arabic, rightmost in English.
    static func next(in direction: LayoutDirection) -> String {
        direction == .rightToLeft ? "backward.fill" : "forward.fill"
    }
}
