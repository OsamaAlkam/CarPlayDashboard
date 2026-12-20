import SwiftUI
import MapKit

struct MapsAppView: View {
    @Environment(CarPlayStore.self) private var store
    @State private var cameraPosition: MapCameraPosition = .userLocation(followsHeading: true, fallback: .automatic)
    @State private var showSearchPanel = false

    private let categories = ["Gas Station", "Coffee", "Restaurant", "Parking", "Hospital"]

    var body: some View {
        @Bindable var nav = store.locationNav

        ZStack {
            Map(position: $cameraPosition) {
                UserAnnotation()
                if let route = nav.activeRoute {
                    MapPolyline(route.polyline)
                        .stroke(.blue, lineWidth: 8)
                }
                if let dest = nav.destinationItem {
                    Marker(dest.name ?? "Destination", coordinate: dest.placemark.coordinate)
                        .tint(.red)
                }
                ForEach(nav.searchResults, id: \.self) { item in
                    Marker(item.name ?? "Place", coordinate: item.placemark.coordinate)
                        .tint(.orange)
                }
            }
            .mapStyle(.standard(elevation: .realistic))
            .mapControls {
                MapUserLocationButton()
                MapCompass()
            }

            // Overlay UI
            HStack(alignment: .top, spacing: 10) {
                // Left Search & Results Drawer
                if showSearchPanel || !nav.searchResults.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            TextField("Search destination...", text: $nav.searchQuery)
                                .textFieldStyle(.plain)
                                .submitLabel(.search)
                                .onSubmit {
                                    Task { await nav.searchPlaces(query: nav.searchQuery) }
                                }
                            Button {
                                Task { await nav.searchPlaces(query: nav.searchQuery) }
                            } label: {
                                Image(systemName: "magnifyingglass")
                                    .font(.subheadline.bold())
                            }
                            Button {
                                showSearchPanel = false
                                nav.searchResults = []
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(10)
                        .background(.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        // Quick categories
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(categories, id: \.self) { cat in
                                    Button(cat) {
                                        nav.searchQuery = cat
                                        Task { await nav.searchPlaces(query: cat) }
                                    }
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.2), in: Capsule())
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        if nav.isSearching {
                            ProgressView("Searching...")
                                .font(.caption)
                                .padding(.vertical, 8)
                        } else if let err = nav.routeError {
                            Text(err)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }

                        ScrollView {
                            VStack(spacing: 6) {
                                ForEach(nav.searchResults.prefix(8), id: \.self) { item in
                                    Button {
                                        Task {
                                            await nav.navigate(to: item)
                                            showSearchPanel = false
                                            nav.searchResults = []
                                            if let rect = nav.activeRoute?.polyline.boundingMapRect {
                                                cameraPosition = .rect(rect.insetBy(dx: -rect.size.width * 0.2, dy: -rect.size.height * 0.2))
                                            }
                                        }
                                    } label: {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.name ?? "Unknown Place")
                                                .font(.subheadline.bold())
                                                .lineLimit(1)
                                            if let subtitle = item.placemark.title {
                                                Text(subtitle)
                                                    .font(.caption2)
                                                    .foregroundStyle(.secondary)
                                                    .lineLimit(1)
                                            }
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(10)
                                        .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(12)
                    .frame(width: 280)
                    .frame(maxHeight: .infinity)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }

                // Right / Main Turn-by-Turn & Controls
                VStack {
                    HStack(alignment: .top, spacing: 10) {
                        if nav.activeRoute != nil {
                            HStack(spacing: 10) {
                                Image(systemName: "arrow.turn.up.right")
                                    .font(.title3.bold())
                                    .foregroundStyle(.white)
                                    .frame(width: 42, height: 42)
                                    .background(Color.green, in: RoundedRectangle(cornerRadius: 11, style: .continuous))

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(nav.formattedNextStepDistance)
                                        .font(.headline.bold())
                                        .foregroundStyle(.white)
                                    Text(nav.currentStepInstruction)
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.88))
                                        .lineLimit(2)
                                }
                            }
                            .padding(10)
                            .background(.black.opacity(0.82), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            Button {
                                showSearchPanel.toggle()
                            } label: {
                                Label("Search", systemImage: "magnifyingglass")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 9)
                                    .background(Color.blue, in: Capsule())
                            }
                            .buttonStyle(.plain)

                            Button {
                                nav.voiceGuidanceEnabled.toggle()
                                store.showToast(nav.voiceGuidanceEnabled ? "Voice guidance On" : "Voice guidance Muted")
                            } label: {
                                Image(systemName: nav.voiceGuidanceEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .padding(9)
                                    .background(.black.opacity(0.8), in: Circle())
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Spacer()

                    HStack {
                        if nav.activeRoute != nil {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(nav.formattedETA)
                                        .font(.headline.bold())
                                        .foregroundStyle(.green)
                                    Text("\(nav.formattedTotalDistance) • \(nav.arrivalTimeString)")
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.82))
                                }

                                Button("End") {
                                    nav.stopNavigation()
                                }
                                .font(.caption.bold())
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Color.red, in: Capsule())
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(.black.opacity(0.82), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }

                        Spacer()

                        HStack(spacing: 4) {
                            Text("\(nav.speedKmh)")
                                .font(.headline.bold().monospacedDigit())
                                .foregroundStyle(.white)
                            Text("km/h")
                                .font(.caption2.bold())
                                .foregroundStyle(.white.opacity(0.75))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.black.opacity(0.82), in: Capsule())
                    }
                }
            }
            .padding(12)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.14), lineWidth: 1))
    }
}
