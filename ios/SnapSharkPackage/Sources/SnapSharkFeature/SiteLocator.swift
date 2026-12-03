import CoreLocation
import Foundation

@MainActor
@Observable
final class SiteLocator: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private(set) var coordinate: CLLocationCoordinate2D?
    private(set) var isDenied = false

    override init() {
        super.init()
        manager.delegate = self
    }

    func requestCurrentLocation() {
        switch manager.authorizationStatus {
        case .denied, .restricted:
            isDenied = true
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        @unknown default:
            manager.requestWhenInUseAuthorization()
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            applyAuthorization(status)
        }
    }

    private func applyAuthorization(_ status: CLAuthorizationStatus) {
        isDenied = status == .denied || status == .restricted
        if status == .authorizedAlways || status == .authorizedWhenInUse {
            self.manager.requestLocation()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let next = locations.last?.coordinate
        Task { @MainActor in
            coordinate = next
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}
