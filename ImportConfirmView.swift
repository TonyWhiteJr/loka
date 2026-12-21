import SwiftUI

struct ImportConfirmView: View {
    let payload: SharedPayload

    @EnvironmentObject var store: PlaceStore
    @Environment(\.dismiss) private var dismiss

    private var existing: Place? {
        store.places.first { $0.sharedID == payload.sharedID }
    }

    private var alreadyUpToDate: Bool {
        if let sent = existing?.sharedSentAt { return payload.sentAt <= sent }
        return false
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(payload.name).font(.headline)
                    if !payload.address.isEmpty {
                        Text(payload.address)
                    }
                    if let end = payload.expiresAt {
                        Label("Valable jusqu'au \(end.formatted(date: .long, time: .shortened))",
                              systemImage: "clock")
                    }
                } header: {
                    Text("Fiche reçue").textCase(nil)
                } footer: {
                    Text(existing == nil
                         ? "Elle sera ajoutée dans « Mes lieux » et vous préviendra à votre arrivée."
                         : "Vous avez déjà cette fiche : la mise à jour remplace le code, l'adresse, le téléphone, les instructions et la position. Le nom que vous lui avez donné est conservé.")
                }

                Section {
                    if alreadyUpToDate {
                        Text("Cette fiche est déjà à jour dans « Mes lieux ».")
                            .foregroundStyle(.secondary)
                    } else {
                        Button(existing == nil ? "Ajouter à mes lieux" : "Mettre à jour la fiche") {
                            store.importShared(payload)
                            dismiss()
                        }
                    }
                    Button("Ignorer", role: .cancel) { dismiss() }
                }
            }
            .navigationTitle("Fiche reçue")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
