import SwiftUI

struct ShareSetupView: View {
    let place: Place

    @Environment(\.dismiss) private var dismiss
    @AppStorage("myName") private var myName = ""
    @State private var recipientName = ""
    @State private var limitDuration = false
    @State private var expiry = ShareSetupView.defaultExpiry()
    @State private var shareItems: [Any] = []
    @State private var showingActivity = false

    private var nameIsEmpty: Bool {
        recipientName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    static func defaultExpiry() -> Date {
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        return calendar.date(bySettingHour: 12, minute: 0, second: 0, of: tomorrow) ?? tomorrow
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Ex. : Antoine", text: $recipientName)
                } header: {
                    Text("Nom de la fiche chez le destinataire").textCase(nil)
                } footer: {
                    Text("C'est le nom qui apparaîtra dans « Mes lieux » chez lui, à la place de « \(place.name) ». Il pourra le modifier.")
                }

                Section {
                    Toggle("Limiter la durée de validité", isOn: $limitDuration)
                    if limitDuration {
                        DatePicker("Valable jusqu'au",
                                   selection: $expiry,
                                   in: Date()...,
                                   displayedComponents: [.date, .hourAndMinute])
                    }
                } header: {
                    Text("Validité").textCase(nil)
                } footer: {
                    Text(limitDuration
                         ? "Après cette date, la fiche disparaît de l'app du destinataire (à l'ouverture de l'app). Ce n'est pas une protection absolue : il a pu noter le code, et changer l'heure de son iPhone contourne la date."
                         : "Sans limite, la fiche reste chez le destinataire jusqu'à ce qu'il la supprime.")
                }

                Section {
                    Button { shareFile() } label: {
                        Label("Envoyer la fiche LOKA (fichier)", systemImage: "square.and.arrow.up")
                    }
                    .disabled(nameIsEmpty)

                    Button { shareText() } label: {
                        Label("Envoyer en texte (sans LOKA)", systemImage: "text.bubble")
                    }
                    .disabled(nameIsEmpty)
                } header: {
                    Text("Envoi").textCase(nil)
                } footer: {
                    Text("Le fichier s'ajoute dans LOKA chez le destinataire, après sa confirmation. Le texte se lit sur n'importe quel téléphone. Cette fiche contient une adresse et des codes : WhatsApp chiffre les messages, pas un SMS classique.")
                }
            }
            .navigationTitle("Envoyer la fiche")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
            .onAppear {
                if recipientName.isEmpty { recipientName = myName }
            }
            .sheet(isPresented: $showingActivity) {
                ActivityView(items: shareItems)
            }
        }
    }

    private var cleanName: String {
        recipientName.trimmingCharacters(in: .whitespaces)
    }

    private func shareFile() {
        let payload = SharedPayload(sharedID: place.id,
                                    sentAt: Date(),
                                    name: cleanName,
                                    accessCode: place.accessCode,
                                    address: place.address,
                                    phone: place.phone,
                                    instructions: place.instructions,
                                    latitude: place.latitude,
                                    longitude: place.longitude,
                                    expiresAt: limitDuration ? expiry : nil)
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(payload) else { return }

        let safeName = String(cleanName.map { $0.isLetter || $0.isNumber ? $0 : "-" })
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(safeName.isEmpty ? "fiche" : safeName).loka")
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            return
        }
        shareItems = [url]
        showingActivity = true
    }

    private func shareText() {
        var lines = ["Fiche LOKA : \(cleanName)"]
        if !place.address.isEmpty { lines.append(place.address) }
        if !place.accessCode.isEmpty { lines.append("Code d'accès : \(place.accessCode)") }
        if !place.phone.isEmpty { lines.append("Téléphone : \(place.phone)") }
        if !place.instructions.isEmpty {
            lines.append("")
            lines.append(place.instructions)
        }
        if limitDuration {
            lines.append("")
            lines.append("Valable jusqu'au \(expiry.formatted(date: .long, time: .shortened))")
        }
        shareItems = [lines.joined(separator: "\n")]
        showingActivity = true
    }
}
