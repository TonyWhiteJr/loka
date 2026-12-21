import Foundation
import CoreLocation
import UserNotifications

/// Gère la localisation, le géorepérage (50 m) et les notifications locales.
final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate, UNUserNotificationCenterDelegate {
    static let shared = LocationManager()
    static let radiusOptions: [Double] = [30, 50, 100, 150, 200]
    static let defaultRadius: Double = 50
    /// Rayon choisi dans les Réglages (50 m par défaut).
    static var radius: CLLocationDistance {
        let value = UserDefaults.standard.double(forKey: "radius")
        return value > 0 ? value : defaultRadius
    }
    static let maxRegions = 20          // limite imposée par iOS

    @Published private(set) var authorization: CLAuthorizationStatus
    @Published private(set) var lastLocation: CLLocation?

    private let manager: CLLocationManager
    private var knownPlaces: [Place] = []

    override init() {
        let m = CLLocationManager()
        manager = m
        authorization = m.authorizationStatus
        super.init()
        m.delegate = self
        m.desiredAccuracy = kCLLocationAccuracyBest
        UNUserNotificationCenter.current().delegate = self
        if authorization == .authorizedAlways {
            m.startMonitoringSignificantLocationChanges()
        }
    }

    // MARK: Permissions

    func requestWhenInUse() {
        if manager.authorizationStatus == .notDetermined {
            manager.requestWhenInUseAuthorization()
        }
    }

    func requestNotificationPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    // MARK: Position actuelle (écrans d'ajout / modification)

    func startUpdating() { manager.startUpdatingLocation() }
    func stopUpdating()  { manager.stopUpdatingLocation() }

    // MARK: Géorepérage

    /// Synchronise les zones surveillées avec les lieux enregistrés.
    /// Si plus de 20 lieux, on surveille les 20 plus proches de la dernière position connue.
    func sync(with places: [Place]) {
        let places = places.filter { $0.category == .mine && !$0.isExpired }   // « chez moi » : aucune alerte
        knownPlaces = places
        guard CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self) else { return }

        let ref = lastLocation ?? manager.location
        let candidates: [Place]
        if let ref {
            candidates = places.sorted { ref.distance(from: $0.location) < ref.distance(from: $1.location) }
        } else {
            candidates = places
        }
        let selected = Array(candidates.prefix(Self.maxRegions))

        var kept = Set<String>()
        for region in manager.monitoredRegions {
            guard let circle = region as? CLCircularRegion,
                  let place = selected.first(where: { $0.id.uuidString == circle.identifier }),
                  abs(circle.radius - Self.radius) < 0.5,
                  abs(circle.center.latitude - place.latitude) < 1e-7,
                  abs(circle.center.longitude - place.longitude) < 1e-7
            else {
                manager.stopMonitoring(for: region)
                continue
            }
            kept.insert(circle.identifier)
        }

        for place in selected where !kept.contains(place.id.uuidString) {
            let region = CLCircularRegion(center: place.coordinate,
                                          radius: Self.radius,
                                          identifier: place.id.uuidString)
            region.notifyOnEntry = true
            region.notifyOnExit = false
            manager.startMonitoring(for: region)
        }
    }

    // MARK: CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorization = manager.authorizationStatus
        if authorization == .authorizedWhenInUse {
            manager.requestAlwaysAuthorization()
        }
        if authorization == .authorizedAlways {
            manager.startMonitoringSignificantLocationChanges()
            sync(with: knownPlaces.isEmpty ? PlaceStore.loadFromDisk() : knownPlaces)
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        lastLocation = locations.last
        // Au-delà de 20 lieux, on réactualise les zones surveillées quand on se déplace.
        if knownPlaces.count > Self.maxRegions { sync(with: knownPlaces) }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) { }

    /// Appelé par iOS à l'entrée dans une zone, même si l'app est fermée.
    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        guard let place = PlaceStore.loadFromDisk().first(where: { $0.id.uuidString == region.identifier && $0.category == .mine && !$0.isExpired })
        else { return }
        notify(place)
    }

    // MARK: Notifications

    /// Délai minimal entre deux notifications d'un même lieu (5 minutes).
    static let minDelay: TimeInterval = 5 * 60
    private static let lastNotifiedKey = "lastNotified"

    private func notify(_ place: Place) {
        // Anti-doublon : pas deux fois la même notification en moins de 5 minutes.
        // Mémorisé sur disque, car iOS peut relancer l'app en arrière-plan à chaque entrée.
        var last = UserDefaults.standard.dictionary(forKey: Self.lastNotifiedKey) as? [String: Double] ?? [:]
        let now = Date().timeIntervalSince1970
        if let previous = last[place.id.uuidString] {
            let elapsed = now - previous
            if elapsed >= 0 && elapsed < Self.minDelay { return }
        }
        last[place.id.uuidString] = now
        UserDefaults.standard.set(last, forKey: Self.lastNotifiedKey)

        let request = UNNotificationRequest(
            identifier: "loka-\(place.id.uuidString)-\(Date().timeIntervalSince1970)",
            content: makeContent(for: place),
            trigger: nil)                       // immédiate
        UNUserNotificationCenter.current().add(request)
    }

    /// Contenu de la notification : LOKA, le nom de la fiche, puis le code d'accès.
    /// Touchée, elle ouvre la fiche.
    private func makeContent(for place: Place) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = "LOKA"
        content.subtitle = place.name
        // Le code d'accès (ou, s'il est vide, les instructions).
        content.body = place.accessCode.isEmpty ? place.instructions : place.accessCode
        content.userInfo = ["placeID": place.id.uuidString]
        content.sound = .default
        return content
    }

    /// OPTION DÉVELOPPEUR (temporaire) : envoie la même notification après quelques secondes,
    /// sans tenir compte de la zone ni du délai de 5 minutes.
    func simulateNotification(for place: Place, after delay: TimeInterval) {
        let request = UNNotificationRequest(
            identifier: "loka-test-\(UUID().uuidString)",
            content: makeContent(for: place),
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false))
        UNUserNotificationCenter.current().add(request)
    }

    // Affiche aussi la notification quand l'app est ouverte.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    // Toucher une notification ouvre directement la fiche du lieu.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let info = response.notification.request.content.userInfo
        if let text = info["placeID"] as? String, let id = UUID(uuidString: text) {
            DispatchQueue.main.async { Router.shared.pendingPlaceID = id }
        }
        completionHandler()
    }
}
