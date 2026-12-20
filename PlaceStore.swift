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

    func places(in category: PlaceCategory) -> [Place] {
        places.filter { $0.category == category }
    }

    func add(name: String, accessCode: String, phone: String, instructions: String,
             coordinate: CLLocationCoordinate2D, category: PlaceCategory) {
        let place = Place(name: name,
                          accessCode: accessCode,
                          phone: phone,
                          instructions: instructions,
                          latitude: coordinate.latitude,
                          longitude: coordinate.longitude,
                          category: category)
        places.append(place)
        save()
        refreshAddress(for: place.id)
    }

    func update(_ place: Place) {
        guard let i = places.firstIndex(where: { $0.id == place.id }) else { return }
        let moved = abs(places[i].latitude - place.latitude) > 1e-9
            || abs(places[i].longitude - place.longitude) > 1e-9
        places[i] = place
        if moved { places[i].address = "" }       // l'ancienne adresse ne correspond plus
        save()
        if moved { refreshAddress(for: place.id) }
    }

    func delete(_ id: UUID) {
        places.removeAll { $0.id == id }
        save()
    }

    func delete(at offsets: IndexSet, in category: PlaceCategory) {
        let shown = places(in: category)
        let ids = offsets.map { shown[$0].id }
        places.removeAll { ids.contains($0.id) }
        save()
    }

    /// Cherche l'adresse de la fiche d'après sa position (nécessite une connexion Internet).
    func refreshAddress(for id: UUID) {
        guard let place = places.first(where: { $0.id == id }) else { return }
        let coordinate = place.coordinate
        Task { @MainActor in
            guard let text = await AddressService.address(for: coordinate) else { return }
            // La fiche a pu être supprimée ou déplacée pendant la recherche.
            guard let i = self.places.firstIndex(where: { $0.id == id }),
                  abs(self.places[i].latitude - coordinate.latitude) < 1e-9,
                  abs(self.places[i].longitude - coordinate.longitude) < 1e-9
            else { return }
            self.places[i].address = text
            self.save()
        }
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
