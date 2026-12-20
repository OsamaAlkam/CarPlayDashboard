import SwiftUI

struct AppGridView: View {
    @Environment(CarPlayStore.self) private var store

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 20), count: 4)

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("Applications")
                        .font(.headline.bold())
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button {
                        store.activeRoute = .settings
                    } label: {
                        Label("Add / Customize Apps", systemImage: "plus.circle.fill")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Color.blue, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 8)

                LazyVGrid(columns: columns, spacing: 22) {
                    // Built-in CarPlay Apps
                    AppTile(title: "Maps", icon: "location.north.fill", colors: [.green, .teal]) {
                        store.activeRoute = .maps
                    }
                    AppTile(title: "Music", icon: "music.note", colors: [.pink, .red]) {
                        store.activeRoute = .music
                    }
                    AppTile(title: "Phone", icon: "phone.fill", colors: [.green, Color(red: 0.1, green: 0.7, blue: 0.35)]) {
                        store.activeRoute = .phone
                    }
                    AppTile(title: "Calendar", icon: "calendar", colors: [.red, .orange]) {
                        store.activeRoute = .calendar
                    }

                    // User-Selected External iPhone Apps
                    ForEach(store.enabledExternalApps) { app in
                        AppTile(title: app.name, icon: app.icon, colors: app.colors) {
                            if app.id == "gmaps" {
                                store.mapProvider = .google
                                store.activeRoute = .dashboard
                            } else {
                                store.media.openExternalApp(app.scheme)
                            }
                        }
                    }

                    // Settings (always accessible)
                    AppTile(title: "Settings", icon: "gearshape.fill", colors: [.gray, Color(white: 0.35)]) {
                        store.activeRoute = .settings
                    }
                }
                .padding(.vertical, 6)
            }
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 8)
        }
    }
}

private struct AppTile: View {
    let title: String
    let icon: String
    let colors: [Color]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 68, height: 68)
                    .background(
                        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 17, style: .continuous)
                    )
                    .shadow(color: .black.opacity(0.28), radius: 8, y: 4)

                Text(title)
                    .font(.footnote.weight(.medium))
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
    }
}
