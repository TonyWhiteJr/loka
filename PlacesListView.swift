import SwiftUI

struct PlacesListView: View {
    @EnvironmentObject var store: PlaceStore
    @EnvironmentObject var location: LocationManager
    @ObservedObject private var router = Router.shared
    @ObservedObject private var importCenter = ImportCenter.shared
    @State private var path: [UUID] = []
    @State private var showingAdd = false
    @State private var addCategory: PlaceCategory = .mine
    @State private var showingSettings = false

    var body: some View {
        NavigationStack(path: $path) {
            List {
                permissionBanner

                placesSection(.home,
                              title: "Chez moi",
                              footer: "Fiches à préparer et à partager avec vos proches. Elles ne vous préviennent pas.",
                              empty: "Aucune fiche pour l'instant.")

                placesSection(.mine,
                              title: "Mes lieux",
                              footer: store.places(in: .mine).count > LocationManager.maxRegions
                                  ? "iOS limite la surveillance à \(LocationManager.maxRegions) lieux à la fois. LOKA surveille les plus proches de vous."
                                  : "LOKA vous prévient quand vous arrivez près de ces lieux.",
                              empty: "Aucun lieu pour l'instant.")
            }
            .navigationTitle("LOKA")
            .navigationDestination(for: UUID.self) { id in
                PlaceDetailView(placeID: id)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showingSettings = true } label: { Image(systemName: "gearshape") }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        addCategory = .mine
                        showingAdd = true
                    } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingAdd) { AddPlaceView(initialCategory: addCategory) }
            .sheet(isPresented: $showingSettings) { SettingsView() }
            .sheet(item: $importCenter.incoming) { payload in
                ImportConfirmView(payload: payload)
            }
            .alert("Fiche non utilisable",
                   isPresented: Binding(get: { importCenter.errorMessage != nil },
                                        set: { if !$0 { importCenter.errorMessage = nil } })) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(importCenter.errorMessage ?? "")
            }
            .onAppear { openPendingPlace() }
            .onChange(of: router.pendingPlaceID) { _, _ in openPendingPlace() }
        }
    }

    /// Ouvre la fiche demandée par une notification touchée.
    private func openPendingPlace() {
        guard let id = router.pendingPlaceID else { return }
        router.pendingPlaceID = nil
        guard store.places.contains(where: { $0.id == id }) else { return }
        showingAdd = false
        showingSettings = false
        path = [id]
    }

    @ViewBuilder
    private func placesSection(_ category: PlaceCategory,
                               title: String,
                               footer: String,
                               empty: String) -> some View {
        let items = store.places(in: category)
        Section {
            if items.isEmpty {
                Text(empty)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ForEach(items) { place in
                NavigationLink(value: place.id) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(place.name).font(.headline)
                        Text(place.accessCode.isEmpty ? place.instructions : place.accessCode)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            .onDelete { offsets in store.delete(at: offsets, in: category) }

            Button {
                addCategory = category
                showingAdd = true
            } label: {
                Label(category == .home ? "Ajouter une fiche" : "Ajouter un lieu",
                      systemImage: "plus.circle")
            }
        } header: {
            Text(title).textCase(nil)
        } footer: {
            Text(footer)
        }
    }

    @ViewBuilder
    private var permissionBanner: some View {
        switch location.authorization {
        case .authorizedAlways:
            EmptyView()
        case .notDetermined:
            banner("Autorisez la localisation pour que LOKA fonctionne.",
                   button: "Autoriser") { location.requestWhenInUse() }
        case .authorizedWhenInUse:
            banner("Pour être notifié en arrière-plan, choisissez « Toujours » dans les réglages > LOKA > Localisation.",
                   button: "Ouvrir les réglages", action: openSettings)
        default:
            banner("La localisation est désactivée : LOKA ne pourra pas vous prévenir.",
                   button: "Ouvrir les réglages", action: openSettings)
        }
    }

    private func banner(_ text: String, button: String, action: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(text, systemImage: "exclamationmark.triangle.fill")
                .font(.subheadline)
                .foregroundStyle(.orange)
            Button(button, action: action).buttonStyle(.bordered)
        }
        .padding(.vertical, 4)
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
