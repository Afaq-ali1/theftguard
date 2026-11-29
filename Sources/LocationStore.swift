import Foundation
import CoreLocation
import Observation

struct SavedLocation: Codable, Equatable {
    let latitude: Double
    let longitude: Double
    let accuracy: Double
    let timestamp: Date

    init(_ location: CLLocation) {
        latitude = location.coordinate.latitude
        longitude = location.coordinate.longitude
        accuracy = location.horizontalAccuracy
        timestamp = location.timestamp
    }

    /// Opens in Google Maps / any browser (works for recipients on any phone).
    var webMapsURL: URL {
        URL(string: "https://maps.google.com/?q=\(latitude),\(longitude)")!
    }

    /// Opens in Apple Maps.
    var appleMapsURL: URL {
        URL(string: "https://maps.apple.com/?ll=\(latitude),\(longitude)&q=My%20iPhone")!
    }

    var timeText: String {
        timestamp.formatted(date: .abbreviated, time: .shortened)
    }

    var accuracyText: String {
        accuracy >= 0 ? "±\(Int(accuracy)) m" : "accuracy unknown"
    }
}

@Observable
final class LocationStore: NSObject, CLLocationManagerDelegate {
    static let shared = LocationStore()

    private static let storageKey = "lastKnownLocation"
    private static let enabledKey = "monitoringEnabled"

    var lastLocation: SavedLocation?
    var authorization: CLAuthorizationStatus = .notDetermined
    var monitoringEnabled: Bool
    var lastError: String?

    @ObservationIgnored private let manager = CLLocationManager()
    @ObservationIgnored private var waiters: [CheckedContinuation<SavedLocation?, Never>] = []

    override init() {
        monitoringEnabled = UserDefaults.standard.bool(forKey: Self.enabledKey)
        super.init()
        lastLocation = Self.load()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        authorization = manager.authorizationStatus
        if monitoringEnabled { beginUpdates() }
    }

    // MARK: - Permissions

    func requestWhenInUse() {
        manager.requestWhenInUseAuthorization()
    }

    /// Call after When-In-Use has been granted. iOS then shows the
    /// "Change to Always Allow" prompt (once); otherwise use Settings.
    func requestAlways() {
        manager.requestAlwaysAuthorization()
    }

    // MARK: - Significant-change monitoring

    func setMonitoring(_ enabled: Bool) {
        monitoringEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: Self.enabledKey)
        if enabled {
            beginUpdates()
        } else {
            manager.stopMonitoringSignificantLocationChanges()
            manager.allowsBackgroundLocationUpdates = false
        }
    }

    private func beginUpdates() {
        guard CLLocationManager.significantLocationChangeMonitoringAvailable() else {
            lastError = "Significant-change monitoring isn't available on this device."
            return
        }
        guard manager.authorizationStatus == .authorizedAlways else {
            lastError = "Set Location to “Always” so the app can save your location in the background."
            return
        }
        lastError = nil
        // Requires the "location" entry in UIBackgroundModes (see Info-additions.plist).
        manager.allowsBackgroundLocationUpdates = true
        manager.pausesLocationUpdatesAutomatically = false
        manager.startMonitoringSignificantLocationChanges()
    }

    // MARK: - One-shot fresh location (used by Theft Alert)

    /// Gets a fresh fix, or falls back to the last saved location on failure.
    func currentLocation() async -> SavedLocation? {
        await withCheckedContinuation { continuation in
            waiters.append(continuation)
            manager.requestLocation()
        }
    }

    // MARK: - CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorization = manager.authorizationStatus
        if monitoringEnabled { beginUpdates() }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        let saved = SavedLocation(location)
        lastLocation = saved
        Self.save(saved)
        let pending = waiters
        waiters.removeAll()
        pending.forEach { $0.resume(returning: saved) }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        lastError = error.localizedDescription
        let pending = waiters
        waiters.removeAll()
        pending.forEach { $0.resume(returning: self.lastLocation) }
    }

    // MARK: - Persistence

    private static func save(_ location: SavedLocation) {
        if let data = try? JSONEncoder().encode(location) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private static func load() -> SavedLocation? {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return nil }
        return try? JSONDecoder().decode(SavedLocation.self, from: data)
    }
}
