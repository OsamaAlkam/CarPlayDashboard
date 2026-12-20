import SwiftUI
import MapKit
import WebKit

struct DashboardView: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        GeometryReader { geo in
            let isCompact = geo.size.width < 680

            HStack(spacing: 12) {
                // Left: Real Live GPS + Apple Maps OR Google Maps Half-Screen Card
                DashboardLiveMapCard()
                    .frame(width: isCompact ? geo.size.width * 0.54 : geo.size.width * 0.58)

                // Right: User-Selectable Half-Screen Panel
                RightHalfPanelView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

private struct RightHalfPanelView: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        VStack(spacing: 10) {
            // 1-Tap Panel Switcher Bar
            HStack(spacing: 4) {
                ForEach(RightPanelMode.allCases) { mode in
                    let active = store.rightPanelMode == mode
                    Button {
                        store.rightPanelMode = mode
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: mode.icon)
                                .font(.system(size: 11, weight: .semibold))
                            Text(mode.rawValue)
                                .font(.caption2.bold())
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .foregroundStyle(active ? .white : .secondary)
                        .background(active ? Color.blue : Color.clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))

            // Selected Right-Half Content
            switch store.rightPanelMode {
            case .split:
                VStack(spacing: 10) {
                    QuickNearbySearchCard()
                    RealNowPlayingCard()
                }
            case .music:
                RealNowPlayingCard()
            case .phone:
                CompactPhoneWidgetCard()
            case .apps:
                CompactAppsWidgetCard()
            case .calendar:
                CompactCalendarWidgetCard()
            }
        }
    }
}

private struct CompactPhoneWidgetCard: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Quick Call", systemImage: "phone.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.green)
                Spacer()
                Button("Keypad") {
                    store.activeRoute = .phone
                }
                .font(.caption.bold())
                .foregroundStyle(.blue)
            }

            if store.pim.contacts.isEmpty {
                VStack(spacing: 8) {
                    Text(store.pim.contactsError ?? "Tap Reload to load your iPhone contacts.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Load Contacts") {
                        store.pim.loadContacts()
                    }
                    .font(.caption.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.primary.opacity(0.12), in: Capsule())
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 6) {
                        ForEach(store.pim.contacts.prefix(15)) { contact in
                            Button {
                                store.pim.placeRealCall(phoneNumber: contact.phoneNumber)
                            } label: {
                                HStack(spacing: 10) {
                                    Text(contact.initials)
                                        .font(.caption.bold())
                                        .foregroundStyle(.white)
                                        .frame(width: 32, height: 32)
                                        .background(Color.blue.gradient, in: Circle())
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(contact.fullName).font(.caption.bold()).lineLimit(1)
                                        Text(contact.phoneNumber).font(.caption2).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "phone.fill")
                                        .font(.caption2)
                                        .foregroundStyle(.green)
                                }
                                .padding(8)
                                .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
        .onAppear {
            if store.pim.contacts.isEmpty { store.pim.loadContacts() }
        }
    }
}

private struct CompactAppsWidgetCard: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Quick Apps", systemImage: "square.grid.2x2.fill")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Customize") {
                    store.activeRoute = .settings
                }
                .font(.caption.bold())
                .foregroundStyle(.blue)
            }

            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(store.enabledExternalApps) { app in
                        Button {
                            store.launchApp(app)
                        } label: {
                            VStack(spacing: 5) {
                                Image(systemName: app.icon)
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 46, height: 46)
                                    .background(
                                        LinearGradient(colors: app.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    )
                                Text(app.name)
                                    .font(.caption2.weight(.medium))
                                    .lineLimit(1)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
    }
}

private struct CompactCalendarWidgetCard: View {
    @Environment(CarPlayStore.self) private var store

    private func formatEventTime(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "E, h:mm a"
        return f.string(from: date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Upcoming Events", systemImage: "calendar")
                .font(.caption.bold())
                .foregroundStyle(.red)

            if store.pim.events.isEmpty {
                Text("No upcoming events in the next 3 days.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(store.pim.events.prefix(6)) { ev in
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 3).fill(Color.blue).frame(width: 4, height: 32)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(ev.title).font(.caption.bold()).lineLimit(1)
                                    Text(formatEventTime(ev.startDate)).font(.caption2).foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .padding(8)
                            .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
        .onAppear { store.pim.loadCalendarEvents() }
    }
}

private struct GoogleMapsWebView: UIViewRepresentable {
    let latitude: Double
    let longitude: Double

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.scrollView.bounces = false
        webView.isOpaque = false
        webView.backgroundColor = .clear
        loadLocation(in: webView)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if webView.url == nil {
            loadLocation(in: webView)
        }
    }

    private func loadLocation(in webView: WKWebView) {
        let urlString = String(format: "https://www.google.com/maps/@%.6f,%.6f,15z", latitude, longitude)
        if let url = URL(string: urlString) {
            webView.load(URLRequest(url: url))
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let scheme = navigationAction.request.url?.scheme?.lowercased(),
                  scheme == "http" || scheme == "https" else {
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }
    }
}

private struct DashboardLiveMapCard: View {
    @Environment(CarPlayStore.self) private var store
    @State private var cameraPosition: MapCameraPosition = .userLocation(followsHeading: true, fallback: .automatic)

    var body: some View {
        let nav = store.locationNav

        ZStack {
            if store.mapProvider == .google {
                GoogleMapsWebView(
                    latitude: nav.userLocation?.coordinate.latitude ?? 31.9539,
                    longitude: nav.userLocation?.coordinate.longitude ?? 35.9106
                )
            } else {
                Map(position: $cameraPosition) {
                    UserAnnotation()
                    if let route = nav.activeRoute {
                        MapPolyline(route.polyline)
                            .stroke(.blue, lineWidth: 7)
                    }
                    if let dest = nav.destinationItem {
                        Marker(dest.name ?? "Destination", coordinate: dest.placemark.coordinate)
                            .tint(.red)
                    }
                }
                .mapStyle(.standard(elevation: .realistic))
            }

            VStack {
                // Top Banner: Real Turn-by-Turn or Live GPS + Apple/Google Toggle
                HStack(spacing: 8) {
                    if store.mapProvider == .apple && nav.activeRoute != nil {
                        Image(systemName: "arrow.turn.up.right")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(Color.green, in: RoundedRectangle(cornerRadius: 11, style: .continuous))

                        VStack(alignment: .leading, spacing: 1) {
                            Text(nav.formattedNextStepDistance)
                                .font(.headline.bold())
                                .foregroundStyle(.white)
                            Text(nav.currentStepInstruction)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.85))
                                .lineLimit(1)
                        }
                    } else {
                        Image(systemName: store.mapProvider == .google ? "map.fill" : "location.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 34, height: 34)
                            .background(store.mapProvider == .google ? Color.green : Color.blue, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                        Text(store.mapProvider.rawValue)
                            .font(.subheadline.bold())
                            .foregroundStyle(.white)
                    }
                    Spacer()

                    Button(store.mapProvider == .google ? "Apple" : "Google") {
                        store.mapProvider = (store.mapProvider == .google) ? .apple : .google
                    }
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.2), in: Capsule())

                    if store.mapProvider == .apple {
                        Button("Expand") {
                            store.activeRoute = .maps
                        }
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(.white.opacity(0.18), in: Capsule())
                    }
                }
                .padding(9)
                .background(.black.opacity(0.78), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(10)

                Spacer()

                // Bottom Bar: Live GPS Speed + Real ETA
                HStack {
                    if nav.activeRoute != nil {
                        HStack(spacing: 8) {
                            Text(nav.formattedETA)
                                .font(.headline.bold())
                                .foregroundStyle(.green)
                            Text("\(nav.formattedTotalDistance) • \(nav.arrivalTimeString)")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.85))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.black.opacity(0.78), in: Capsule())
                    }

                    Spacer()

                    // Real GPS Speedometer
                    HStack(spacing: 4) {
                        Text("\(nav.speedKmh)")
                            .font(.headline.bold().monospacedDigit())
                            .foregroundStyle(.white)
                        Text("km/h")
                            .font(.caption2.bold())
                            .foregroundStyle(.white.opacity(0.75))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(.black.opacity(0.78), in: Capsule())
                }
                .padding(10)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.white.opacity(0.14), lineWidth: 1))
    }
}

private struct QuickNearbySearchCard: View {
    @Environment(CarPlayStore.self) private var store

    private let quickQueries: [(label: String, query: String, icon: String, tint: Color)] = [
        ("Fuel", "Gas Station", "fuelpump.fill", .red),
        ("Coffee", "Coffee", "cup.and.saucer.fill", .orange),
        ("Parking", "Parking", "parkingsign.circle.fill", .blue)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Find Nearby", systemImage: "magnifyingglass")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Search") {
                    store.activeRoute = .maps
                }
                .font(.caption.bold())
                .foregroundStyle(.blue)
            }

            HStack(spacing: 8) {
                ForEach(quickQueries, id: \.label) { item in
                    Button {
                        store.activeRoute = .maps
                        store.locationNav.searchQuery = item.query
                        Task {
                            await store.locationNav.searchPlaces(query: item.query)
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: item.icon)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(item.tint)
                            Text(item.label)
                                .font(.caption.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
    }
}

private struct RealNowPlayingCard: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        let media = store.media
        let progress = media.duration > 0 ? min(1.0, media.currentTime / media.duration) : 0

        VStack(spacing: 10) {
            HStack(spacing: 12) {
                if let art = media.artwork {
                    Image(uiImage: art)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                } else {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(LinearGradient(colors: [.pink, .orange], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 56, height: 56)
                        .overlay {
                            Image(systemName: "music.note")
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                        }
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("NOW PLAYING")
                        .font(.caption2.bold())
                        .foregroundStyle(.pink)
                    Text(media.title)
                        .font(.headline.bold())
                        .lineLimit(1)
                    Text(media.artist)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer()
            }

            if media.duration > 0 {
                VStack(spacing: 3) {
                    GeometryReader { bar in
                        ZStack(alignment: .leading) {
                            Capsule().fill(.primary.opacity(0.14))
                            Capsule().fill(Color.pink).frame(width: bar.size.width * progress)
                        }
                    }
                    .frame(height: 5)

                    HStack {
                        Text(CarPlayStore.formatTime(media.currentTime))
                        Spacer()
                        Text(CarPlayStore.formatTime(media.duration))
                    }
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
                }
            }

            HStack(spacing: 28) {
                Button { media.previousTrack() } label: {
                    Image(systemName: "backward.fill").font(.title3)
                }
                Button { media.togglePlayPause() } label: {
                    Image(systemName: media.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 40))
                }
                Button { media.nextTrack() } label: {
                    Image(systemName: "forward.fill").font(.title3)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
    }
}
