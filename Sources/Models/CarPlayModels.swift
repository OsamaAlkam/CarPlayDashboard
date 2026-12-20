import Foundation
import SwiftUI
import UIKit

enum CarPlayRoute: Hashable {
    case dashboard
    case appGrid
    case maps
    case music
    case phone
    case calendar
    case settings
}

enum DriverSide: String, CaseIterable, Identifiable {
    case left = "Left-Hand Drive"
    case right = "Right-Hand Drive"
    var id: String { rawValue }
}

enum MapProvider: String, CaseIterable, Identifiable {
    case apple = "Apple Maps"
    case google = "Google Maps"
    var id: String { rawValue }
}

enum RightPanelMode: String, CaseIterable, Identifiable {
    case split = "Split"
    case music = "Music"
    case phone = "Phone"
    case apps = "Apps"
    case calendar = "Calendar"
    var id: String { rawValue }

    var icon: String {
        switch self {
        case .split:    return "rectangle.split.1x2.fill"
        case .music:    return "music.note"
        case .phone:    return "phone.fill"
        case .apps:     return "square.grid.2x2.fill"
        case .calendar: return "calendar"
        }
    }
}

enum WallpaperStyle: String, CaseIterable, Identifiable {
    case midnight = "Midnight"
    case sunset = "Sunset"
    case emerald = "Emerald"
    case daylight = "Daylight"
    var id: String { rawValue }

    var gradientColors: [Color] {
        switch self {
        case .midnight: return [Color(red: 0.03, green: 0.05, blue: 0.11), Color(red: 0.06, green: 0.14, blue: 0.28), Color(red: 0.04, green: 0.09, blue: 0.17)]
        case .sunset:   return [Color(red: 0.14, green: 0.05, blue: 0.10), Color(red: 0.28, green: 0.10, blue: 0.18), Color(red: 0.10, green: 0.05, blue: 0.12)]
        case .emerald:  return [Color(red: 0.02, green: 0.10, blue: 0.09), Color(red: 0.05, green: 0.18, blue: 0.16), Color(red: 0.03, green: 0.08, blue: 0.13)]
        case .daylight: return [Color(red: 0.88, green: 0.94, blue: 0.99), Color(red: 0.84, green: 0.91, blue: 0.99), Color(red: 0.94, green: 0.96, blue: 0.99)]
        }
    }
}

struct ExternalAppItem: Identifiable, Hashable {
    let id: String
    let name: String
    let category: String
    let scheme: String
    let webURL: String?
    let icon: String
    let colors: [Color]

    static func == (lhs: ExternalAppItem, rhs: ExternalAppItem) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

@Observable
final class CarPlayStore {
    var activeRoute: CarPlayRoute = .dashboard
    var isDarkMode: Bool = true
    var wallpaper: WallpaperStyle = .midnight
    var driverSide: DriverSide = .left
    var mapProvider: MapProvider = .google {
        didSet {
            UserDefaults.standard.set(mapProvider.rawValue, forKey: "CarPlayMapProvider")
        }
    }
    var rightPanelMode: RightPanelMode = .split {
        didSet {
            UserDefaults.standard.set(rightPanelMode.rawValue, forKey: "CarPlayRightPanelMode")
        }
    }
    var drivingLockEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(drivingLockEnabled, forKey: "CarPlayDrivingLock")
        }
    }
    var keepScreenAwake: Bool = true
    var toastMessage: String? = nil

    // In-App Embedded WebView (keeps user inside CarPlay when Driving Lock is ON)
    var inAppWebURL: URL? = nil
    var inAppWebTitle: String? = nil

    // Real iOS Hardware & Framework Managers
    let locationNav = LocationNavManager()
    let media = SystemMediaManager()
    let pim = ContactsAndCalendarManager()

    var batteryLevel: Float = UIDevice.current.batteryLevel
    var isCharging: Bool = UIDevice.current.batteryState == .charging || UIDevice.current.batteryState == .full

    // Selectable External iPhone Apps
    let allExternalApps: [ExternalAppItem] = [
        ExternalAppItem(id: "spotify",      name: "Spotify",       category: "Music & Audio", scheme: "spotify://",      webURL: "https://open.spotify.com",  icon: "waveform.circle.fill",  colors: [Color(red: 0.11, green: 0.73, blue: 0.33), Color(red: 0.06, green: 0.48, blue: 0.22)]),
        ExternalAppItem(id: "ytmusic",      name: "YT Music",      category: "Music & Audio", scheme: "youtubemusic://", webURL: "https://music.youtube.com", icon: "play.circle.fill",      colors: [.red, Color(red: 0.75, green: 0.05, blue: 0.12)]),
        ExternalAppItem(id: "anghami",      name: "Anghami",       category: "Music & Audio", scheme: "anghami://",      webURL: "https://play.anghami.com",  icon: "music.quarternote.3",   colors: [.purple, .pink]),
        ExternalAppItem(id: "soundcloud",   name: "SoundCloud",    category: "Music & Audio", scheme: "soundcloud://",   webURL: "https://soundcloud.com",    icon: "cloud.fill",            colors: [.orange, .red]),
        ExternalAppItem(id: "podcasts",     name: "Podcasts",      category: "Music & Audio", scheme: "podcasts://",     webURL: "https://podcasts.apple.com",icon: "antenna.radiowaves.left.and.right", colors: [.purple, .indigo]),
        ExternalAppItem(id: "tunein",       name: "TuneIn Radio",  category: "Music & Audio", scheme: "tunein://",       webURL: "https://tunein.com/radio/home/", icon: "radio.fill",       colors: [Color(red: 0.08, green: 0.72, blue: 0.65), Color(red: 0.05, green: 0.45, blue: 0.55)]),
        ExternalAppItem(id: "audible",      name: "Audible",       category: "Music & Audio", scheme: "audible://",      webURL: "https://www.audible.com",   icon: "book.fill",             colors: [.orange, .yellow]),
        ExternalAppItem(id: "youtube",      name: "YouTube",       category: "Music & Audio", scheme: "youtube://",      webURL: "https://m.youtube.com",     icon: "play.rectangle.fill",   colors: [.red, Color(red: 0.8, green: 0.0, blue: 0.0)]),
        ExternalAppItem(id: "gmaps",        name: "Google Maps",   category: "Navigation",    scheme: "comgooglemaps://",webURL: nil,                         icon: "map.fill",              colors: [.blue, .green]),
        ExternalAppItem(id: "waze",         name: "Waze",          category: "Navigation",    scheme: "waze://",         webURL: "https://www.waze.com/live-map", icon: "car.fill",          colors: [.cyan, .blue]),
        ExternalAppItem(id: "applemaps",    name: "Apple Maps",    category: "Navigation",    scheme: "maps://",         webURL: nil,                         icon: "location.fill",         colors: [.green, .blue]),
        ExternalAppItem(id: "whatsapp",     name: "WhatsApp",      category: "Messaging",     scheme: "whatsapp://",     webURL: "https://web.whatsapp.com",   icon: "message.fill",          colors: [.green, .mint]),
        ExternalAppItem(id: "telegram",     name: "Telegram",      category: "Messaging",     scheme: "tg://",           webURL: "https://web.telegram.org",   icon: "paperplane.fill",       colors: [.cyan, .blue]),
        ExternalAppItem(id: "messages",     name: "Messages",      category: "Messaging",     scheme: "sms://",          webURL: "https://www.icloud.com",     icon: "bubble.left.fill",      colors: [.green, Color(red: 0.15, green: 0.78, blue: 0.35)]),
        ExternalAppItem(id: "uber",         name: "Uber",          category: "Rides & More",  scheme: "uber://",         webURL: "https://m.uber.com",         icon: "car.side.fill",         colors: [Color(white: 0.2), Color(white: 0.08)]),
        ExternalAppItem(id: "careem",       name: "Careem",        category: "Rides & More",  scheme: "careem://",       webURL: "https://app.careem.com",     icon: "figure.wave",           colors: [Color(red: 0.24, green: 0.76, blue: 0.36), Color(red: 0.12, green: 0.56, blue: 0.24)]),
        ExternalAppItem(id: "notes",        name: "Notes",         category: "Rides & More",  scheme: "mobilenotes://",  webURL: "https://www.icloud.com/notes", icon: "note.text",           colors: [.yellow, .orange])
    ]

    var enabledExternalAppIDs: Set<String> = ["spotify", "tunein", "gmaps", "whatsapp"]

    private let savedAppsKey = "CarPlayEnabledExternalApps"

    init() {
        if let saved = UserDefaults.standard.stringArray(forKey: savedAppsKey) {
            enabledExternalAppIDs = Set(saved)
        }
        if let savedProvider = UserDefaults.standard.string(forKey: "CarPlayMapProvider"),
           let provider = MapProvider(rawValue: savedProvider) {
            mapProvider = provider
        }
        if let savedRight = UserDefaults.standard.string(forKey: "CarPlayRightPanelMode"),
           let mode = RightPanelMode(rawValue: savedRight) {
            rightPanelMode = mode
        }
        if UserDefaults.standard.object(forKey: "CarPlayDrivingLock") != nil {
            drivingLockEnabled = UserDefaults.standard.bool(forKey: "CarPlayDrivingLock")
        }
    }

    func launchApp(_ app: ExternalAppItem) {
        if app.id == "gmaps" {
            inAppWebURL = nil
            mapProvider = .google
            activeRoute = .dashboard
            return
        }
        if app.id == "applemaps" {
            inAppWebURL = nil
            mapProvider = .apple
            activeRoute = .dashboard
            return
        }
        if drivingLockEnabled {
            if let webStr = app.webURL, let url = URL(string: webStr) {
                inAppWebTitle = app.name
                inAppWebURL = url
            } else {
                showToast("Driving Lock is ON — unlock in Dock to open \(app.name)")
            }
        } else {
            media.openExternalApp(app.scheme)
        }
    }

    var enabledExternalApps: [ExternalAppItem] {
        allExternalApps.filter { enabledExternalAppIDs.contains($0.id) }
    }

    func toggleExternalApp(_ id: String) {
        if enabledExternalAppIDs.contains(id) {
            enabledExternalAppIDs.remove(id)
        } else {
            enabledExternalAppIDs.insert(id)
        }
        UserDefaults.standard.set(Array(enabledExternalAppIDs), forKey: savedAppsKey)
    }

    var colorScheme: ColorScheme { isDarkMode ? .dark : .light }

    func refreshHardwareAndMedia() {
        batteryLevel = UIDevice.current.batteryLevel
        let st = UIDevice.current.batteryState
        isCharging = (st == .charging || st == .full)
        media.refresh()
    }

    func showToast(_ message: String) {
        toastMessage = message
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.4))
            if toastMessage == message {
                toastMessage = nil
            }
        }
    }

    static func formatTime(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite && seconds >= 0 else { return "0:00" }
        let s = Int(seconds)
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}
