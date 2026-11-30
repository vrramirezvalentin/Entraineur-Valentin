import Foundation
import AVFoundation

/// Ce que l'appli annonce à voix haute pendant une course.
enum Announcement: Sendable {
    case start
    case pause
    case resume
    case kilometer(index: Int, total: Double, split: Double)
    case finish(distance: Double, total: Double)
    /// Écran du genou (uniquement avec la voix de Valentin)
    case forbidden

    /// Texte lu par la voix de l'iPhone.
    var text: String? {
        switch self {
        case .start: return "C'est parti !"
        case .pause: return "Pause"
        case .resume: return "Reprise"
        case .kilometer(let k, let total, let split):
            return "\(k) kilomètre\(k > 1 ? "s" : ""). Temps \(Fmt.spokenDuration(total)). Dernier kilomètre en \(Fmt.spokenDuration(split))."
        case .finish(let distance, let total):
            return "Course terminée. \(Fmt.km(distance, decimals: 1)) kilomètres en \(Fmt.spokenDuration(total))."
        case .forbidden: return nil
        }
    }

    /// Morceaux enregistrés par Valentin, assemblés dans l'ordre (nil si impossible).
    var clips: [String]? {
        switch self {
        case .start: return ["P01"]
        case .pause: return ["P02"]
        case .resume: return ["P03"]
        case .forbidden: return ["P08"]
        case .kilometer(let k, let total, let split):
            guard let n = VoiceClips.number(k, feminine: false),
                  let t = VoiceClips.duration(total),
                  let s = VoiceClips.duration(split) else { return nil }
            return [n, k > 1 ? "U02" : "U01", "P05"] + t + ["P06"] + s
        case .finish(let distance, let total):
            guard let d = VoiceClips.distance(distance), let t = VoiceClips.duration(total) else { return nil }
            return ["P04"] + d + ["U02", "P07"] + t
        }
    }
}

/// Noms des enregistrements de Valentin (fichiers Voix/<nom>.m4a dans l'appli).
enum VoiceClips {
    static let phrases = ["P01", "P02", "P03", "P04", "P05", "P06", "P07", "P08"]
    static let units = ["U01", "U02", "U03", "U04", "U05", "U06", "U07", "U08"]
    static let numbers = ["N01f"] + (0...59).map { String(format: "N%02d", $0) }
    static let all = phrases + units + numbers

    static func url(_ name: String) -> URL? {
        Bundle.main.url(forResource: name, withExtension: "m4a", subdirectory: "Voix")
    }

    static var installedCount: Int { all.filter { url($0) != nil }.count }
    static var isComplete: Bool { installedCount == all.count }

    /// « un » / « une » selon le mot qui suit (une minute, un kilomètre).
    static func number(_ n: Int, feminine: Bool) -> String? {
        guard (0...59).contains(n) else { return nil }
        return n == 1 && feminine ? "N01f" : String(format: "N%02d", n)
    }

    /// Même découpage que la voix de l'iPhone : « 1 heure 5 minutes », « 16 minutes 42 », « 40 secondes ».
    static func duration(_ seconds: Double) -> [String]? {
        let t = max(0, Int(seconds.rounded()))
        let h = t / 3600, m = (t % 3600) / 60, s = t % 60
        if h > 0 {
            guard let hh = number(h, feminine: true) else { return nil }
            var clips = [hh, h > 1 ? "U04" : "U03"]
            if m > 0, let mm = number(m, feminine: true) { clips += [mm, m > 1 ? "U06" : "U05"] }
            return clips
        }
        if m > 0 {
            guard let mm = number(m, feminine: true) else { return nil }
            var clips = [mm, m > 1 ? "U06" : "U05"]
            if s > 0, let ss = number(s, feminine: true) { clips.append(ss) }
            return clips
        }
        guard let ss = number(s, feminine: true) else { return nil }
        return [ss, "U07"]
    }

    /// « 8 virgule 4 » kilomètres (un chiffre après la virgule, comme l'affichage).
    static func distance(_ meters: Double) -> [String]? {
        let tenths = Int((meters / 100).rounded())
        let whole = tenths / 10, decimal = tenths % 10
        guard let w = number(whole, feminine: false) else { return nil }
        if decimal == 0 { return [w] }
        guard let d = number(decimal, feminine: false) else { return nil }
        return [w, "U08", d]
    }
}

/// Parle avec la voix de Valentin (mode Valentin activé et enregistrements installés),
/// sinon avec la voix de l'iPhone. La musique baisse le temps de l'annonce.
/// Toujours utilisé depuis le fil principal.
final class VoiceAnnouncer: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = VoiceAnnouncer()

    private let speech = AVSpeechSynthesizer()
    private var player: AVQueuePlayer?
    private var endObserver: NSObjectProtocol?

    override init() {
        super.init()
        speech.delegate = self
    }

    var valentinMode: Bool { UserDefaults.standard.bool(forKey: "valentinMode") }

    func announce(_ announcement: Announcement) {
        guard UserDefaults.standard.bool(forKey: "voice") else { return }
        if valentinMode, let clips = announcement.clips, play(clips) { return }
        guard let text = announcement.text else { return }
        activateAudio()
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "fr-FR")
        speech.speak(utterance)
    }

    /// Joue une phrase de Valentin seule (par exemple sur l'écran du genou), si elle est installée.
    @discardableResult
    func playIfInstalled(_ announcement: Announcement) -> Bool {
        guard let clips = announcement.clips else { return false }
        return play(clips)
    }

    /// Joue les morceaux à la suite. Faux s'il en manque un (on garde alors la voix de l'iPhone).
    private func play(_ names: [String]) -> Bool {
        let urls = names.compactMap(VoiceClips.url)
        guard !urls.isEmpty, urls.count == names.count else { return false }
        stopClips()
        activateAudio()
        let items = urls.map { AVPlayerItem(url: $0) }
        let queue = AVQueuePlayer(items: items)
        player = queue
        if let last = items.last {
            endObserver = NotificationCenter.default.addObserver(
                forName: AVPlayerItem.didPlayToEndTimeNotification, object: last, queue: .main
            ) { [weak self] _ in
                self?.finishedClips()
            }
        }
        queue.play()
        return true
    }

    private func stopClips() {
        player?.pause()
        player = nil
        if let endObserver { NotificationCenter.default.removeObserver(endObserver) }
        endObserver = nil
    }

    private func finishedClips() {
        stopClips()
        releaseAudioIfIdle()
    }

    private func activateAudio() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .voicePrompt,
                                 options: [.duckOthers, .interruptSpokenAudioAndMixWithOthers])
        try? session.setActive(true)
    }

    private func releaseAudioIfIdle() {
        guard !speech.isSpeaking, player == nil else { return }
        // Rend le volume à la musique
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.releaseAudioIfIdle() }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.releaseAudioIfIdle() }
    }
}
