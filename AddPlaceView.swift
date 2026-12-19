import SwiftUI
import MapKit

struct AddPlaceView: View {
    @EnvironmentObject var store: PlaceStore
    @EnvironmentObject var location: LocationManager
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var instructions = ""
    @State private var chosenCoordinate: CLLocationCoordinate2D?
    @State private var showingPicker = false

    /// Position choisie sur la carte, sinon position GPS actuelle.
    private var coordinate: CLLocationCoordinate2D? {
        chosenCoordinate ?? location.lastLocation?.coordinate
    }

    private var canSave: Bool {
        coordinate != nil && !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button { showingPicker = true } label: {
                        HStack {
                            positionLabel
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .foregroundStyle(.primary)

                    if chosenCoordinate != nil {
                        Button("Utiliser ma position GPS à la place") { chosenCoordinate = nil }
                    }
                } header: {
                    Text("Position")
                } footer: {
                    Text("Touchez la ligne ci-dessus pour choisir un autre endroit sur la carte.")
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
                        if let coordinate {
                            store.add(name: name.trimmingCharacters(in: .whitespaces),
                                      instructions: instructions,
                                      coordinate: coordinate)
                            dismiss()
                        }
                    }
                    .disabled(!canSave)
                }
            }
            .sheet(isPresented: $showingPicker) {
                LocationPickerView(initial: coordinate) { picked in
                    chosenCoordinate = picked
                }
            }
            .onAppear { location.startUpdating() }
            .onDisappear { location.stopUpdating() }
        }
    }

    @ViewBuilder
    private var positionLabel: some View {
        if chosenCoordinate != nil {
            Label("Position choisie sur la carte", systemImage: "mappin.circle.fill")
                .foregroundStyle(.blue)
        } else if let loc = location.lastLocation {
            Label("Ma position actuelle (±\(Int(loc.horizontalAccuracy)) m)",
                  systemImage: "location.fill")
                .foregroundStyle(.green)
        } else {
            HStack {
                ProgressView()
                Text("Recherche de votre position…")
            }
        }
    }
}
