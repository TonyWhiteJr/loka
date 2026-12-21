import Foundation

/// Contenu d'un fichier .loka envoyé à un contact.
struct SharedPayload: Codable, Identifiable, Equatable {
    var format: Int = 1
    var sharedID: UUID          // identifiant de la fiche d'origine (sert aux mises à jour)
    var sentAt: Date
    var name: String            // nom de la fiche chez le destinataire
    var accessCode: String
    var address: String
    var phone: String
    var instructions: String
    var latitude: Double
    var longitude: Double
    var expiresAt: Date?

    var id: UUID { sharedID }
}

/// Reçoit les fichiers .loka ouverts avec LOKA et les met en attente de confirmation.
final class ImportCenter: ObservableObject {
    static let shared = ImportCenter()

    @Published var incoming: SharedPayload?
    @Published var errorMessage: String?

    func handle(url: URL) {
        guard url.isFileURL else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            var payload = try decoder.decode(SharedPayload.self, from: data)

            guard (-90.0...90.0).contains(payload.latitude),
                  (-180.0...180.0).contains(payload.longitude) else {
                throw CocoaError(.fileReadCorruptFile)
            }
            payload.name = payload.name.trimmingCharacters(in: .whitespacesAndNewlines)
            if payload.name.isEmpty { payload.name = "Fiche reçue" }
            payload.accessCode = String(payload.accessCode.prefix(FieldLimit.accessCode))
            payload.phone = String(payload.phone.prefix(FieldLimit.phone))

            if let end = payload.expiresAt, end <= Date() {
                errorMessage = "Cette fiche n'est plus valable : sa date de fin est dépassée."
                return
            }
            incoming = payload
        } catch {
            errorMessage = "Ce fichier n'est pas une fiche LOKA valide."
        }
    }
}
