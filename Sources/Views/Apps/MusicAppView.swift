import SwiftUI

struct MusicAppView: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        let media = store.media
        let progress = media.duration > 0 ? min(1.0, media.currentTime / media.duration) : 0

        HStack(spacing: 22) {
            // Left: Real Artwork + Playback Controls
            VStack(spacing: 14) {
                if let art = media.artwork {
                    Image(uiImage: art)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 170, height: 170)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .shadow(color: .black.opacity(0.35), radius: 16, y: 8)
                } else {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(LinearGradient(colors: [.pink, .orange], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 170, height: 170)
                        .overlay {
                            Image(systemName: "music.note")
                                .font(.system(size: 62, weight: .bold))
                                .foregroundStyle(.white.opacity(0.92))
                        }
                        .shadow(color: .black.opacity(0.35), radius: 16, y: 8)
                }

                VStack(spacing: 3) {
                    Text(media.title)
                        .font(.title3.bold())
                        .lineLimit(1)
                    Text(media.album.isEmpty ? media.artist : "\(media.artist) • \(media.album)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                if media.duration > 0 {
                    VStack(spacing: 4) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(.primary.opacity(0.14))
                                Capsule().fill(Color.pink).frame(width: geo.size.width * progress)
                            }
                        }
                        .frame(height: 6)

                        HStack {
                            Text(CarPlayStore.formatTime(media.currentTime))
                            Spacer()
                            Text(CarPlayStore.formatTime(media.duration))
                        }
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: 320)
                }

                HStack(spacing: 34) {
                    Button { media.previousTrack() } label: {
                        Image(systemName: "backward.fill").font(.title2)
                    }
                    Button { media.togglePlayPause() } label: {
                        Image(systemName: media.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 54))
                    }
                    Button { media.nextTrack() } label: {
                        Image(systemName: "forward.fill").font(.title2)
                    }
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity)

            // Right: Launch Real Music Sources
            VStack(alignment: .leading, spacing: 12) {
                Text("AUDIO SOURCES")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)

                Button {
                    if store.drivingLockEnabled, let url = URL(string: "https://music.apple.com") {
                        store.inAppWebTitle = "Apple Music"
                        store.inAppWebURL = url
                    } else {
                        media.openExternalApp("music://")
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "music.note")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                            .frame(width: 46, height: 46)
                            .background(LinearGradient(colors: [.pink, .red], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Apple Music").font(.subheadline.bold())
                            Text("Open library & playlists").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    if let spotify = store.allExternalApps.first(where: { $0.id == "spotify" }) {
                        store.launchApp(spotify)
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "waveform.circle.fill")
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                            .frame(width: 46, height: 46)
                            .background(Color(red: 0.11, green: 0.73, blue: 0.33), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Spotify").font(.subheadline.bold())
                            Text("Open Spotify app").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)

                Spacer()
            }
            .frame(maxWidth: .infinity)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
        .onAppear { media.refresh() }
    }
}
