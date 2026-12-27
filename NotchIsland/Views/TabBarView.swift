import SwiftUI

/// The tab strip from the site. Only the dashboard tab does anything in
/// milestone 1; the rest are here so the panel has its real shape.
struct TabBarView: View {
    var activeIndex: Int

    private var palette: Palette { Palette.island }
    private var icons: [String] { [
        "house.fill",
        "music.note",
        "clock",
        "moon.stars.fill",
        "arrow.down.circle",
        "doc.on.clipboard",
        "note.text",
        "gauge",
        "square.grid.2x2"
    ] }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(icons.indices, id: \.self) { index in
                Image(systemName: icons[index])
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(index == activeIndex ? palette.primaryText : palette.tertiaryText)
                    .frame(width: 26, height: 20)
                    .background(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(index == activeIndex ? palette.cardRaised : Color.clear)
                    )
            }
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(palette.cardFill)
        )
        .frame(maxWidth: .infinity, alignment: .center)
    }
}
