import SwiftUI

/// OPTION DÉVELOPPEUR TEMPORAIRE.
/// Pour la retirer : supprimer ce fichier, la ligne « DeveloperSection(place: draft) » dans PlaceDetailView
/// et la fonction simulateNotification dans LocationManager.
struct DeveloperSection: View {
    let place: Place
    @State private var message: String?

    var body: some View {
        Section {
            Button("Simuler la notification (dans 10 secondes)") {
                LocationManager.shared.simulateNotification(for: place, after: 10)
                message = "Notification programmée. Verrouillez l'iPhone ou revenez à l'écran d'accueil pour la voir."
            }
            if let message {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Option développeur (temporaire)").textCase(nil)
        } footer: {
            Text("Envoie la même notification que lors d'une vraie arrivée, sans tenir compte de la zone ni du délai de 5 minutes. Elle reflète ce qui est saisi dans la fiche, même non enregistré. Toucher la notification ouvre la fiche.")
        }
    }
}
