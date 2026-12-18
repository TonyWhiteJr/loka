import Foundation
import CoreLocation

/// Stockage local (fichier JSON dans l'app). Aucun compte, aucun serveur.
final class PlaceStore: ObservableObject {
    static let shared = PlaceStore()

    @Published private(set) var places: [Place]

    private static var fileURL: URL {
        URL.documentsDirectory.appending(path: "places.json")
    }

    init() {
        places = Self.loadFromDisk()
        LocationManager.shared.sync(with: places)
    }

    /// Lecture directe du disque : utilisée aussi quand iOS réveille l'app en arrière-plan.
    static func loadFromDisk() -> [Place] {
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        return (try? JSONDecoder().decode([Place].self, from: data)) ?? []
    }

    func add(name: String, instructions: String, location: CLLocation) {
        places.append(Place(name: name,
                            instructions: instructions,
                            latitude: location.coordinate.latitude,
                            longitude: location.coordinate.longitude))
        save()
    }

    func update(_ place: Place) {
        guard let i = places.firstIndex(where: { $0.id == place.id }) else { return }
        places[i] = place
        save()
    }

    func delete(_ id: UUID) {
        places.removeAll { $0.id == id }
        save()
    }

    func delete(at offsets: IndexSet) {
        places.remove(atOffsets: offsets)
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(places) {
            // Chiffré tant que l'iPhone n'a pas été déverrouillé une première fois après le démarrage,
            // mais lisible ensuite en arrière-plan (nécessaire pour les notifications écran verrouillé).
            try? data.write(to: Self.fileURL,
                            options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
        LocationManager.shared.sync(with: places)
    }
}
