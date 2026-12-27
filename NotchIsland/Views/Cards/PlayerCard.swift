import SwiftUI

/// المشغل: what is playing right now.
///
/// The track is still fixed, but the transport is real state: the middle button
/// toggles play and pause and the icon follows it. The two skip buttons are
/// drawn muted because there is nothing to skip to yet.
struct PlayerCard: View {
    var track: PlayerTrack
    var isPlaying: Bool
    var onTogglePlayback: () -> Void
    var compact: Bool
    var onTap: (() -> Void)? = nil

    /// The island is right-to-left, and the arrows follow it rather than being
    /// flipped by hand. See `TransportGlyph`.
    @Environment(\.layoutDirection) private var layoutDirection

    private var palette: Palette { Palette.island }

    var body: some View {
        CardShell(title: "المشغل", trailing: isPlaying ? "يشتغل" : "متوقف", onTap: onTap) {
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
                    Image(systemName: TransportGlyph.previous(in: layoutDirection))
                        .foregroundStyle(palette.tertiaryText)

                    Button(action: onTogglePlayback) {
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                            .foregroundStyle(palette.primaryText)
                            .frame(width: 24, height: 24)
                            .background(
                                Circle().fill(palette.cardRaised)
                            )
                    }
                    .buttonStyle(.plain)
                    .help(isPlaying ? "إيقاف مؤقت" : "تشغيل")

                    Image(systemName: TransportGlyph.next(in: layoutDirection))
                        .foregroundStyle(palette.tertiaryText)
                }
                .font(.system(size: 11, weight: .semibold))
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
