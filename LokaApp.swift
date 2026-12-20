import SwiftUI

@main
struct LokaApp: App {
    @StateObject private var store = PlaceStore.shared
    @StateObject private var location = LocationManager.shared

    init() {
        // Créé dès le lancement : iOS lui remet les notifications touchées et les entrées en zone.
        _ = LocationManager.shared
    }

    var body: some Scene {
        WindowGroup {
            PlacesListView()
                .environmentObject(store)
                .environmentObject(location)
                .onAppear {
                    location.requestWhenInUse()
                    location.requestNotificationPermission()
                }
        }
    }
}
