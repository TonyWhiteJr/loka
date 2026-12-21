import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("radius") private var radius: Double = LocationManager.defaultRadius
    @AppStorage("myName") private var myName = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Changelog.currentVersion)
                            .foregroundStyle(.secondary)
                    }
                }

                Section {
                    TextField("Mon prénom", text: $myName)
                } header: {
                    Text("Partage").textCase(nil)
                } footer: {
                    Text("Proposé comme nom de fiche quand vous envoyez une fiche à quelqu'un.")
                }

                Section {
                    Picker("Rayon de détection", selection: $radius) {
                        ForEach(LocationManager.radiusOptions, id: \.self) { value in
                            Text("\(Int(value)) m").tag(value)
                        }
                    }
                } footer: {
                    Text("Distance à partir de laquelle LOKA vous prévient. Un petit rayon peut être détecté en retard, ou manqué, par iOS ; un grand rayon vous prévient de plus loin.")
                }

                ForEach(Changelog.entries) { entry in
                    Section {
                        if !entry.improvements.isEmpty {
                            Label("Améliorations", systemImage: "sparkles")
                                .font(.subheadline.bold())
                            ForEach(entry.improvements, id: \.self) { line in
                                Text("• " + line).font(.subheadline)
                            }
                        }
                        if !entry.fixes.isEmpty {
                            Label("Corrections de bugs", systemImage: "wrench.and.screwdriver")
                                .font(.subheadline.bold())
                            ForEach(entry.fixes, id: \.self) { line in
                                Text("• " + line).font(.subheadline)
                            }
                        }
                    } header: {
                        Text("Version \(entry.version) — \(entry.date)").textCase(nil)
                    }
                }
            }
            .navigationTitle("Réglages")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: radius) { _, _ in
                LocationManager.shared.sync(with: PlaceStore.shared.places)
            }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") { dismiss() }
                }
            }
        }
    }
}
