import SwiftUI

/// The single dark surface the whole app uses.
///
/// The brief for this milestone is black only: no white or glass look, no
/// switcher. Every view reads its colours from here, so a second look later is
/// one more `static let` and nothing else.
struct Palette {
    var panelFill: Color
    var cardFill: Color
    var cardRaised: Color
    var primaryText: Color
    var secondaryText: Color
    var tertiaryText: Color
    var hairline: Color

    static let island = Palette(
        panelFill: Color(red: 0.043, green: 0.043, blue: 0.051),
        cardFill: Color(white: 1.0).opacity(0.06),
        cardRaised: Color(white: 1.0).opacity(0.11),
        primaryText: Color(white: 0.98),
        secondaryText: Color(white: 0.62),
        tertiaryText: Color(white: 0.42),
        hairline: Color(white: 1.0).opacity(0.07)
    )
}

/// Card accents, taken from the site's dashboard.
enum IslandAccent {
    static let green = Color(red: 0.30, green: 0.85, blue: 0.35)
    static let pink = Color(red: 1.00, green: 0.24, blue: 0.44)
    static let blue = Color(red: 0.29, green: 0.62, blue: 1.00)
    static let amber = Color(red: 1.00, green: 0.80, blue: 0.20)
    static let purple = Color(red: 0.65, green: 0.45, blue: 1.00)
}

extension IslandAccent {
    /// The accent a habit stored by name. An unknown name falls back to green
    /// rather than failing, so a hand-edited JSON file still opens.
    static func color(named name: String) -> Color {
        switch name {
        case "pink": return pink
        case "blue": return blue
        case "amber": return amber
        case "purple": return purple
        default: return green
        }
    }
}

/// One place for the timing of every transition, so the window resize in
/// `PanelController` and the SwiftUI animation stay in step.
enum IslandAnimation {
    /// State changes: pill -> dashboard -> panel.
    static let state = Animation.spring(response: 0.30, dampingFraction: 0.86)
    /// Window frame animation duration, matched to the spring above.
    static let windowDuration: Double = 0.30
    /// Small things: hovers, chevrons.
    static let quick = Animation.easeOut(duration: 0.16)
}
