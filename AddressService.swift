import Foundation
import CoreLocation

enum AddressService {
    /// Rue, code postal et ville d'une position, ou nil si indisponible (hors connexion, etc.).
    static func address(for coordinate: CLLocationCoordinate2D) async -> String? {
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        do {
            let marks = try await CLGeocoder().reverseGeocodeLocation(location)
            guard let p = marks.first else { return nil }
            let street = [p.subThoroughfare, p.thoroughfare]
                .compactMap { $0 }
                .joined(separator: " ")
            let city = [p.postalCode, p.locality]
                .compactMap { $0 }
                .joined(separator: " ")
            let text = [street, city].filter { !$0.isEmpty }.joined(separator: "\n")
            return text.isEmpty ? nil : text
        } catch {
            return nil
        }
    }
}
