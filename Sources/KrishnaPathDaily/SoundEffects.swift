import AVFoundation
import UIKit

// MARK: - UI Sound Effects (from the original Krishna Path asset pack)
// One shared AVAudioPlayer per effect, preloaded lazily. Respects the
// user's Sound Effects toggle and the device silent switch.

enum SoundEffect: String, CaseIterable {
    case tapSoft        = "tap_soft"
    case selectMood     = "select_mood"
    case guidanceOpen   = "guidance_open"
    case lessonComplete = "lesson_complete"
    case journalSaved   = "journal_saved"
    case prayerComplete = "prayer_complete"
    case wisdomUnlocked = "wisdom_unlocked"
    case streakMilestone = "streak_milestone"
    case notificationSoft = "notification_soft"
    case templeBell = "temple_bell"
    case breathCalm = "breath_calm"

    var file: String { rawValue }
}

@MainActor
final class SoundEffects {
    static let shared = SoundEffects()
    // players is confined to the serial `queue` below (all access happens on it).
    private nonisolated(unsafe) var players: [String: AVAudioPlayer] = [:]
    private let queue = DispatchQueue(label: "kpd.sfx")

    private init() {
        // Short UI sounds must play even when the ambient session is running.
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
    }

    private var enabled: Bool {
        // Tolerant read: UserProfile may not carry the field in old saved data.
        AppStore.shared.profile.soundEffectsEnabled
    }

    func play(_ effect: SoundEffect) {
        guard enabled else { return }
        queue.async { [weak self] in
            guard let self else { return }
            let player: AVAudioPlayer
            if let cached = self.players[effect.file] {
                player = cached
            } else {
                guard let url = Bundle.main.url(forResource: effect.file, withExtension: "m4a"),
                      let p = try? AVAudioPlayer(contentsOf: url) else { return }
                p.prepareToPlay()
                p.volume = 0.55
                self.players[effect.file] = p
                player = p
            }
            player.currentTime = 0
            player.play()
        }
    }
}

// MARK: - Convenience call sites
extension SoundEffects {
    /// Every smooth card tap in the app.
    static func tap() { shared.play(.tapSoft) }
    /// Selecting a mood card on the picker.
    static func moodSelected() { shared.play(.selectMood) }
    /// Opening a verse / guidance screen.
    static func guidance() { shared.play(.guidanceOpen) }
    /// Journal entry saved.
    static func journalSaved() { shared.play(.journalSaved) }
    /// Meditation or breathing session completed.
    static func sessionComplete() { shared.play(.prayerComplete) }
    /// Finish a Learn & Grow lesson.
    static func lessonComplete() { shared.play(.lessonComplete) }
    /// Japa mala round of 108 completed.
    static func malaRound() { shared.play(.wisdomUnlocked) }
    /// Streak milestone reached (7/21/30…).
    static func streak() { shared.play(.streakMilestone) }
    static func templeBell() { shared.play(.templeBell) }
    static func breathCalm() { shared.play(.breathCalm) }
}
