import SwiftUI
import MapKit

/// Carte pour choisir un lieu à la main (touchez la carte) ou par recherche d'adresse.
struct LocationPickerView: View {
    @Environment(\.dismiss) private var dismiss
    let onPick: (CLLocationCoordinate2D) -> Void

    @State private var camera: MapCameraPosition
    @State private var selected: CLLocationCoordinate2D?
    @State private var query = ""
    @State private var searchError = false

    init(initial: CLLocationCoordinate2D?, onPick: @escaping (CLLocationCoordinate2D) -> Void) {
        self.onPick = onPick
        _selected = State(initialValue: initial)
        if let initial {
            _camera = State(initialValue: .region(
                MKCoordinateRegion(center: initial, latitudinalMeters: 300, longitudinalMeters: 300)))
        } else {
            _camera = State(initialValue: .userLocation(fallback: .automatic))
        }
    }

    var body: some View {
        NavigationStack {
            MapReader { proxy in
                Map(position: $camera) {
                    UserAnnotation()
                    if let selected {
                        Marker("Lieu choisi", coordinate: selected)
                    }
                }
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                }
                .onTapGesture { point in
                    if let coordinate = proxy.convert(point, from: .local) {
                        selected = coordinate
                    }
                }
            }
            .safeAreaInset(edge: .top) {
                VStack(spacing: 6) {
                    searchBar
                    if searchError {
                        Text("Adresse introuvable.")
                            .font(.footnote)
                            .padding(6)
                            .background(.regularMaterial, in: Capsule())
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                Text("Touchez la carte pour placer le repère. Zoomez pour plus de précision.")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .padding(8)
                    .frame(maxWidth: .infinity)
                    .background(.regularMaterial)
            }
            .navigationTitle("Choisir sur la carte")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Valider") {
                        if let selected {
                            onPick(selected)
                            dismiss()
                        }
                    }
                    .disabled(selected == nil)
                }
            }
        }
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
            TextField("Rechercher une adresse", text: $query)
                .submitLabel(.search)
                .onSubmit { search() }
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill") }
                    .foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
        .padding(.top, 4)
    }

    private func search() {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        Task { @MainActor in
            do {
                let response = try await MKLocalSearch(request: request).start()
                if let item = response.mapItems.first {
                    let coordinate = item.placemark.coordinate
                    selected = coordinate
                    camera = .region(MKCoordinateRegion(center: coordinate,
                                                        latitudinalMeters: 300,
                                                        longitudinalMeters: 300))
                    searchError = false
                } else {
                    searchError = true
                }
            } catch {
                searchError = true
            }
        }
    }
}
