import SwiftUI

/// L'avis de Valentin sur les 7 derniers jours de course.
struct ValentinVerdict {
    let mood: ValentinMood
    let message: String
    let lastWeek: Double
    let usualWeek: Double

    /// 7 derniers jours comparés à la moyenne par semaine des 4 semaines d'avant :
    /// autant ou plus → sourire ; au moins la moitié → neutre ; moins → larme.
    static func make(runs: [Run], now: Date = Date()) -> ValentinVerdict {
        let weekAgo = now.addingTimeInterval(-7 * 86_400)
        let fiveWeeksAgo = now.addingTimeInterval(-35 * 86_400)
        let lastWeek = runs.filter { $0.startDate > weekAgo && $0.startDate <= now }
            .reduce(0.0) { $0 + $1.distance }
        let before = runs.filter { $0.startDate > fiveWeeksAgo && $0.startDate <= weekAgo }
            .reduce(0.0) { $0 + $1.distance }
        let usual = before / 4

        #if DEBUG
        if let forced = UserDefaults.standard.string(forKey: "avis").flatMap(ValentinMood.init(rawValue:)) {
            return ValentinVerdict(mood: forced, message: message(for: forced), lastWeek: lastWeek, usualWeek: usual)
        }
        #endif

        let mood: ValentinMood
        if lastWeek <= 0 {
            mood = .triste
        } else if usual <= 0 || lastWeek >= usual {
            mood = .sourire
        } else if lastWeek >= usual / 2 {
            mood = .neutre
        } else {
            mood = .triste
        }
        return ValentinVerdict(mood: mood, message: message(for: mood), lastWeek: lastWeek, usualWeek: usual)
    }

    static func message(for mood: ValentinMood) -> String {
        switch mood {
        case .sourire:
            return "Wow, personne ne pourra jamais faire aussi bien que la meilleure des petites copines !"
        case .neutre:
            return "Allez, tu peux faire mieux, je crois en toi !!"
        case .triste, .fache:
            return "Tu es la meilleure, ne baisse pas les bras, je sais que tu peux faire encore mieux !"
        }
    }
}

/// Bouton « Demander l'avis de Valentin ».
struct AskValentinButton: View {
    let runs: [Run]
    @State private var verdict: ValentinVerdict?

    var body: some View {
        Button {
            verdict = ValentinVerdict.make(runs: runs)
        } label: {
            HStack(spacing: 12) {
                ValentinFace(mood: .neutre)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.orange.opacity(0.15)))
                    .clipShape(Circle())
                Text("Demander l'avis de Valentin")
                    .font(.headline)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "bubble.left.fill")
                    .foregroundStyle(.orange)
            }
            .padding(12)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .sheet(isPresented: Binding(get: { verdict != nil }, set: { if !$0 { verdict = nil } })) {
            if let verdict {
                ValentinOpinionView(verdict: verdict)
                    .presentationDetents([.large])
            }
        }
        #if DEBUG
        .task {
            if DemoData.screen == "avis" {
                try? await Task.sleep(for: .seconds(1))
                verdict = ValentinVerdict.make(runs: runs)
            }
        }
        #endif
    }
}

/// La tête de Valentin et sa bulle.
struct ValentinOpinionView: View {
    let verdict: ValentinVerdict
    @Environment(\.dismiss) private var dismiss
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    SpeechBubble(text: verdict.message)
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                        .scaleEffect(appeared ? 1 : 0.6, anchor: .bottom)
                        .opacity(appeared ? 1 : 0)

                    ValentinFace(mood: verdict.mood)
                        .frame(maxWidth: 280)
                        .background(Circle().fill(Color.orange.opacity(0.12)).padding(4))
                        .clipShape(Circle())
                        .padding(.top, 14)
                        .padding(.horizontal, 40)

                    VStack(spacing: 4) {
                        Text("7 derniers jours : \(Fmt.km(verdict.lastWeek, decimals: 1)) km")
                        if verdict.usualWeek > 0 {
                            Text("D'habitude : \(Fmt.km(verdict.usualWeek, decimals: 1)) km par semaine")
                        }
                    }
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 20)
                }
                .padding(.bottom, 24)
            }
            .navigationTitle("L'avis de Valentin")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Merci !") { dismiss() }
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.2)) { appeared = true }
        }
    }
}

/// Bulle de bande dessinée, avec sa pointe vers le bas.
private struct SpeechBubble: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(.title3, design: .rounded).weight(.bold))
            .multilineTextAlignment(.center)
            .foregroundStyle(.primary)
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity)
            .background(BubbleShape().fill(Color(.systemBackground)))
            .overlay(BubbleShape().stroke(Color.orange, lineWidth: 3))
            .padding(.bottom, 18)
    }
}

private struct BubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let body = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height - 18)
        var path = Path(roundedRect: body, cornerRadius: 26, style: .continuous)
        var tail = Path()
        tail.move(to: CGPoint(x: body.midX - 16, y: body.maxY - 1))
        tail.addLine(to: CGPoint(x: body.midX + 4, y: rect.maxY))
        tail.addLine(to: CGPoint(x: body.midX + 14, y: body.maxY - 1))
        path.addPath(tail)
        return path
    }
}
