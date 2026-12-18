import Foundation
import CoreLocation

struct Place: Identifiable, Codable, Equatable {
    var id = UUID()
    var name: String
    var instructions: String
    var latitude: Double
    var longitude: Double
    var createdAt = Date()

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}
