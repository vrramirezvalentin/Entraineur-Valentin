import SwiftUI

/// Réglages : mode Valentin, annonces vocales, genou.
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("valentinMode") private var valentinMode = true
    @AppStorage("voice") private var voice = true
    @AppStorage("kneeHealed") private var kneeHealed = false

    private let installed = VoiceClips.installedCount
    private let total = VoiceClips.all.count

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 14) {
                        ValentinFace(mood: valentinMode ? .sourire : .neutre)
                            .frame(width: 56, height: 56)
                            .background(Circle().fill(Color.orange.opacity(0.15)))
                            .clipShape(Circle())
                        Toggle("Mode Valentin", isOn: $valentinMode)
                            .font(.headline)
                    }
                    Button {
                        VoiceAnnouncer.shared.announce(.kilometer(index: 3, total: 1002, split: 331))
                    } label: {
                        Label("Écouter un exemple", systemImage: "play.circle.fill")
                    }
                    .disabled(!voice)
                } footer: {
                    if installed == total {
                        Text("Pendant tes courses, c'est Valentin qui te parle.")
                    } else if installed > 0 {
                        Text("Il manque encore \(total - installed) enregistrements de Valentin : en attendant, c'est la voix de l'iPhone qui parle.")
                    } else {
                        Text("Les enregistrements de Valentin arrivent bientôt. En attendant, c'est la voix de l'iPhone qui parle.")
                    }
                }

                Section {
                    Toggle(isOn: $voice) {
                        Label("Annonces vocales", systemImage: "speaker.wave.2.fill")
                    }
                } footer: {
                    Text("Le départ, les pauses, chaque kilomètre et la fin de la course.")
                }

                Section {
                    Toggle(isOn: $kneeHealed) {
                        Label("Mon genou est guéri", systemImage: "figure.run")
                    }
                } header: {
                    Text("Genou")
                } footer: {
                    Text(kneeHealed
                         ? "Valentin te laisse courir. Ménage-toi quand même !"
                         : "Tant que ce n'est pas activé, Valentin t'interdit de courir à chaque ouverture de l'appli.")
                }
            }
            .navigationTitle("Réglages")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") { dismiss() }
                }
            }
        }
    }
}

/// Roue dentée qui ouvre les réglages.
struct SettingsButton: View {
    @State private var showSettings = false

    var body: some View {
        Button {
            showSettings = true
        } label: {
            Image(systemName: "gearshape.fill")
        }
        .accessibilityLabel("Réglages")
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        #if DEBUG
        .task {
            if DemoData.screen == "settings" {
                try? await Task.sleep(for: .seconds(1))
                showSettings = true
            }
        }
        #endif
    }
}
