import SwiftUI
import UIKit

struct ShareSetupView: View {
    let place: Place

    @Environment(\.dismiss) private var dismiss
    @AppStorage("myName") private var myName = ""
    @State private var recipientName = ""
    @State private var limitDuration = false
    @State private var expiry = ShareSetupView.defaultExpiry()
    @State private var shareItems: [Any] = []
    @State private var showingActivity = false
    @State private var messageCopied = false

    private var nameIsEmpty: Bool {
        recipientName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var cleanName: String {
        recipientName.trimmingCharacters(in: .whitespaces)
    }

    static func defaultExpiry() -> Date {
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        return calendar.date(bySettingHour: 12, minute: 0, second: 0, of: tomorrow) ?? tomorrow
    }

    /// Message d'explication qui accompagne le fichier (Messages, WhatsApp, e-mail…).
    /// Il ne contient ni code ni adresse : tout est dans le fichier.
    private var message: String {
        var text = "Je t'envoie une fiche LOKA : « \(cleanName) ». "
            + "LOKA est une app iPhone qui affiche automatiquement le code d'accès et les infos d'un lieu quand on arrive sur place. "
            + "Si tu as LOKA, ouvre le fichier joint avec l'app pour ajouter la fiche à tes lieux."
        if limitDuration {
            text += " Cette fiche est valable jusqu'au \(expiry.formatted(date: .long, time: .shortened))."
        }
        return text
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

                    Button { copyMessage() } label: {
                        Label("Copier le message d'explication", systemImage: "doc.on.doc")
                    }
                    .disabled(nameIsEmpty)

                    if messageCopied {
                        Text("Message copié : collez-le dans la conversation.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Envoi").textCase(nil)
                } footer: {
                    Text("Le fichier part avec un court message d'explication. Si WhatsApp ne garde que le fichier, touchez « Copier le message d'explication » puis collez-le dans la conversation. Cette fiche contient une adresse et des codes : WhatsApp chiffre les messages, pas un SMS classique.")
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

    private func copyMessage() {
        UIPasteboard.general.string = message
        messageCopied = true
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

        // Le nom du fichier explique déjà de quoi il s'agit, même si le message n'arrive pas.
        let safeName = String(cleanName.map { $0.isLetter || $0.isNumber || $0 == " " ? $0 : "-" })
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Fiche LOKA \(safeName).loka")
        do {
            try data.write(to: url, options: .atomic)
        } catch {
            return
        }
        shareItems = [message, url]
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
