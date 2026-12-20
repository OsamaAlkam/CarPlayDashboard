import Foundation
import CoreLocation
import MapKit
import AVFoundation
import SwiftUI

@Observable
final class LocationNavManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let synthesizer = AVSpeechSynthesizer()

    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    var userLocation: CLLocation?
    var speedKmh: Int = 0
    var heading: CLLocationDirection = 0

    // Search & Route
    var searchQuery: String = ""
    var searchResults: [MKMapItem] = []
    var isSearching: Bool = false

    var activeRoute: MKRoute?
    var destinationItem: MKMapItem?
    var currentStepIndex: Int = 0
    var voiceGuidanceEnabled: Bool = true
    var routeError: String?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        manager.activityType = .automotiveNavigation
        manager.distanceFilter = 5
        authorizationStatus = manager.authorizationStatus
    }

    func requestPermissionAndStart() {
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        } else if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.startUpdatingLocation()
            manager.startUpdatingHeading()
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        if authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways {
            manager.startUpdatingLocation()
            manager.startUpdatingHeading()
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        userLocation = latest
        let rawSpeed = max(0, latest.speed) // m/s
        speedKmh = Int((rawSpeed * 3.6).rounded())
        updateActiveStepProgress(from: latest)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        if newHeading.trueHeading >= 0 {
            heading = newHeading.trueHeading
        }
    }

    // MARK: - Real MKLocalSearch
    @MainActor
    func searchPlaces(query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            searchResults = []
            return
        }
        isSearching = true
        routeError = nil
        defer { isSearching = false }

        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = trimmed
        if let loc = userLocation {
            request.region = MKCoordinateRegion(
                center: loc.coordinate,
                latitudinalMeters: 25_000,
                longitudinalMeters: 25_000
            )
        }

        do {
            let response = try await MKLocalSearch(request: request).start()
            searchResults = response.mapItems
        } catch {
            routeError = "No results found for \"\(trimmed)\""
            searchResults = []
        }
    }

    // MARK: - Real MKDirections Turn-by-Turn Route
    @MainActor
    func navigate(to item: MKMapItem) async {
        destinationItem = item
        routeError = nil

        let request = MKDirections.Request()
        request.source = MKMapItem.forCurrentLocation()
        request.destination = item
        request.transportType = .automobile
        request.requestsAlternateRoutes = false

        do {
            let response = try await MKDirections(request: request).calculate()
            if let route = response.routes.first {
                activeRoute = route
                currentStepIndex = route.steps.count > 1 ? 1 : 0
                if voiceGuidanceEnabled {
                    speak("Starting route to \(item.name ?? "destination"). \(currentStepInstruction)")
                }
            } else {
                routeError = "Could not find a driving route."
            }
        } catch {
            routeError = "Route unavailable: \(error.localizedDescription)"
        }
    }

    @MainActor
    func navigateToAddress(_ address: String) async {
        await searchPlaces(query: address)
        if let first = searchResults.first {
            await navigate(to: first)
        }
    }

    func stopNavigation() {
        activeRoute = nil
        destinationItem = nil
        currentStepIndex = 0
        synthesizer.stopSpeaking(at: .immediate)
    }

    var currentStep: MKRoute.Step? {
        guard let route = activeRoute, route.steps.indices.contains(currentStepIndex) else { return nil }
        return route.steps[currentStepIndex]
    }

    var currentStepInstruction: String {
        guard let step = currentStep else { return "Proceed on route" }
        return step.instructions.isEmpty ? "Continue straight" : step.instructions
    }

    var formattedNextStepDistance: String {
        guard let step = currentStep else { return "--" }
        let m = step.distance
        return m >= 1000 ? String(format: "%.1f km", m / 1000) : "\(Int(m.rounded())) m"
    }

    var formattedETA: String {
        guard let route = activeRoute else { return "--" }
        let mins = max(1, Int((route.expectedTravelTime / 60).rounded()))
        if mins >= 60 {
            return "\(mins / 60)h \(mins % 60)m"
        }
        return "\(mins) min"
    }

    var formattedTotalDistance: String {
        guard let route = activeRoute else { return "--" }
        let km = route.distance / 1000.0
        return String(format: "%.1f km", km)
    }

    var arrivalTimeString: String {
        guard let route = activeRoute else { return "--" }
        let arrival = Date().addingTimeInterval(route.expectedTravelTime)
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        return f.string(from: arrival)
    }

    private func updateActiveStepProgress(from location: CLLocation) {
        guard let route = activeRoute, currentStepIndex < route.steps.count - 1 else { return }
        let nextStep = route.steps[currentStepIndex + 1]
        let nextCoord = nextStep.polyline.coordinate
        let stepLoc = CLLocation(latitude: nextCoord.latitude, longitude: nextCoord.longitude)
        if location.distance(from: stepLoc) < 35 {
            currentStepIndex += 1
            if voiceGuidanceEnabled {
                speak(currentStepInstruction)
            }
        }
    }

    func speak(_ text: String) {
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = 0.52
        synthesizer.speak(utterance)
    }
}
