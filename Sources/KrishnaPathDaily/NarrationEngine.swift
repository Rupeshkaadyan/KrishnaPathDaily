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
    private static func bestVoice(language: String) -> AVSpeechSynthesisVoice? {
        let candidates = AVSpeechSynthesisVoice.speechVoices().filter { $0.language.hasPrefix(language) }
        guard !candidates.isEmpty else { return AVSpeechSynthesisVoice(language: language) }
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
        return candidates.max { score($0) < score($1) }
    }

    /// Speak the whole verse: Sanskrit-ish (Hindi voice reads Devanagari best), then Hindi, then English.
    func speak(verse: GitaVerse, hindiLanguage: Bool) {
        guard !isSpeaking else { stop(); return }
        configureSession()
        wasAmbientPlaying = AudioEngine.shared.current != nil
        if wasAmbientPlaying { AudioEngine.shared.pause() }

        let hindiVoice = Self.bestVoice(language: "hi-IN")
        let englishVoice = Self.bestVoice(language: "en-IN") ?? Self.bestVoice(language: "en-US")
        let baseRate: Float = 0.40
        let deepPitch: Float = 0.82   // warmer, deeper chest voice

        if let v = hindiVoice {
            let u = AVSpeechUtterance(string: verse.sanskrit.replacingOccurrences(of: "\n", with: " "))
            u.voice = v
            u.rate = baseRate
            u.pitchMultiplier = deepPitch
            u.preUtteranceDelay = 0.3
            u.postUtteranceDelay = 0.9
            synth.speak(u)
        }
        if let v = hindiVoice {
            let u = AVSpeechUtterance(string: verse.hindi)
            u.voice = v
            u.rate = baseRate
            u.pitchMultiplier = deepPitch
            u.postUtteranceDelay = 1.0
            synth.speak(u)
        }
        if let v = englishVoice {
            let u = AVSpeechUtterance(string: verse.english)
            u.voice = v
            u.rate = baseRate - 0.02
            u.pitchMultiplier = deepPitch
            u.postUtteranceDelay = 0.5
            u.volume = 0.9
            synth.speak(u)
        }
        isSpeaking = true
        isPaused = false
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
        // Ambient engine resumes what was playing when narration ends
        NotificationCenter.default.post(name: .init("kpd.resumeAmbient"), object: nil)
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
