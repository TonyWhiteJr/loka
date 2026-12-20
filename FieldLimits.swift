import SwiftUI

enum FieldLimit {
    static let accessCode = 16
    static let phone = 12
}

extension Binding where Value == String {
    /// Empêche de saisir plus de `max` caractères.
    func limited(to max: Int) -> Binding<String> {
        Binding<String>(
            get: { self.wrappedValue },
            set: { self.wrappedValue = String($0.prefix(max)) }
        )
    }
}
