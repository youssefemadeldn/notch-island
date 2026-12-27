import SwiftUI

/// المشغل: what is playing right now.
struct PlayerCard: View {
    var track: PlayerTrack
    var compact: Bool

    private var palette: Palette { Palette.island }

    var body: some View {
        CardShell(title: "المشغل", trailing: nil) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    artwork

                    VStack(alignment: .leading, spacing: 2) {
                        Text(track.title)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(palette.primaryText)
                            .lineLimit(1)

                        Text(track.artist)
                            .font(.system(size: 10))
                            .foregroundStyle(palette.secondaryText)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 0)
                }

                Spacer(minLength: 0)

                progressRow

                HStack(spacing: 16) {
                    Image(systemName: "backward.fill")
                    Image(systemName: "pause.fill")
                    Image(systemName: "forward.fill")
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(palette.primaryText)
            }
        }
    }

    private var artwork: some View {
        let side: CGFloat = compact ? 34 : 42

        return RoundedRectangle(cornerRadius: 9, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        IslandAccent.green.opacity(0.85),
                        Color(red: 0.09, green: 0.34, blue: 0.18)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: side, height: side)
            .overlay(
                Image(systemName: "waveform")
                    .font(.system(size: compact ? 12 : 15, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.9))
            )
    }

    private var progressRow: some View {
        VStack(alignment: .leading, spacing: 3) {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.10))

                    Capsule()
                        .fill(IslandAccent.green)
                        .frame(width: proxy.size.width * min(1, max(0, track.progress)))
                }
            }
            .frame(height: 3)

            HStack(spacing: 4) {
                Text(track.position)
                Spacer(minLength: 0)
                Text(track.duration)
            }
            .font(.system(size: 8, weight: .medium))
            .foregroundStyle(palette.tertiaryText)
        }
    }
}
