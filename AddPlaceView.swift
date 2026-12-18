import SwiftUI

struct AddPlaceView: View {
    @EnvironmentObject var store: PlaceStore
    @EnvironmentObject var location: LocationManager
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var instructions = ""

    private var canSave: Bool {
        location.lastLocation != nil && !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Position") {
                    if let loc = location.lastLocation {
                        Label("Position trouvée (±\(Int(loc.horizontalAccuracy)) m)",
                              systemImage: "location.fill")
                            .foregroundStyle(.green)
                    } else {
                        HStack {
                            ProgressView()
                            Text("Recherche de votre position…")
                        }
                    }
                }
                Section("Nom du lieu") {
                    TextField("Ex. : Chez moi, Bureau, Parking", text: $name)
                }
                Section("Instructions") {
                    TextEditor(text: $instructions)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle("Nouveau lieu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        if let loc = location.lastLocation {
                            store.add(name: name.trimmingCharacters(in: .whitespaces),
                                      instructions: instructions,
                                      location: loc)
                            dismiss()
                        }
                    }
                    .disabled(!canSave)
                }
            }
            .onAppear { location.startUpdating() }
            .onDisappear { location.stopUpdating() }
        }
    }
}
