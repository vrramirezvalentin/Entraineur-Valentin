import SwiftUI
import SwiftData
import UIKit

/// Écran affiché à l'ouverture tant que le genou n'est pas guéri.
struct KneeLockView: View {
    /// « Tant pis, je ne t'écoute pas » : on laisse passer
    let onIgnore: () -> Void
    /// Afficher directement la citation (captures du simulateur)
    var startWithQuote = false

    @State private var quote: ChineseQuote?

    var body: some View {
        ZStack {
            if let quote {
                QuoteView(quote: quote)
                    .transition(.opacity)
            } else {
                lock
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: quote?.id)
        .onAppear {
            if startWithQuote {
                quote = ChineseQuotes.random()
            } else {
                VoiceAnnouncer.shared.playIfInstalled(.forbidden)
            }
        }
    }

    private var lock: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 1, green: 0.55, blue: 0.25), Color(red: 0.86, green: 0.18, blue: 0.20)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    Text("STOP !")
                        .font(.system(size: 44, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
                        .padding(.top, 12)

                    ZStack(alignment: .bottomTrailing) {
                        ValentinFace(mood: .fache)
                            .frame(maxWidth: 300)
                            .background(Circle().fill(.white.opacity(0.9)).padding(6))
                            .clipShape(Circle())
                            .overlay(Circle().stroke(.white, lineWidth: 6))
                            .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
                        WaggingFinger()
                            .frame(width: 92, height: 92)
                            .offset(x: 18, y: 6)
                    }
                    .padding(.horizontal, 30)

                    Text("Tu n'as pas l'autorisation d'utiliser ce super programme tant que tu as mal au genou !")
                        .font(.title3.weight(.bold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color(red: 0.35, green: 0.05, blue: 0.05))
                        .padding(18)
                        .frame(maxWidth: .infinity)
                        .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)

                    VStack(spacing: 12) {
                        Button {
                            quote = ChineseQuotes.random()
                        } label: {
                            Text("Je suis sage, je ne cours pas tant que je ne suis pas guérie")
                                .font(.headline)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white)
                                .padding(.vertical, 14)
                                .padding(.horizontal, 18)
                                .frame(maxWidth: .infinity)
                                .background(Color(red: 0.13, green: 0.55, blue: 0.30),
                                            in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }

                        Button(action: onIgnore) {
                            Text("Tant pis, je ne t'écoute pas, gngngn")
                                .font(.subheadline.weight(.semibold))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.white)
                                .padding(.vertical, 12)
                                .padding(.horizontal, 18)
                                .frame(maxWidth: .infinity)
                                .background(.white.opacity(0.18),
                                            in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(.white.opacity(0.6), lineWidth: 1))
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}

/// La citation chinoise, puis l'appli se ferme.
struct QuoteView: View {
    let quote: ChineseQuote

    @Environment(\.modelContext) private var context
    @State private var remaining = 15
    @State private var closing = false

    var body: some View {
        ZStack {
            ricePaper.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 22) {
                    InkPortrait(figure: quote.figure)
                        .frame(maxWidth: 240)
                        .padding(.top, 24)

                    Text(quote.author)
                        .font(.system(.title2, design: .serif).weight(.bold))
                        .foregroundStyle(Color(red: 0.15, green: 0.12, blue: 0.10))

                    Text(quote.french)
                        .font(.system(.title3, design: .serif))
                        .italic()
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color(red: 0.15, green: 0.12, blue: 0.10))
                        .padding(.horizontal, 8)

                    Text(quote.chinese)
                        .font(.system(.title2, design: .serif).weight(.semibold))
                        .foregroundStyle(sealRed)

                    Text(quote.source)
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    Button {
                        Task { await closeApp() }
                    } label: {
                        Text(closing ? "À bientôt…" : "Repose-toi bien, à bientôt (\(remaining) s)")
                            .font(.headline)
                            .monospacedDigit()
                            .foregroundStyle(ricePaper)
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity)
                            .background(Color(red: 0.15, green: 0.12, blue: 0.10),
                                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .disabled(closing)
                    .padding(.top, 6)
                }
                .padding(.horizontal, 26)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .task {
            #if DEBUG
            if DemoData.isEnabled { return }    // captures du simulateur : on ne ferme pas
            #endif
            while remaining > 0 {
                try? await Task.sleep(for: .seconds(1))
                if Task.isCancelled { return }
                remaining -= 1
            }
            await closeApp()
        }
    }

    /// Recopie les pas du jour, puis ferme l'appli.
    private func closeApp() async {
        guard !closing else { return }
        closing = true
        await ActivityArchiver.archive(in: context)
        try? await Task.sleep(for: .milliseconds(400))
        #if DEBUG
        if DemoData.isEnabled { return }
        #endif
        // iOS ne prévoit pas qu'une appli se ferme seule ; l'appli n'étant pas sur l'App Store,
        // on peut le faire. On passe d'abord à l'écran d'accueil pour que ce soit plus doux.
        UIControl().sendAction(#selector(URLSessionTask.suspend), to: UIApplication.shared, for: nil)
        try? await Task.sleep(for: .milliseconds(600))
        exit(0)
    }
}
