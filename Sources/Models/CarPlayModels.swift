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

@Observable
final class CarPlayStore {
    var activeRoute: CarPlayRoute = .dashboard
    var isDarkMode: Bool = true
    var wallpaper: WallpaperStyle = .midnight
    var driverSide: DriverSide = .left
    var keepScreenAwake: Bool = true
    var toastMessage: String? = nil

    // Real iOS Hardware & Framework Managers
    let locationNav = LocationNavManager()
    let media = SystemMediaManager()
    let pim = ContactsAndCalendarManager()

    var batteryLevel: Float = UIDevice.current.batteryLevel
    var isCharging: Bool = UIDevice.current.batteryState == .charging || UIDevice.current.batteryState == .full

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
