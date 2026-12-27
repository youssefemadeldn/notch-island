import XCTest
import SwiftUI
@testable import NotchIsland

/// The transport arrows have to point the way they move.
///
/// The card writes its controls in reading order (previous, play, next) and lets
/// the right-to-left layout place them, so in Arabic "previous" is the rightmost
/// button and has to point right. This pins that mapping down, because a glyph
/// that points backwards is exactly the kind of thing a person notices on the
/// first launch.
final class TransportGlyphTests: XCTestCase {

    func testEnglishArrowsPointTheUsualWay() {
        XCTAssertEqual(TransportGlyph.previous(in: .leftToRight), "backward.fill")
        XCTAssertEqual(TransportGlyph.next(in: .leftToRight), "forward.fill")
    }

    func testArabicArrowsPointTheWayTheyMove() {
        // Rightmost button is previous, and it moves towards the right.
        XCTAssertEqual(TransportGlyph.previous(in: .rightToLeft), "forward.fill")
        // Leftmost button is next, and it moves towards the left.
        XCTAssertEqual(TransportGlyph.next(in: .rightToLeft), "backward.fill")
    }

    func testTheTwoDirectionsAreMirrors() {
        for direction in [LayoutDirection.leftToRight, .rightToLeft] {
            XCTAssertNotEqual(
                TransportGlyph.previous(in: direction),
                TransportGlyph.next(in: direction),
                "the two arrows must never be the same glyph in \(direction)"
            )
        }
    }
}
