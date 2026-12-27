import XCTest
@testable import NotchIsland

/// The island hangs from the top edge of the screen, centred on the notch.
final class NotchLayoutTests: XCTestCase {

    /// A 14 inch MacBook Pro: 1512 x 982 points, a 200 x 32 notch in the middle.
    private func macBookProLayout() -> NotchLayout {
        NotchLayout(
            screenFrame: CGRect(x: 0, y: 0, width: 1512, height: 982),
            notchWidth: 200,
            notchHeight: 32,
            notchCenterX: 756,
            hasNotch: true
        )
    }

    func testCollapsedIsTheWidthOfTheNotch() {
        let layout = macBookProLayout()
        let frame = layout.frame(for: .collapsed)

        XCTAssertEqual(frame.width, 200, accuracy: 0.5)
        XCTAssertEqual(frame.height, 62, accuracy: 0.5)
        XCTAssertEqual(frame.minX, 656, accuracy: 0.5)
    }

    func testTopEdgeIsFlushWithTheScreen() {
        let layout = macBookProLayout()

        for state in IslandState.allCases {
            let frame = layout.frame(for: state)
            XCTAssertEqual(frame.maxY, layout.screenFrame.maxY, accuracy: 0.5,
                           "\(state) should touch the top edge")
        }
    }

    func testHoverIsWiderThanCollapsed() {
        let layout = macBookProLayout()
        let collapsed = layout.frame(for: .collapsed)
        let hover = layout.frame(for: .hover)

        XCTAssertGreaterThan(hover.width, collapsed.width)
        XCTAssertEqual(hover.width, 1180, accuracy: 0.5)
        XCTAssertEqual(hover.midX, layout.notchCenterX, accuracy: 0.5)
    }

    func testExpandedIsWiderThanHover() {
        let layout = macBookProLayout()
        let hover = layout.frame(for: .hover)
        let expanded = layout.frame(for: .expanded)

        XCTAssertGreaterThan(expanded.width, hover.width)
        XCTAssertGreaterThan(expanded.height, hover.height)
        XCTAssertEqual(expanded.midX, layout.notchCenterX, accuracy: 0.5)
    }

    func testCentresOnTheNotchNotTheScreen() {
        // A notch that is not exactly in the middle of the screen.
        let layout = NotchLayout(
            screenFrame: CGRect(x: 0, y: 0, width: 1512, height: 982),
            notchWidth: 200,
            notchHeight: 32,
            notchCenterX: 700,
            hasNotch: true
        )

        let frame = layout.frame(for: .collapsed)
        XCTAssertEqual(frame.midX, 700, accuracy: 0.5)
    }

    func testMacWithoutANotchUsesTheMenuBarHeight() {
        let layout = NotchLayout(
            screenFrame: CGRect(x: 0, y: 0, width: 1440, height: 900),
            notchWidth: 0,
            notchHeight: 24,
            notchCenterX: 720,
            hasNotch: false
        )

        let frame = layout.frame(for: .collapsed)
        XCTAssertEqual(frame.width, 240, accuracy: 0.5)
        XCTAssertEqual(frame.height, 54, accuracy: 0.5)
        XCTAssertEqual(frame.midX, 720, accuracy: 0.5)
        XCTAssertEqual(frame.maxY, 900, accuracy: 0.5)
    }

    func testNeverRunsOffASmallScreen() {
        let layout = NotchLayout(
            screenFrame: CGRect(x: 0, y: 0, width: 800, height: 600),
            notchWidth: 200,
            notchHeight: 32,
            notchCenterX: 756,
            hasNotch: true
        )

        for state in IslandState.allCases {
            let frame = layout.frame(for: state)
            XCTAssertGreaterThanOrEqual(frame.minX, layout.screenFrame.minX)
            XCTAssertLessThanOrEqual(frame.maxX, layout.screenFrame.maxX)
        }
    }

    func testSecondDisplayOriginIsRespected() {
        // An external display to the right of the built-in one.
        let layout = NotchLayout(
            screenFrame: CGRect(x: 1512, y: 0, width: 1512, height: 982),
            notchWidth: 0,
            notchHeight: 24,
            notchCenterX: 2268,
            hasNotch: false
        )

        let frame = layout.frame(for: .hover)
        XCTAssertEqual(frame.midX, 2268, accuracy: 0.5)
        XCTAssertEqual(frame.maxY, 982, accuracy: 0.5)
    }
}
