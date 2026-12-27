import SwiftUI

/// The card frame every dashboard card sits in: header, content, one surface.
///
/// Leading alignment in a right-to-left environment means the content hugs the
/// right edge, which is what Arabic wants. Nothing here flips by hand.
///
/// `onTap` is only set while the panel is on hover, where tapping a card opens
/// the island. The gesture sits under the card's content, so the buttons and the
/// text field inside always get their own clicks.
struct CardShell<Content: View>: View {
    var title: String
    var trailing: String?
    var onTap: (() -> Void)? = nil
    @ViewBuilder var content: () -> Content

    private var palette: Palette { Palette.island }

    var body: some View {
        Group {
            if let onTap = onTap {
                card
                    .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .onTapGesture(perform: onTap)
            } else {
                card
            }
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(palette.secondaryText)

                Spacer(minLength: 0)

                if let trailing = trailing {
                    Text(trailing)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(palette.tertiaryText)
                }
            }

            content()

            Spacer(minLength: 0)
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(palette.cardFill)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(palette.hairline, lineWidth: 1)
        )
    }
}
