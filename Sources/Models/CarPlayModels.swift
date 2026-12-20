import Foundation
import SwiftUI
import MapKit
import AVFoundation

enum CarPlayRoute: Hashable {
    case dashboard
    case appGrid
    case maps
    case music
    case phone
    case messages
    case calendar
    case settings
}

enum DriverSide: String, CaseIterable, Identifiable {
    case left = "Left-Hand Drive"
    case right = "Right-Hand Drive"
    var id: String { rawValue }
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

struct Destination: Identifiable, Hashable {
    let id: String
    let name: String
    let street: String
    let icon: String
    let tint: Color
    let etaMinutes: Int
    let distanceKm: Double
    let coordinate: CLLocationCoordinate2D

    static func == (lhs: Destination, rhs: Destination) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct Track: Identifiable {
    let id = UUID()
    let title: String
    let artist: String
    let album: String
    let duration: TimeInterval
    let colors: [Color]
}

struct ContactItem: Identifiable {
    let id = UUID()
    let name: String
    let label: String
    let phone: String
    let initials: String
    let color: Color
}

struct MessageItem: Identifiable {
    let id = UUID()
    let sender: String
    let time: String
    let text: String
    var unread: Bool
}

struct CalendarEventItem: Identifiable {
    let id = UUID()
    let title: String
    let time: String
    let location: String
    let accent: Color
    let destinationID: String
}

@Observable
final class CarPlayStore {
    var activeRoute: CarPlayRoute = .dashboard
    var isDarkMode: Bool = true
    var wallpaper: WallpaperStyle = .midnight
    var driverSide: DriverSide = .left
    var showSiriOverlay: Bool = false
    var toastMessage: String? = nil

    // Navigation
    var destinations: [Destination] = [
        Destination(id: "home", name: "Home", street: "Al-Madina Al-Monawara St", icon: "house.fill", tint: .blue, etaMinutes: 18, distanceKm: 11.2, coordinate: CLLocationCoordinate2D(latitude: 31.9854, longitude: 35.8705)),
        Destination(id: "work", name: "Downtown Studio", street: "Rainbow St", icon: "briefcase.fill", tint: .orange, etaMinutes: 24, distanceKm: 14.8, coordinate: CLLocationCoordinate2D(latitude: 31.9502, longitude: 35.9255)),
        Destination(id: "coffee", name: "Coffee Roasters", street: "King Abdullah II St", icon: "cup.and.saucer.fill", tint: .green, etaMinutes: 12, distanceKm: 6.4, coordinate: CLLocationCoordinate2D(latitude: 31.9632, longitude: 35.9106)),
        Destination(id: "fuel", name: "TotalEnergies", street: "Airport Rd", icon: "fuelpump.fill", tint: .red, etaMinutes: 6, distanceKm: 3.1, coordinate: CLLocationCoordinate2D(latitude: 31.9301, longitude: 35.8912))
    ]
    var selectedDestinationID: String = "coffee"

    var selectedDestination: Destination {
        destinations.first(where: { $0.id == selectedDestinationID }) ?? destinations[0]
    }

    // Music
    var tracks: [Track] = [
        Track(title: "Midnight Highway", artist: "Luna Drive", album: "Nightfall", duration: 214, colors: [.pink, .orange]),
        Track(title: "Desert Horizon", artist: "Amman Beats", album: "Dunes", duration: 196, colors: [.cyan, .teal]),
        Track(title: "Coastal Cruise", artist: "Sora & Kai", album: "Horizon", duration: 242, colors: [.orange, .red]),
        Track(title: "Starlight Loop", artist: "Nova Synth", album: "Afterglow", duration: 188, colors: [.green, .blue])
    ]
    var currentTrackIndex: Int = 0
    var isPlaying: Bool = true
    var currentTime: TimeInterval = 72

    var currentTrack: Track { tracks[currentTrackIndex] }

    // Phone
    var contacts: [ContactItem] = [
        ContactItem(name: "Mom", label: "Mobile", phone: "+962790001111", initials: "M", color: .green),
        ContactItem(name: "Layla", label: "iPhone", phone: "+962790002222", initials: "L", color: .blue),
        ContactItem(name: "Omar", label: "Work", phone: "+962790003333", initials: "O", color: .orange),
        ContactItem(name: "Sara", label: "Mobile", phone: "+962790004444", initials: "S", color: .pink)
    ]
    var activeCallName: String? = nil
    var callDuration: Int = 0
    var isCallMuted: Bool = false

    // Messages
    var messages: [MessageItem] = [
        MessageItem(sender: "Layla", time: "9:38 AM", text: "I'm already at Coffee Roasters! Grabbed us a table by the window.", unread: true),
        MessageItem(sender: "Mom", time: "9:15 AM", text: "Drive safely! Let me know when you are on your way home tonight.", unread: true),
        MessageItem(sender: "Omar", time: "Yesterday", text: "Slides for the design review are ready whenever you are.", unread: false)
    ]

    // Calendar
    var events: [CalendarEventItem] = [
        CalendarEventItem(title: "Coffee with Layla", time: "10:15 AM", location: "Coffee Roasters, Abdali", accent: .blue, destinationID: "coffee"),
        CalendarEventItem(title: "Design Review", time: "1:30 PM", location: "Downtown Studio", accent: .orange, destinationID: "work"),
        CalendarEventItem(title: "Family Dinner", time: "7:00 PM", location: "Home", accent: .green, destinationID: "home")
    ]

    private let synthesizer = AVSpeechSynthesizer()

    var colorScheme: ColorScheme { isDarkMode ? .dark : .light }

    func selectDestination(_ id: String) {
        selectedDestinationID = id
        showToast("Route set to \(selectedDestination.name) (\(selectedDestination.etaMinutes) min)")
    }

    func nextTrack() {
        currentTrackIndex = (currentTrackIndex + 1) % tracks.count
        currentTime = 0
        isPlaying = true
    }

    func previousTrack() {
        currentTrackIndex = (currentTrackIndex - 1 + tracks.count) % tracks.count
        currentTime = 0
        isPlaying = true
    }

    func tickPlayback() {
        if isPlaying {
            currentTime += 1
            if currentTime >= currentTrack.duration {
                nextTrack()
            }
        }
        if activeCallName != nil {
            callDuration += 1
        }
    }

    func startCall(to name: String) {
        activeCallName = name
        callDuration = 0
        isCallMuted = false
        activeRoute = .phone
    }

    func endCall() {
        activeCallName = nil
        callDuration = 0
        showToast("Call ended")
    }

    func readMessageAloud(_ message: MessageItem) {
        if let idx = messages.firstIndex(where: { $0.id == message.id }) {
            messages[idx].unread = false
        }
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: "\(message.sender) says: \(message.text)")
        utterance.rate = 0.52
        synthesizer.speak(utterance)
        showToast("Reading message from \(message.sender)")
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
        let s = Int(seconds)
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}
