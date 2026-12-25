import ActivityKit
import AVFoundation

/// The pets' sounds. In front of the app a player plays them; otherwise the island's own alert does,
/// so that the silent switch counts in both cases.
@MainActor
enum Voice {
    enum Cry: String { case happy, mad, love, poke }

    static let key = "sounds", speakKey = "speakLines"
    /// The app is on the screen.
    static var inFront = false
    private static var player: AVAudioPlayer?
    private static let speaker = AVSpeechSynthesizer()

    static var on: Bool { UserDefaults.standard.object(forKey: key) as? Bool ?? true }

    static func file(_ cry: Cry, _ pet: Pet) -> String { "\(pet.picture ?? "pet")-\(cry.rawValue)" }

    static func alert(_ cry: Cry?, _ pet: Pet) -> AlertConfiguration.AlertSound {
        .named((on ? cry.map { file($0, pet) } ?? "silent" : "silent") + ".caf")
    }

    static func play(_ cry: Cry, _ pet: Pet) {
        guard on, let url = Bundle.main.url(forResource: file(cry, pet), withExtension: "caf") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        player = try? AVAudioPlayer(contentsOf: url)
        player?.play()
    }

    /// Reads a line aloud with the system's voice. Only in the app.
    static func say(_ line: String, _ pet: Pet, _ l: Lang) {
        guard inFront, UserDefaults.standard.bool(forKey: speakKey) else { return }
        speaker.stopSpeaking(at: .immediate)
        let words = AVSpeechUtterance(string: line)
        words.voice = AVSpeechSynthesisVoice(language: l == .en ? "en-US" : l == .hans ? "zh-CN" : "zh-TW")
        words.preUtteranceDelay = on ? 0.7 : 0
        switch pet {
        case .claudia: words.pitchMultiplier = 0.95; words.rate = 0.46
        case .whale: words.pitchMultiplier = 1.4; words.rate = 0.48
        case .dragon: words.pitchMultiplier = 0.75; words.rate = 0.42
        case .imp: words.pitchMultiplier = 1.55; words.rate = 0.55
        default: words.pitchMultiplier = 1.8; words.rate = 0.52
        }
        speaker.speak(words)
    }
}
