import AVFoundation
import SwiftUI

// MARK: - Soft verse narration (Pro perk)
// Speaks the shloka (Hindi voice) then the translation (matched voice),
// at a calm slow rate. Pauses ambient sound while speaking.

@MainActor
final class NarrationEngine: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    static let shared = NarrationEngine()

    @Published var isSpeaking = false
    @Published var isPaused = false

    private let synth = AVSpeechSynthesizer()
    private var wasAmbientPlaying = false

    private override init() {
        super.init()
        synth.delegate = self
    }

    /// Deep, natural voice: prefer premium/enhanced-quality voices actually
    /// installed on this device, leaning masculine (reads as calm and grounded).
    ///
    /// Returns nil when the device simply has no voice for that language — which
    /// is exactly the case that used to make the speaker button look dead.
    private static func bestVoice(languages: [String]) -> AVSpeechSynthesisVoice? {
        let installed = AVSpeechSynthesisVoice.speechVoices()
        for language in languages {
            let candidates = installed.filter { $0.language.hasPrefix(language) }
            guard !candidates.isEmpty else {
                if let v = AVSpeechSynthesisVoice(language: language) { return v }
                continue
            }
            let masculine = ["aarav", "madhur", "hemant", "prabhat", "daniel", "alex",
                             "arthur", "gordon", "rishi", "aaron", "nathan", "tom",
                             "oliver", "srinivas", "ravi", "aman"]
            func score(_ v: AVSpeechSynthesisVoice) -> Int {
                var s = 0
                switch v.quality {
                case .premium: s += 100
                case .enhanced: s += 80
                default: break
                }
                if masculine.contains(v.name.lowercased()) { s += 25 }
                if v.language == language { s += 10 }
                return s
            }
            if let best = candidates.max(by: { score($0) < score($1) }) { return best }
        }
        return nil
    }

    /// Speak the whole verse: Sanskrit-ish (Hindi voice reads Devanagari best), then Hindi, then English.
    ///
    /// - Returns: `false` when this device has no usable voice at all, so the
    ///   caller can tell the user (instead of silently doing nothing).
    @discardableResult
    func speak(verse: GitaVerse, hindiLanguage: Bool) -> Bool {
        if isSpeaking { stop(); return true }   // second tap = stop

        // Voice chain: prefer Indian voices, then fall back to the closest match,
        // then to whatever the device speaks natively. Devanagari is readable by
        // the Hindi voices; if none exist we still narrate the meaning in English
        // rather than failing the whole feature.
        let hindiVoice = Self.bestVoice(languages: ["hi-IN", "hi"])
        let englishVoice = Self.bestVoice(languages: ["en-IN", "en-US", "en-GB", "en-AU"])
            ?? Self.bestVoice(languages: [AVSpeechSynthesisVoice.currentLanguageCode()])

        guard hindiVoice != nil || englishVoice != nil else { return false }

        configureSession()
        wasAmbientPlaying = AudioEngine.shared.current != nil
        if wasAmbientPlaying { AudioEngine.shared.pause() }

        let baseRate: Float = 0.40
        let deepPitch: Float = 0.82   // warmer, deeper chest voice

        // Sanskrit + Hindi: the Hindi voice if installed, otherwise let the
        // English voice attempt the Devanagari (better than skipping it silently).
        let devanagariVoice = hindiVoice ?? englishVoice
        if let v = devanagariVoice {
            let u = AVSpeechUtterance(string: verse.sanskrit.replacingOccurrences(of: "\n", with: " "))
            u.voice = v
            u.rate = baseRate
            u.pitchMultiplier = deepPitch
            u.preUtteranceDelay = 0.3
            u.postUtteranceDelay = 0.9
            u.volume = 1.0
            synth.speak(u)
        }
        if let v = devanagariVoice {
            let u = AVSpeechUtterance(string: verse.hindi)
            u.voice = v
            u.rate = baseRate
            u.pitchMultiplier = deepPitch
            u.postUtteranceDelay = 1.0
            u.volume = 1.0
            synth.speak(u)
        }
        if let v = englishVoice {
            let u = AVSpeechUtterance(string: verse.english)
            u.voice = v
            u.rate = baseRate - 0.02
            u.pitchMultiplier = deepPitch
            u.postUtteranceDelay = 0.5
            u.volume = 1.0
            synth.speak(u)
        }
        isSpeaking = true
        isPaused = false
        return true
    }

    func pauseOrResume() {
        if isPaused { synth.continueSpeaking(); isPaused = false }
        else { synth.pauseSpeaking(at: .word); isPaused = true }
    }

    func stop() {
        synth.stopSpeaking(at: .immediate)
        isSpeaking = false
        isPaused = false
        resumeAmbientIfNeeded()
    }

    private func configureSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch { /* non-fatal: narration still attempts */ }
    }

    private func resumeAmbientIfNeeded() {
        guard wasAmbientPlaying else { return }
        wasAmbientPlaying = false
        // The audio engine resumes whatever was playing when narration ends.
        // It observes this name — which is why the name now lives on `AudioEngine`
        // as a constant: the two halves previously had to agree on a bare string,
        // and nothing was listening at all.
        NotificationCenter.default.post(name: AudioEngine.resumeAmbientNotification,
                                       object: nil)
    }

    // Delegate
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            if !synth.isSpeaking {
                self.isSpeaking = false
                self.resumeAmbientIfNeeded()
            }
        }
    }
}
