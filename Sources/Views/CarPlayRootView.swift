import SwiftUI
import WebKit

struct CarPlayRootView: View {
    @Environment(CarPlayStore.self) private var store
    @State private var currentTime = Date()

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: store.wallpaper.gradientColors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            HStack(spacing: 0) {
                if store.driverSide == .left {
                    CarPlayDockView(currentTime: currentTime)
                }

                ZStack {
                    if let webURL = store.inAppWebURL {
                        InAppCarPlayWebContainer(title: store.inAppWebTitle ?? "App", url: webURL) {
                            store.inAppWebURL = nil
                        }
                        .padding(12)
                    } else {
                        activeContent
                            .padding(12)
                    }

                    if let toast = store.toastMessage {
                        VStack {
                            Text(toast)
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 9)
                                .background(.ultraThinMaterial, in: Capsule())
                                .overlay(Capsule().stroke(.white.opacity(0.18), lineWidth: 1))
                                .shadow(radius: 10)
                            Spacer()
                        }
                        .padding(.top, 12)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                if store.driverSide == .right {
                    CarPlayDockView(currentTime: currentTime)
                }
            }
        }
        .defersSystemGestures(on: store.drivingLockEnabled ? .all : [])
        .animation(.spring(response: 0.28, dampingFraction: 0.86), value: store.activeRoute)
        .animation(.easeInOut(duration: 0.2), value: store.toastMessage)
        .onReceive(timer) { now in
            currentTime = now
            store.refreshHardwareAndMedia()
        }
    }

    @ViewBuilder
    private var activeContent: some View {
        switch store.activeRoute {
        case .dashboard: DashboardView()
        case .appGrid:   AppGridView()
        case .maps:      MapsAppView()
        case .music:     MusicAppView()
        case .phone:     PhoneAppView()
        case .calendar:  CalendarAppView()
        case .settings:  SettingsAppView()
        }
    }
}

struct CarPlayDockView: View {
    @Environment(CarPlayStore.self) private var store
    let currentTime: Date

    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm"
        return formatter.string(from: currentTime)
    }

    private var batterySymbol: String {
        if store.isCharging { return "battery.100percent.bolt" }
        let lvl = store.batteryLevel
        if lvl < 0 { return "battery.100percent" }
        if lvl > 0.75 { return "battery.100percent" }
        if lvl > 0.50 { return "battery.75percent" }
        if lvl > 0.25 { return "battery.50percent" }
        return "battery.25percent"
    }

    private var batteryColor: Color {
        if store.isCharging { return .green }
        if store.batteryLevel >= 0 && store.batteryLevel <= 0.2 { return .red }
        return .green
    }

    var body: some View {
        VStack(spacing: 12) {
            // Live Clock + Real Battery
            VStack(spacing: 4) {
                Text(timeString)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .monospacedDigit()

                HStack(spacing: 3) {
                    Image(systemName: batterySymbol)
                        .font(.system(size: 13))
                        .foregroundStyle(batteryColor)
                    if store.batteryLevel >= 0 {
                        Text("\(Int(store.batteryLevel * 100))%")
                            .font(.system(size: 10, weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.top, 6)

            Spacer()

            // Pinned Recent Apps
            VStack(spacing: 14) {
                DockAppButton(icon: "location.north.fill", colors: [.green, .teal], route: .maps)
                DockAppButton(icon: "music.note", colors: [.pink, .red], route: .music)
                DockAppButton(icon: "phone.fill", colors: [.green, Color(red: 0.1, green: 0.72, blue: 0.35)], route: .phone)
            }

            Spacer()

            // Driving Lock Toggle + Dashboard / App Grid Toggle
            VStack(spacing: 8) {
                Button {
                    store.drivingLockEnabled.toggle()
                    store.showToast(store.drivingLockEnabled ? "Driving Lock ON (Stay in CarPlay)" : "Driving Lock OFF")
                } label: {
                    Image(systemName: store.drivingLockEnabled ? "lock.fill" : "lock.open.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(store.drivingLockEnabled ? .green : .secondary)
                        .frame(width: 44, height: 34)
                        .background(.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    store.inAppWebURL = nil
                    store.activeRoute = (store.activeRoute == .dashboard) ? .appGrid : .dashboard
                } label: {
                    Image(systemName: store.activeRoute == .dashboard ? "square.grid.3x3.fill" : "rectangle.split.2x1.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .frame(width: 50, height: 46)
                        .background(.primary.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 6)
        }
        .frame(width: 82)
        .frame(maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .overlay(alignment: store.driverSide == .left ? .trailing : .leading) {
            Rectangle()
                .fill(.primary.opacity(0.12))
                .frame(width: 1)
        }
    }
}

private struct DockAppButton: View {
    @Environment(CarPlayStore.self) private var store
    let icon: String
    let colors: [Color]
    let route: CarPlayRoute

    var body: some View {
        Button {
            store.inAppWebURL = nil
            store.activeRoute = route
        } label: {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 50, height: 50)
                .background(
                    LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 13, style: .continuous)
                )
                .shadow(color: .black.opacity(0.25), radius: 6, y: 3)
        }
        .buttonStyle(.plain)
    }
}

private struct InAppCarPlayWebContainer: View {
    let title: String
    let url: URL
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .font(.subheadline.bold())
                Spacer()
                Button("Close") {
                    onClose()
                }
                .font(.caption.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(Color.red, in: Capsule())
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)

            CarPlayEmbeddedWebView(url: url)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.14), lineWidth: 1))
    }
}

private struct CarPlayEmbeddedWebView: UIViewRepresentable {
    let url: URL

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Safari/605.1.15"
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if webView.url == nil {
            webView.load(URLRequest(url: url))
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let scheme = navigationAction.request.url?.scheme?.lowercased(),
                  scheme == "http" || scheme == "https" else {
                // Block redirects to native iPhone apps (spotify://, youtube://, whatsapp://, itms-apps://, etc.)
                decisionHandler(.cancel)
                return
            }
            decisionHandler(.allow)
        }
    }
}
