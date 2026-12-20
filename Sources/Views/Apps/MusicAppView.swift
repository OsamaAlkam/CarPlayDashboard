import SwiftUI

struct MusicAppView: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        let track = store.currentTrack
        let progress = min(1.0, store.currentTime / max(1, track.duration))

        HStack(spacing: 20) {
            // Left: Now Playing Artwork & Controls
            VStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(LinearGradient(colors: track.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 170, height: 170)
                    .overlay {
                        Image(systemName: "music.note")
                            .font(.system(size: 64, weight: .bold))
                            .foregroundStyle(.white.opacity(0.92))
                    }
                    .shadow(color: .black.opacity(0.35), radius: 16, y: 8)

                VStack(spacing: 3) {
                    Text(track.title)
                        .font(.title2.bold())
                        .lineLimit(1)
                    Text("\(track.artist) • \(track.album)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                VStack(spacing: 5) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(.primary.opacity(0.14))
                            Capsule().fill(Color.pink).frame(width: geo.size.width * progress)
                        }
                    }
                    .frame(height: 6)

                    HStack {
                        Text(CarPlayStore.formatTime(store.currentTime))
                        Spacer()
                        Text(CarPlayStore.formatTime(track.duration))
                    }
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                }
                .frame(maxWidth: 320)

                HStack(spacing: 32) {
                    Button { store.previousTrack() } label: {
                        Image(systemName: "backward.fill").font(.title2)
                    }
                    Button { store.isPlaying.toggle() } label: {
                        Image(systemName: store.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 54))
                    }
                    Button { store.nextTrack() } label: {
                        Image(systemName: "forward.fill").font(.title2)
                    }
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity)

            // Right: Up Next Playlist
            VStack(alignment: .leading, spacing: 10) {
                Text("UP NEXT — DRIVING MIX")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)

                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(Array(store.tracks.enumerated()), id: \.element.id) { idx, item in
                            Button {
                                store.currentTrackIndex = idx
                                store.currentTime = 0
                                store.isPlaying = true
                            } label: {
                                HStack(spacing: 12) {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(LinearGradient(colors: item.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 44, height: 44)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.title)
                                            .font(.subheadline.bold())
                                            .lineLimit(1)
                                        Text(item.artist)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(CarPlayStore.formatTime(item.duration))
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                                .padding(10)
                                .background(
                                    idx == store.currentTrackIndex ? Color.pink.opacity(0.22) : Color.primary.opacity(0.08),
                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
    }
}
