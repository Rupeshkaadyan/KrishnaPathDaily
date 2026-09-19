import AVFoundation
import UIKit

// MARK: - UI Sound Effects
//
// Every asset is authored by `Tools/Audio/generate_audio.py` to one mastering
// standard: stereo 48 kHz AAC, peak-normalised for one-shots, loudness-normalised
// for the looping beds. The mix is therefore consistent by construction, and each
// effect's place in the hierarchy is expressed by `gain` below rather than by
// inconsistent source levels — which is what made the previous pack feel cheap
// (it spanned 40 dB, from −8 LUFS to −48 LUFS, with taps near-silent and one
// ambience blaring).
//
// Lookup goes through `AudioAssets`, which knows about the `Audio/` folder
// reference. A root-only lookup here is what left every one of these calls silent.

enum SoundEffect: String, CaseIterable {
    // Navigation & touch
    case tapSoft          = "tap_soft"
    case backSoft         = "back_soft"
    case pageTurn         = "page_turn"
    case toggleOn         = "toggle_on"
    case toggleOff        = "toggle_off"

    // Choosing and receiving guidance
    case selectMood       = "select_mood"
    case guidanceOpen     = "guidance_open"
    case verseReveal      = "verse_reveal"
    case wisdomUnlocked   = "wisdom_unlocked"

    // Practice
    case malaBead         = "mala_bead"
    case breathIn         = "breath_in"
    case breathOut        = "breath_out"
    case templeBell       = "temple_bell"
    case singingBowl      = "singing_bowl"
    case gongDeep         = "gong_deep"
    case conch            = "conch"

    // Completion & reward
    case lessonComplete   = "lesson_complete"
    case journalSaved     = "journal_saved"
    case prayerComplete   = "prayer_complete"
    case streakMilestone  = "streak_milestone"
    case chimePentatonic  = "chime_pentatonic"
    case waterDrop        = "water_drop"
    case diyaLight        = "diya_light"

    // System
    case notificationSoft = "notification_soft"
    case unlockShimmer    = "unlock_shimmer"
    case errorSoft        = "error_soft"

    var file: String { rawValue }

    /// Linear trim applied on top of the mastered level.
    /// Deliberately quiet at the top of the list — a repeated touch must never
    /// nag — and fuller for the rare, earned moments.
    var gain: Float {
        switch self {
        case .tapSoft:              return 0.34
        case .backSoft:             return 0.34
        case .pageTurn:             return 0.38
        case .toggleOn, .toggleOff: return 0.42
        case .selectMood:           return 0.50
        case .guidanceOpen:         return 0.46
        case .verseReveal:          return 0.60
        case .wisdomUnlocked:       return 0.62
        case .malaBead:             return 0.40
        case .breathIn, .breathOut: return 0.44
        case .templeBell:           return 0.70
        case .singingBowl:          return 0.62
        case .gongDeep:             return 0.66
        case .conch:                return 0.68
        case .lessonComplete:       return 0.64
        case .journalSaved:         return 0.56
        case .prayerComplete:       return 0.68
        case .streakMilestone:      return 0.78
        case .chimePentatonic:      return 0.72
        case .waterDrop:            return 0.52
        case .diyaLight:            return 0.58
        case .notificationSoft:     return 0.60
        case .unlockShimmer:        return 0.72
        case .errorSoft:            return 0.44
        }
    }
}

@MainActor
final class SoundEffects {
    static let shared = SoundEffects()

    // `players` is confined to the serial `queue` below (all access happens on it).
    private nonisolated(unsafe) var players: [String: AVAudioPlayer] = [:]
    private let queue = DispatchQueue(label: "kpd.sfx")

    // NOTE: the shared audio session is owned by AudioEngine (a polite, mixing
    // `.ambient` baseline that becomes `.playback` only while sound is actually
    // running). Re-setting the category here used to stomp on that session —
    // which is why ambient sounds could go silent after any UI tap.
    private init() {}

    private var enabled: Bool {
        // Tolerant read: UserProfile may not carry the field in old saved data.
        AppStore.shared.profile.soundEffectsEnabled
    }

    /// User-facing effects level, 0…1, applied on top of each effect's `gain`.
    /// Profiles written before this existed decode to the `UserProfile` default.
    private var masterVolume: Double { AppStore.shared.profile.soundEffectVolume }

    func play(_ effect: SoundEffect) {
        guard enabled else { return }
        let level = masterVolume * Double(effect.gain)
        guard level > 0 else { return }

        queue.async { [weak self] in
            guard let self else { return }
            let player: AVAudioPlayer
            if let cached = self.players[effect.file] {
                player = cached
            } else {
                guard let url = AudioAssets.url(named: effect.file),
                      let p = try? AVAudioPlayer(contentsOf: url) else { return }
                p.prepareToPlay()
                self.players[effect.file] = p
                player = p
            }
            player.volume = Float(level)
            player.currentTime = 0
            player.play()
        }
    }

    /// Warm every player before it is needed, so the first tap isn't late or
    /// clipped. Called once when the shell appears, off the first frame.
    func preload() {
        guard enabled else { return }
        let names = SoundEffect.allCases.map(\.file)
        queue.async { [weak self] in
            guard let self else { return }
            for name in names where self.players[name] == nil {
                guard let url = AudioAssets.url(named: name),
                      let p = try? AVAudioPlayer(contentsOf: url) else { continue }
                p.prepareToPlay()
                self.players[name] = p
            }
        }
    }

    /// Effects whose asset is missing from the bundle. Surfaced in Settings, so a
    /// packaging mistake becomes visible instead of silently muting the app.
    nonisolated static var missingAssets: [String] {
        SoundEffect.allCases.map(\.file).filter { !AudioAssets.exists($0) }
    }

    /// Drop cached players — used when the effects toggle is switched off, to
    /// release the memory back.
    func purge() {
        queue.async { [weak self] in self?.players.removeAll() }
    }
}

// MARK: - Convenience call sites

extension SoundEffects {
    /// Every smooth card tap in the app.
    static func tap() { shared.play(.tapSoft) }
    static func back() { shared.play(.backSoft) }
    static func page() { shared.play(.pageTurn) }
    static func toggle(_ on: Bool) { shared.play(on ? .toggleOn : .toggleOff) }

    /// Selecting a mood card on the picker.
    static func moodSelected() { shared.play(.selectMood) }
    /// Opening a verse / guidance screen.
    static func guidance() { shared.play(.guidanceOpen) }
    static func verseReveal() { shared.play(.verseReveal) }
    static func wisdomUnlocked() { shared.play(.wisdomUnlocked) }

    /// One bead of the mala.
    static func malaBead() { shared.play(.malaBead) }
    /// Japa mala round of 108 completed.
    static func malaRound() { shared.play(.wisdomUnlocked) }
    /// Breathing cue — in or out. A held breath is silent, which is what makes
    /// the cycle feel like breathing rather than a metronome.
    static func breath(_ phase: BreathPhase) {
        switch phase {
        case .inhale: shared.play(.breathIn)
        case .exhale: shared.play(.breathOut)
        case .hold:   break
        }
    }
    static func templeBell() { shared.play(.templeBell) }
    static func singingBowl() { shared.play(.singingBowl) }
    static func gong() { shared.play(.gongDeep) }
    static func conch() { shared.play(.conch) }

    /// Journal entry saved.
    static func journalSaved() { shared.play(.journalSaved) }
    /// Meditation or breathing session completed.
    static func sessionComplete() { shared.play(.prayerComplete) }
    /// Finish a Learn & Grow lesson.
    static func lessonComplete() { shared.play(.lessonComplete) }
    /// Streak milestone reached (7/21/30…).
    static func streak() { shared.play(.streakMilestone) }
    /// A completed ritual — the app's own chime, never an ambience loop.
    static func completionChime() { shared.play(.chimePentatonic) }
    static func waterDrop() { shared.play(.waterDrop) }
    static func diyaLit() { shared.play(.diyaLight) }

    static func error() { shared.play(.errorSoft) }
    static func unlocked() { shared.play(.unlockShimmer) }
}
