import SwiftUI

struct AppGridView: View {
    @Environment(CarPlayStore.self) private var store

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 24), count: 4)

    var body: some View {
        VStack {
            Spacer()
            LazyVGrid(columns: columns, spacing: 26) {
                AppTile(title: "Maps", icon: "location.north.fill", colors: [.green, .teal]) {
                    store.activeRoute = .maps
                }
                AppTile(title: "Music", icon: "music.note", colors: [.pink, .red]) {
                    store.activeRoute = .music
                }
                AppTile(title: "Phone", icon: "phone.fill", colors: [.green, Color(red: 0.1, green: 0.7, blue: 0.35)]) {
                    store.activeRoute = .phone
                }
                AppTile(title: "Messages", icon: "message.fill", colors: [.mint, .green], badgeCount: store.messages.filter(\.unread).count) {
                    store.activeRoute = .messages
                }
                AppTile(title: "Calendar", icon: "calendar", colors: [.red, .orange]) {
                    store.activeRoute = .calendar
                }
                AppTile(title: "Now Playing", icon: "waveform", colors: [.cyan, .blue]) {
                    store.activeRoute = .music
                }
                AppTile(title: "Siri", icon: "sparkles", colors: [.blue, .cyan]) {
                    store.showSiriOverlay = true
                }
                AppTile(title: "Settings", icon: "gearshape.fill", colors: [.gray, Color(white: 0.35)]) {
                    store.activeRoute = .settings
                }
            }
            .frame(maxWidth: 680)
            Spacer()
        }
    }
}

private struct AppTile: View {
    let title: String
    let icon: String
    let colors: [Color]
    var badgeCount: Int = 0
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 72, height: 72)
                        .background(
                            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                        )
                        .shadow(color: .black.opacity(0.28), radius: 8, y: 4)

                    if badgeCount > 0 {
                        Text("\(badgeCount)")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(Color.red, in: Circle())
                            .offset(x: 6, y: -6)
                    }
                }

                Text(title)
                    .font(.footnote.weight(.medium))
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
    }
}
