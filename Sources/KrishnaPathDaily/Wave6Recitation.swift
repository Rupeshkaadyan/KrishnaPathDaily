import Foundation

// MARK: - Chapter recitation availability (the honest gate)
//
// A chapter is playable ONLY when an authentic recitation recording for it
// exists in the bundle: Resources/Audio/Recitation/recitation_ch<N>.m4a.
// Ambient recordings are never re-labeled as recitations and placeholders are
// never presented as real ones. The bundle currently ships none, so every
// chapter reports "no recording yet" — the screen (Phase E) shows an honest
// empty state instead of faking playback.

// MARK: - Availability

enum RecitationAvailability {
    static let subdirectory = "Recitation"

    static func url(for chapter: Int) -> URL? {
        Bundle.main.url(forResource: "recitation_ch\(chapter)", withExtension: "m4a", subdirectory: subdirectory)
            ?? Bundle.main.url(forResource: "recitation_ch\(chapter)", withExtension: "m4a")
    }

    static func hasAudio(for chapter: Int) -> Bool { url(for: chapter) != nil }

    static func chapters() -> [RecitationChapter] {
        gitaChapterInfos.map { ch in
            RecitationChapter(from: ch, hasAudio: hasAudio(for: ch.number))
        }
    }

    static var anyAvailable: Bool { (1...18).contains { hasAudio(for: $0) } }
}

// MARK: - Chapter snapshot

struct RecitationChapter: Identifiable, Equatable {
    let number: Int
    let nameEn: String
    let nameHi: String
    let nameSanskrit: String
    let verseCount: Int
    let hasAudio: Bool

    var id: Int { number }

    init(from ch: GitaChapterInfo, hasAudio: Bool) {
        self.number = ch.number
        self.nameEn = ch.nameEn
        self.nameHi = ch.nameHi
        self.nameSanskrit = ch.nameSanskrit
        self.verseCount = ch.verseCount
        self.hasAudio = hasAudio
    }
}

// MARK: - AppStore behaviour

extension AppStore {
    // Persistence (wired from the property's didSet in AppStore.swift).
    func persistRecitationState() {
        if let data = try? JSONEncoder().encode(recitationState) {
            UserDefaults.standard.set(data, forKey: "kpd.recitationState")
        }
    }

    // MARK: reads

    /// Chapters that actually have authentic recitation audio.
    var playableRecitationChapters: [RecitationChapter] {
        RecitationAvailability.chapters().filter { $0.hasAudio }
    }

    var recitationChapter: Int? { recitationState.chapter }
    var isRecitationLoaded: Bool { recitationState.isLoaded }
    var isRecitationPlaying: Bool { recitationState.isPlaying }

    // MARK: writes (state-level until Phase E wires AVPlayer)

    /// Load a chapter. Returns false when no authentic audio exists — the
    /// state then clears to the honest empty shape, never a fake session.
    @discardableResult
    func loadRecitationChapter(_ chapter: Int) -> Bool {
        guard RecitationAvailability.hasAudio(for: chapter) else {
            recitationState = RecitationState()
            return false
        }
        recitationState = RecitationState(chapter: chapter, isPlaying: false)
        return true
    }

    /// Mark the loaded chapter as playing (no-op when nothing is loaded).
    func playRecitation() {
        guard recitationState.isLoaded else { return }
        recitationState.isPlaying = true
    }

    /// Pause (no-op when nothing is loaded).
    func pauseRecitation() {
        guard recitationState.isLoaded else { return }
        recitationState.isPlaying = false
    }

    /// Clear the state entirely.
    func stopRecitation() {
        recitationState = RecitationState()
    }
}
