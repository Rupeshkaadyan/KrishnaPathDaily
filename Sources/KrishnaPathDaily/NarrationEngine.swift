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

    /// Speak the whole verse: Sanskrit-ish (Hindi voice reads Devanagari best), then Hindi, then English.
    func speak(verse: GitaVerse, hindiLanguage: Bool) {
        guard !isSpeaking else { stop(); return }
        configureSession()
        wasAmbientPlaying = AudioEngine.shared.current != nil
        if wasAmbientPlaying { AudioEngine.shared.pause() }

        let hindiVoice = AVSpeechSynthesisVoice(language: "hi-IN")
        let englishVoice = AVSpeechSynthesisVoice(language: "en-IN") ?? AVSpeechSynthesisVoice(language: "en-US")

        if let v = hindiVoice {
            let u = AVSpeechUtterance(string: verse.sanskrit.replacingOccurrences(of: "\n", with: " "))
            u.voice = v
            u.rate = 0.42
            u.pitchMultiplier = 0.95
            u.postUtteranceDelay = 0.6
            synth.speak(u)
        }
        if let v = hindiVoice {
            let u = AVSpeechUtterance(string: verse.hindi)
            u.voice = v
            u.rate = 0.42
            u.postUtteranceDelay = 0.8
            synth.speak(u)
        }
        if let v = englishVoice {
            let u = AVSpeechUtterance(string: verse.english)
            u.voice = v
            u.rate = 0.40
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
