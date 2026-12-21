import Foundation
import CoreLocation

enum PlaceCategory: String, Codable {
    case home   // « chez moi » : fiches à partager, sans alerte
    case mine   // « mes lieux » : lieux qui vous préviennent
}

struct Place: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var accessCode: String      // 16 caractères maximum
    var address: String         // rue, code postal, ville (d'après la position)
    var phone: String           // 12 caractères maximum
    var instructions: String    // texte libre
    var latitude: Double
    var longitude: Double
    var createdAt: Date
    var category: PlaceCategory
    var sharedID: UUID?         // fiche reçue : identifiant de la fiche d'origine
    var sharedSentAt: Date?     // fiche reçue : date d'envoi de la dernière version
    var expiresAt: Date?        // fiche reçue : fin de validité (facultative)

    init(id: UUID = UUID(),
         name: String,
         accessCode: String = "",
         address: String = "",
         phone: String = "",
         instructions: String = "",
         latitude: Double,
         longitude: Double,
         createdAt: Date = Date(),
         category: PlaceCategory = .mine,
         sharedID: UUID? = nil,
         sharedSentAt: Date? = nil,
         expiresAt: Date? = nil) {
        self.id = id
        self.name = name
        self.accessCode = accessCode
        self.address = address
        self.phone = phone
        self.instructions = instructions
        self.latitude = latitude
        self.longitude = longitude
        self.createdAt = createdAt
        self.category = category
        self.sharedID = sharedID
        self.sharedSentAt = sharedSentAt
        self.expiresAt = expiresAt
    }

    enum CodingKeys: String, CodingKey {
        case id, name, accessCode, address, phone, instructions
        case latitude, longitude, createdAt, category
        case sharedID, sharedSentAt, expiresAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        latitude = try c.decode(Double.self, forKey: .latitude)
        longitude = try c.decode(Double.self, forKey: .longitude)
        createdAt = try c.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        category = try c.decodeIfPresent(PlaceCategory.self, forKey: .category) ?? .mine
        address = try c.decodeIfPresent(String.self, forKey: .address) ?? ""
        phone = try c.decodeIfPresent(String.self, forKey: .phone) ?? ""
        sharedID = try c.decodeIfPresent(UUID.self, forKey: .sharedID)
        sharedSentAt = try c.decodeIfPresent(Date.self, forKey: .sharedSentAt)
        expiresAt = try c.decodeIfPresent(Date.self, forKey: .expiresAt)

        let text = try c.decodeIfPresent(String.self, forKey: .instructions) ?? ""
        if c.contains(.accessCode) {
            accessCode = try c.decode(String.self, forKey: .accessCode)
            instructions = text
        } else {
            // Fiche d'avant la 1.8 : l'ancien texte devient le code d'accès s'il est court
            // (une ligne, 16 caractères maximum), sinon il devient les instructions.
            let isShort = !text.contains("\n") && text.count <= FieldLimit.accessCode
            accessCode = isShort ? text : ""
            instructions = isShort ? "" : text
        }
    }

    var isExpired: Bool {
        if let end = expiresAt { return end <= Date() }
        return false
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    var location: CLLocation {
        CLLocation(latitude: latitude, longitude: longitude)
    }
}
