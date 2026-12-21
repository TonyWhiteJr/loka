import SwiftUI
import MapKit

struct PlaceDetailView: View {
    let placeID: UUID

    @EnvironmentObject var store: PlaceStore
    @EnvironmentObject var location: LocationManager
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var accessCode = ""
    @State private var phone = ""
    @State private var instructions = ""
    @State private var category: PlaceCategory = .mine
    @State private var confirmDelete = false
    @State private var confirmMove = false
    @State private var showingPicker = false
    @State private var showingShare = false

    private var place: Place? { store.places.first { $0.id == placeID } }

    /// La fiche telle qu'elle apparaît dans le formulaire (modifications non enregistrées comprises).
    private var draft: Place? {
        guard var p = place else { return nil }
        p.name = name.trimmingCharacters(in: .whitespaces)
        p.accessCode = String(accessCode.prefix(FieldLimit.accessCode))
        p.phone = String(phone.prefix(FieldLimit.phone))
        p.instructions = instructions
        return p
    }

    var body: some View {
        Form {
            Section {
                Picker("Type de fiche", selection: $category) {
                    Text("Chez moi").tag(PlaceCategory.home)
                    Text("Mes lieux").tag(PlaceCategory.mine)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            } header: {
                Text("Type de fiche").textCase(nil)
            } footer: {
                Text(category == .home
                     ? "Cette fiche ne vous prévient pas : elle sert à être partagée."
                     : "LOKA vous prévient quand vous arrivez près de ce lieu.")
            }

            Section {
                TextField("Nom", text: $name)
            } header: {
                Text("Nom du lieu").textCase(nil)
            }

            Section {
                TextField("Code d'accès", text: $accessCode.limited(to: FieldLimit.accessCode))
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            } header: {
                Text("Code d'accès").textCase(nil)
            } footer: {
                Text("\(accessCode.count)/\(FieldLimit.accessCode) caractères. C'est ce que la notification affiche.")
            }

            Section {
                if let place, !place.address.isEmpty {
                    Text(place.address)
                        .textSelection(.enabled)
                } else {
                    Text("Adresse non disponible pour l'instant (connexion Internet nécessaire).")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Adresse").textCase(nil)
            } footer: {
                Text("Enregistrée automatiquement d'après la position GPS de la fiche.")
            }

            if let end = place?.expiresAt {
                Section {
                    Label("Valable jusqu'au \(end.formatted(date: .long, time: .shortened))",
                          systemImage: "clock")
                } header: {
                    Text("Validité").textCase(nil)
                } footer: {
                    Text("Cette fiche a été reçue avec une date de fin : elle disparaîtra ensuite de l'app.")
                }
            }

            Section {
                TextField("Téléphone", text: $phone.limited(to: FieldLimit.phone))
                    .keyboardType(.phonePad)
            } header: {
                Text("Téléphone").textCase(nil)
            } footer: {
                Text("\(phone.count)/\(FieldLimit.phone) caractères.")
            }

            Section {
                TextEditor(text: $instructions)
                    .frame(minHeight: 200)
            } header: {
                Text("Instructions").textCase(nil)
            }

            Section {
                Button { showingPicker = true } label: {
                    HStack {
                        Label("Voir ou modifier sur la carte", systemImage: "map")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.footnote)
                            .foregroundStyle(.tertiary)
                    }
                }
                .foregroundStyle(.primary)

                Button("Remplacer par ma position actuelle") { confirmMove = true }
                    .disabled(location.lastLocation == nil)
            } header: {
                Text("Position GPS").textCase(nil)
            }

            Section {
                Button { showingShare = true } label: {
                    Label("Envoyer cette fiche…", systemImage: "square.and.arrow.up")
                }
                .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            } header: {
                Text("Partage").textCase(nil)
            } footer: {
                Text("Par WhatsApp, Messages ou une autre app. Vous choisirez le nom que la fiche portera chez le destinataire.")
            }

            Section {
                Button("Supprimer ce lieu", role: .destructive) { confirmDelete = true }
            }

            if let draft {
                DeveloperSection(place: draft)      // option développeur temporaire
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
                accessCode = place.accessCode
                phone = place.phone
                instructions = place.instructions
                category = place.category
                if place.address.isEmpty { store.refreshAddress(for: placeID) }
            }
            location.startUpdating()
        }
        .onDisappear { location.stopUpdating() }
        .sheet(isPresented: $showingPicker) {
            LocationPickerView(initial: place?.coordinate) { picked in
                if var p = place {
                    p.latitude = picked.latitude
                    p.longitude = picked.longitude
                    store.update(p)
                }
            }
        }
        .sheet(isPresented: $showingShare) {
            if let draft {
                ShareSetupView(place: draft)
            }
        }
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
        p.accessCode = String(accessCode.prefix(FieldLimit.accessCode))
        p.phone = String(phone.prefix(FieldLimit.phone))
        p.instructions = instructions
        p.category = category
        store.update(p)
        dismiss()
    }
}
