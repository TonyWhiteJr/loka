import Foundation

/// Mémorise la fiche à ouvrir quand on touche une notification.
final class Router: ObservableObject {
    static let shared = Router()
    @Published var pendingPlaceID: UUID?
}
