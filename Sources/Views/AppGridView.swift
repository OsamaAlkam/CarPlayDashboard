import SwiftUI

struct AppGridView: View {
    @Environment(CarPlayStore.self) private var store

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 22), count: 4)

    var body: some View {
        VStack {
            Spacer()
            LazyVGrid(columns: columns, spacing: 24) {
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
                AppTile(title: "Spotify", icon: "waveform.circle.fill", colors: [Color(red: 0.11, green: 0.73, blue: 0.33), Color(red: 0.06, green: 0.48, blue: 0.22)]) {
                    store.media.openExternalApp("spotify://")
                }
                AppTile(title: "Google Maps", icon: "map.fill", colors: [.blue, .green]) {
                    store.media.openExternalApp("comgooglemaps://")
                }
                AppTile(title: "WhatsApp", icon: "message.fill", colors: [.green, .mint]) {
                    store.media.openExternalApp("whatsapp://")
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
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 72, height: 72)
                    .background(
                        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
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
