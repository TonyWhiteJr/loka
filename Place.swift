import Foundation
import CoreLocation

enum PlaceCategory: String, Codable {
    case home   // « chez moi » : fiches à partager, sans alerte
    case mine   // « mes lieux » : lieux qui vous préviennent
}

struct Place: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var instructions: String
    var latitude: Double
    var longitude: Double
    var createdAt: Date
    var category: PlaceCategory

    init(id: UUID = UUID(),
         name: String,
         instructions: String,
         latitude: Double,
         longitude: Double,
         createdAt: Date = Date(),
         category: PlaceCategory = .mine) {
        self.id = id
        self.name = name
        self.instructions = instructions
        self.latitude = latitude
        self.longitude = longitude
        self.createdAt = createdAt
        self.category = category
    }

    enum CodingKeys: String, CodingKey {
        case id, name, instructions, latitude, longitude, createdAt, category
    }

    /// Les fiches enregistrées avant la 1.7 n'ont pas de catégorie : elles vont dans « mes lieux ».
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        instructions = try c.decode(String.self, forKey: .instructions)
        latitude = try c.decode(Double.self, forKey: .latitude)
        longitude = try c.decode(Double.self, forKey: .longitude)
        createdAt = try c.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        category = try c.decodeIfPresent(PlaceCategory.self, forKey: .category) ?? .mine
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}
