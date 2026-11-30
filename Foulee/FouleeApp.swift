import SwiftUI
import SwiftData
import BackgroundTasks

@main
struct FouleeApp: App {
    /// Tâche de fond qui recopie les pas de l'iPhone dans l'archive, même sans ouvrir l'appli.
    static let archiveTaskID = "app.foulee.perso.k7r2.archive"

    @State private var tracker = RunTracker()
    @State private var activity = ActivityStore()
    @Environment(\.scenePhase) private var scenePhase
    private let container: ModelContainer

    init() {
        UserDefaults.standard.register(defaults: ["voice": true, "valentinMode": true, "kneeHealed": false])
        do {
            container = try ModelContainer(for: Run.self, DaySummary.self)
        } catch {
            fatalError("Impossible d'ouvrir les données : \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(tracker)
                .environment(activity)
                .tint(.orange)
        }
        .modelContainer(container)
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { Self.scheduleArchive() }
        }
        .backgroundTask(.appRefresh(Self.archiveTaskID)) {
            await Self.runArchive(container: container)
        }
    }

    /// Demande à iOS de relancer l'archivage dans quelques heures (iOS choisit le moment exact).
    static func scheduleArchive() {
        let request = BGAppRefreshTaskRequest(identifier: archiveTaskID)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 4 * 3600)
        try? BGTaskScheduler.shared.submit(request)
    }

    @MainActor
    static func runArchive(container: ModelContainer) async {
        scheduleArchive()
        let context = ModelContext(container)
        await ActivityArchiver.archive(in: context)
    }
}

struct ContentView: View {
    enum Tab: Hashable { case today, record, history, stats }

    @State private var tab: Tab = .record
    @State private var demoRun: Run?
    @State private var demoFlyover: DemoFlyover?
    @State private var showRecovered = false
    /// Écran « interdit de courir » : affiché dès l'ouverture tant que le genou n'est pas guéri
    @State private var showLock = ContentView.lockAtLaunch
    @State private var lockStartsWithQuote = ContentView.quoteAtLaunch
    @State private var backgroundSince: Date?
    @AppStorage("kneeHealed") private var kneeHealed = false
    @Environment(\.modelContext) private var context
    @Environment(RunTracker.self) private var tracker
    @Environment(ActivityStore.self) private var activity
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView(selection: $tab) {
            RecordView()
                .tabItem { Label("Courir", systemImage: "figure.run") }
                .tag(Tab.record)
            Group {
                if let run = demoRun {
                    NavigationStack { RunDetailView(run: run) }
                } else {
                    HistoryView()
                }
            }
            .tabItem { Label("Historique", systemImage: "list.bullet") }
            .tag(Tab.history)
            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.bar.fill") }
                .tag(Tab.stats)
            TodayView()
                .tabItem { Label("Général", systemImage: "heart.fill") }
                .tag(Tab.today)
        }
        #if DEBUG
        .overlay {
            if DemoData.screen == "portraits" { PortraitGallery() }
        }
        #endif
        .overlay {
            if showLock {
                KneeLockView(onIgnore: {
                    withAnimation(.easeInOut(duration: 0.35)) { showLock = false }
                }, startWithQuote: lockStartsWithQuote)
                .transition(.opacity)
            }
        }
        .fullScreenCover(item: $demoFlyover) { item in
            FlyoverView(run: item.run, start: item.start)
        }
        .alert("Course récupérée", isPresented: $showRecovered) {
            Button("Voir l'historique") { tab = .history }
            Button("OK", role: .cancel) {}
        } message: {
            Text("L'appli s'était fermée pendant ta dernière course. Ce qui avait été enregistré a été sauvegardé dans l'historique.")
        }
        .task {
            if tracker.recoverInterruptedRun(in: context) != nil {
                showRecovered = true
            }
            await setUpDemo()
            // Archive des pas à chaque ouverture, quel que soit l'onglet affiché
            await activity.refresh(in: context)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                // Retour dans l'appli après plus de 30 minutes : c'est une nouvelle « ouverture »
                if let since = backgroundSince, Date().timeIntervalSince(since) > 30 * 60,
                   !kneeHealed, tracker.state == .idle, ContentView.lockAllowedInTests {
                    lockStartsWithQuote = false
                    showLock = true
                }
                backgroundSince = nil
                Task { await activity.refresh(in: context) }
            } else if phase == .background {
                backgroundSince = Date()
                activity.stopLive()
            }
        }
    }

    private static var lockAtLaunch: Bool {
        !UserDefaults.standard.bool(forKey: "kneeHealed") && lockAllowedInTests
    }

    /// Captures du simulateur : l'écran du genou n'apparaît que lorsqu'on le demande.
    private static var lockAllowedInTests: Bool {
        #if DEBUG
        let screen = DemoData.screen
        if !screen.isEmpty { return screen == "lock" || screen == "quote" }
        #endif
        return true
    }

    private static var quoteAtLaunch: Bool {
        #if DEBUG
        return DemoData.screen == "quote"
        #else
        return false
        #endif
    }

    /// Mode démo pour les captures dans le simulateur (builds Debug uniquement).
    @MainActor
    private func setUpDemo() async {
        #if DEBUG
        // -screen fonctionne aussi sans -demo, pour tester le tout premier lancement (aucune course)
        guard DemoData.isEnabled || !DemoData.screen.isEmpty else { return }
        DemoData.seedIfNeeded(context)
        // La plus récente course « de démo » (on ignore les petites courses créées par les tests)
        var descriptor = FetchDescriptor<Run>(predicate: #Predicate { $0.distance > 2000 },
                                              sortBy: [SortDescriptor(\.startDate, order: .reverse)])
        descriptor.fetchLimit = 1
        let latest = try? context.fetch(descriptor).first

        switch DemoData.screen {
        case "today":
            tab = .today
        case "history":
            tab = .history
        case "detail":
            demoRun = latest
            tab = .history
        case "stats", "avis":
            tab = .stats
        case "settings":
            tab = .today
        case "flyover":
            demoFlyover = latest.map { DemoFlyover(run: $0, start: .play) }
        case "flyoverStill":
            demoFlyover = latest.map { DemoFlyover(run: $0, start: .still) }
        case "export":
            demoFlyover = latest.map { DemoFlyover(run: $0, start: .export) }
        case "running":
            tab = .record
            try? await Task.sleep(for: .seconds(4))
            tracker.start()
        default:
            tab = .record
        }
        #endif
    }
}

/// Survol ouvert automatiquement en mode démo, avec la façon de le démarrer.
struct DemoFlyover: Identifiable {
    let run: Run
    let start: FlyoverView.Start
    var id: PersistentIdentifier { run.persistentModelID }
}
