import SwiftUI

struct SettingsAppView: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        @Bindable var bindableStore = store

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("CarPlay Settings")
                    .font(.title3.bold())

                // Appearance
                VStack(alignment: .leading, spacing: 8) {
                    Text("Appearance").font(.subheadline.bold())
                    Picker("Appearance", selection: $bindableStore.isDarkMode) {
                        Text("Always Dark").tag(true)
                        Text("Light Mode").tag(false)
                    }
                    .pickerStyle(.segmented)
                }
                .padding(14)
                .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                // Driver Side
                VStack(alignment: .leading, spacing: 8) {
                    Text("Driver Side (Dock Position)").font(.subheadline.bold())
                    Picker("Driver Side", selection: $bindableStore.driverSide) {
                        ForEach(DriverSide.allCases) { side in
                            Text(side.rawValue).tag(side)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding(14)
                .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                // Wallpapers
                VStack(alignment: .leading, spacing: 10) {
                    Text("Wallpaper").font(.subheadline.bold())
                    HStack(spacing: 10) {
                        ForEach(WallpaperStyle.allCases) { wp in
                            Button {
                                store.wallpaper = wp
                                if wp == .daylight { store.isDarkMode = false }
                            } label: {
                                ZStack(alignment: .bottomLeading) {
                                    LinearGradient(colors: wp.gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                                    Text(wp.rawValue)
                                        .font(.caption.bold())
                                        .foregroundStyle(wp == .daylight ? .black : .white)
                                        .padding(8)
                                }
                                .frame(height: 60)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(store.wallpaper == wp ? Color.blue : Color.clear, lineWidth: 3)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(14)
                .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(18)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
    }
}

struct SiriOverlayView: View {
    @Environment(CarPlayStore.self) private var store
    @State private var pulse = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.65)
                .ignoresSafeArea()
                .onTapGesture { store.showSiriOverlay = false }

            VStack(spacing: 16) {
                Circle()
                    .fill(
                        AngularGradient(
                            colors: [.cyan, .blue, .pink, .teal, .cyan],
                            center: .center
                        )
                    )
                    .frame(width: 78, height: 78)
                    .scaleEffect(pulse ? 1.12 : 0.96)
                    .blur(radius: 1.5)
                    .shadow(color: .cyan.opacity(0.7), radius: 24)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                            pulse = true
                        }
                    }

                Text("\"What can I help you with?\"")
                    .font(.title3.bold())
                    .foregroundStyle(.white)

                HStack(spacing: 10) {
                    SiriChip("Navigate to Coffee") {
                        store.showSiriOverlay = false
                        store.selectDestination("coffee")
                        store.activeRoute = .maps
                    }
                    SiriChip("Call Mom") {
                        store.showSiriOverlay = false
                        store.startCall(to: "Mom")
                    }
                    SiriChip("Next Song") {
                        store.showSiriOverlay = false
                        store.nextTrack()
                    }
                    SiriChip("Toggle Theme") {
                        store.showSiriOverlay = false
                        store.isDarkMode.toggle()
                    }
                }

                Button("Dismiss") {
                    store.showSiriOverlay = false
                }
                .font(.caption.bold())
                .foregroundStyle(.white.opacity(0.85))
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(.white.opacity(0.14), in: Capsule())
                .buttonStyle(.plain)
                .padding(.top, 6)
            }
            .padding(24)
        }
    }
}

private struct SiriChip: View {
    let title: String
    let action: () -> Void
    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(title, action: action)
            .font(.caption.bold())
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(.white.opacity(0.18), in: Capsule())
            .buttonStyle(.plain)
    }
}
