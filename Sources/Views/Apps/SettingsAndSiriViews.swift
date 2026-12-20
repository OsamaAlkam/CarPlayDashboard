import SwiftUI

struct SettingsAppView: View {
    @Environment(CarPlayStore.self) private var store

    var body: some View {
        @Bindable var bindableStore = store
        @Bindable var bindableNav = store.locationNav

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("CarPlay Settings")
                    .font(.title3.bold())

                // Select Applications to Appear on CarPlay
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("CarPlay Applications")
                            .font(.subheadline.bold())
                        Spacer()
                        Text("\(store.enabledExternalAppIDs.count) selected")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(store.allExternalApps) { app in
                            let isOn = store.enabledExternalAppIDs.contains(app.id)
                            Button {
                                store.toggleExternalApp(app.id)
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: app.icon)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .frame(width: 34, height: 34)
                                        .background(
                                            LinearGradient(colors: app.colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                                            in: RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        )
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(app.name)
                                            .font(.subheadline.bold())
                                            .lineLimit(1)
                                        Text(app.category)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                                        .font(.title3)
                                        .foregroundStyle(isOn ? Color.green : Color.secondary)
                                }
                                .padding(10)
                                .background(
                                    isOn ? Color.blue.opacity(0.18) : Color.primary.opacity(0.06),
                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(14)
                .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                HStack(spacing: 12) {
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

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Driver Side").font(.subheadline.bold())
                        Picker("Driver Side", selection: $bindableStore.driverSide) {
                            ForEach(DriverSide.allCases) { side in
                                Text(side.rawValue).tag(side)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(14)
                    .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

                // Driving toggles
                HStack(spacing: 12) {
                    Toggle("Keep Screen Awake While Driving", isOn: $bindableStore.keepScreenAwake)
                        .font(.subheadline.bold())
                        .padding(14)
                        .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    Toggle("Voice Navigation Guidance", isOn: $bindableNav.voiceGuidanceEnabled)
                        .font(.subheadline.bold())
                        .padding(14)
                        .background(.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }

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
                                .frame(height: 54)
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
            .padding(16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(.primary.opacity(0.12), lineWidth: 1))
    }
}
