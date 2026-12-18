import SwiftUI

struct PlaceDetailView: View {
    let placeID: UUID

    @EnvironmentObject var store: PlaceStore
    @EnvironmentObject var location: LocationManager
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var instructions = ""
    @State private var confirmDelete = false
    @State private var confirmMove = false

    private var place: Place? { store.places.first { $0.id == placeID } }

    var body: some View {
        Form {
            Section("Nom du lieu") {
                TextField("Nom", text: $name)
            }
            Section("Instructions") {
                TextEditor(text: $instructions)
                    .frame(minHeight: 200)
            }
            Section("Position GPS") {
                Button("Remplacer par ma position actuelle") { confirmMove = true }
                    .disabled(location.lastLocation == nil)
            }
            Section {
                Button("Supprimer ce lieu", role: .destructive) { confirmDelete = true }
            }
        }
        .navigationTitle(name.isEmpty ? "Lieu" : name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Enregistrer", action: save)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onAppear {
            if let place, name.isEmpty {
                name = place.name
                instructions = place.instructions
            }
            location.startUpdating()
        }
        .onDisappear { location.stopUpdating() }
        .confirmationDialog("Supprimer définitivement ce lieu ?",
                            isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Supprimer", role: .destructive) {
                store.delete(placeID)
                dismiss()
            }
        }
        .confirmationDialog("Remplacer la position enregistrée par votre position actuelle ?",
                            isPresented: $confirmMove, titleVisibility: .visible) {
            Button("Remplacer") {
                if var p = place, let loc = location.lastLocation {
                    p.latitude = loc.coordinate.latitude
                    p.longitude = loc.coordinate.longitude
                    store.update(p)
                }
            }
        }
    }

    private func save() {
        guard var p = place else { return }
        p.name = name.trimmingCharacters(in: .whitespaces)
        p.instructions = instructions
        store.update(p)
        dismiss()
    }
}
