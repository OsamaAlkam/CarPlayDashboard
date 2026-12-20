import SwiftUI
import MapKit

struct DashboardView: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        GeometryReader { geo in
            let isCompact = geo.size.width < 680

            HStack(spacing: 14) {
                // Left: Live MapKit Card
                DashboardMapCard()
                    .frame(width: isCompact ? geo.size.width * 0.54 : geo.size.width * 0.58)

                // Right: Stacked Quick Destinations + Now Playing
                VStack(spacing: 14) {
                    QuickDestinationsCard()
                    NowPlayingWidgetCard()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

private struct DashboardMapCard: View {
    @Environment(CarPlayStore.self) private var store
    @State private var cameraPosition: MapCameraPosition = .automatic

    var body: some View {
        ZStack {
            Map(position: $cameraPosition) {
                Marker(store.selectedDestination.name, coordinate: store.selectedDestination.coordinate)
                    .tint(store.selectedDestination.tint)
            }
            .mapStyle(.standard(elevation: .realistic))
            .onChange(of: store.selectedDestinationID, initial: true) { _, _ in
                let region = MKCoordinateRegion(
                    center: store.selectedDestination.coordinate,
                    span: MKCoordinateSpan(latitudeDelta: 0.035, longitudeDelta: 0.035)
                )
                cameraPosition = .region(region)
            }

            VStack {
                // Turn-by-Turn Banner
                HStack(spacing: 10) {
                    Image(systemName: "arrow.turn.up.right")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Color.green, in: RoundedRectangle(cornerRadius: 11, style: .continuous))

                    VStack(alignment: .leading, spacing: 1) {
                        Text("350 m")
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                        Text(store.selectedDestination.street)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.82))
                            .lineLimit(1)
                    }
                    Spacer()
                    Button("Expand") {
                        store.activeRoute = .maps
                    }
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(.white.opacity(0.16), in: Capsule())
                }
                .padding(10)
                .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(12)

                Spacer()

                // ETA Footer
                HStack {
                    HStack(spacing: 8) {
                        Text("\(store.selectedDestination.etaMinutes) min")
                            .font(.headline.bold())
                            .foregroundStyle(.green)
                        Text(String(format: "%.1f km", store.selectedDestination.distanceKm))
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.black.opacity(0.75), in: Capsule())

                    Spacer()
                }
                .padding(12)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.14), lineWidth: 1))
    }
}

private struct QuickDestinationsCard: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Quick Destinations", systemImage: "mappin.and.ellipse")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Spacer()
                Text("To: \(store.selectedDestination.name)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 8) {
                ForEach(store.destinations.prefix(3)) { dest in
                    Button {
                        store.selectDestination(dest.id)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: dest.icon)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(dest.tint)
                            Text(dest.name)
                                .font(.caption.bold())
                                .lineLimit(1)
                            Text("\(dest.etaMinutes) min")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
    }
}

private struct NowPlayingWidgetCard: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        let track = store.currentTrack
        let progress = min(1.0, store.currentTime / max(1, track.duration))

        VStack(spacing: 12) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(LinearGradient(colors: track.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 58, height: 58)
                    .overlay {
                        Image(systemName: "music.note")
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                    }

                VStack(alignment: .leading, spacing: 2) {
                    Text("NOW PLAYING")
                        .font(.caption2.bold())
                        .foregroundStyle(.pink)
                    Text(track.title)
                        .font(.headline.bold())
                        .lineLimit(1)
                    Text("\(track.artist) • \(track.album)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer()
            }

            VStack(spacing: 4) {
                GeometryReader { bar in
                    ZStack(alignment: .leading) {
                        Capsule().fill(.primary.opacity(0.14))
                        Capsule().fill(Color.pink).frame(width: bar.size.width * progress)
                    }
                }
                .frame(height: 5)

                HStack {
                    Text(CarPlayStore.formatTime(store.currentTime))
                    Spacer()
                    Text(CarPlayStore.formatTime(track.duration))
                }
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
            }

            HStack(spacing: 28) {
                Button { store.previousTrack() } label: {
                    Image(systemName: "backward.fill").font(.title3)
                }
                Button { store.isPlaying.toggle() } label: {
                    Image(systemName: store.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 40))
                }
                Button { store.nextTrack() } label: {
                    Image(systemName: "forward.fill").font(.title3)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
    }
}
