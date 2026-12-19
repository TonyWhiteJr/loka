import SwiftUI

struct PlacesListView: View {
    @EnvironmentObject var store: PlaceStore
    @EnvironmentObject var location: LocationManager
    @State private var showingAdd = false
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            List {
                permissionBanner

                if store.places.count > LocationManager.maxRegions {
                    Label("iOS limite la surveillance à \(LocationManager.maxRegions) lieux à la fois. LOKA surveille les plus proches de vous.",
                          systemImage: "info.circle")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                ForEach(store.places) { place in
                    NavigationLink(value: place.id) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(place.name).font(.headline)
                            Text(place.instructions)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                }
                .onDelete(perform: store.delete(at:))
            }
            .overlay {
                if store.places.isEmpty {
                    ContentUnavailableView("Aucun lieu",
                                           systemImage: "mappin.and.ellipse",
                                           description: Text("Rendez-vous à l'endroit à mémoriser, puis touchez +."))
                }
            }
            .navigationTitle("Mes lieux")
            .navigationDestination(for: UUID.self) { id in
                PlaceDetailView(placeID: id)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showingSettings = true } label: { Image(systemName: "gearshape") }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAdd = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingAdd) { AddPlaceView() }
            .sheet(isPresented: $showingSettings) { SettingsView() }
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
            banner("Pour être notifié en arrière-plan, choisissez « Toujours » dans les Réglages > LOKA > Localisation.",
                   button: "Ouvrir les Réglages", action: openSettings)
        default:
            banner("La localisation est désactivée : LOKA ne pourra pas vous prévenir.",
                   button: "Ouvrir les Réglages", action: openSettings)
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
