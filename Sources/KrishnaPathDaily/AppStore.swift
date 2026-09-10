import SwiftUI

// MARK: - Profile (lightweight, offline, no accounts)
struct UserProfile: Codable, Equatable {
    var name: String = "Seeker"
    var streakDays: Int = 0
    var reflections: Int = 0
    var meditations: Int = 0
    var onboarded: Bool = false
    var lastOpenDay: String = "" // yyyy-mm-dd for streak tracking
}

// MARK: - Journal entry
struct JournalEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    var text: String
    var gratitude: String
    var mood: String?

    init(id: UUID = UUID(), date: Date = Date(), text: String = "", gratitude: String = "", mood: String? = nil) {
        self.id = id; self.date = date; self.text = text; self.gratitude = gratitude; self.mood = mood
    }
}

// MARK: - Saved verse (bookmark)
struct SavedVerse: Identifiable, Codable, Equatable {
    let id: String // chapter·verse
    let date: Date
}

// MARK: - App Store (single source of app state, persisted)
@MainActor
final class AppStore: ObservableObject {
    static let shared = AppStore()

    @Published var profile: UserProfile { didSet { persist() } }
    @Published var journal: [JournalEntry] { didSet { persist() } }
    @Published var savedVerses: [SavedVerse] { didSet { persist() } }

    private init() {
        let d = UserDefaults.standard
        if let data = d.data(forKey: "kpd.profile"),
           let p = try? JSONDecoder().decode(UserProfile.self, from: data) {
            profile = p
        } else {
            profile = UserProfile(name: UserDefaults.standard.string(forKey: "kpd.name") ?? "Seeker")
        }
        if let data = d.data(forKey: "kpd.journal"),
           let j = try? JSONDecoder().decode([JournalEntry].self, from: data) {
            journal = j
        } else { journal = [] }
        if let data = d.data(forKey: "kpd.saved"),
           let s = try? JSONDecoder().decode([SavedVerse].self, from: data) {
            savedVerses = s
        } else { savedVerses = [] }
        touchStreak()
    }

    /// Streak: +1 on first open of a new calendar day.
    private func touchStreak() {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let today = fmt.string(from: Date())
        guard profile.lastOpenDay != today else { return }
        if let last = fmt.date(from: profile.lastOpenDay),
           let diff = Calendar.current.dateComponents([.day], from: last, to: Date()).day, diff == 1 {
            profile.streakDays += 1
        } else if profile.lastOpenDay.isEmpty {
            profile.streakDays = 1
        } else {
            profile.streakDays = 1
        }
        profile.lastOpenDay = today
    }

    func completeOnboarding(name: String) {
        profile.onboarded = true
        if !name.trimmingCharacters(in: .whitespaces).isEmpty {
            profile.name = name.trimmingCharacters(in: .whitespaces)
        }
        if profile.streakDays == 0 { profile.streakDays = 1 }
        persist()
    }

    func addJournal(_ entry: JournalEntry) {
        journal.insert(entry, at: 0)
        profile.reflections = journal.count
    }

    func toggleSaved(_ ref: String) {
        if let idx = savedVerses.firstIndex(where: { $0.id == ref }) {
            savedVerses.remove(at: idx)
        } else {
            savedVerses.insert(SavedVerse(id: ref, date: Date()), at: 0)
        }
    }

    func isSaved(_ ref: String) -> Bool {
        savedVerses.contains { $0.id == ref }
    }

    private func persist() {
        let d = UserDefaults.standard
        if let data = try? JSONEncoder().encode(profile) { d.set(data, forKey: "kpd.profile") }
        if let data = try? JSONEncoder().encode(journal) { d.set(data, forKey: "kpd.journal") }
        if let data = try? JSONEncoder().encode(savedVerses) { d.set(data, forKey: "kpd.saved") }
    }
}

// MARK: - Daily rotation (deterministic verse-of-the-day; same all day, new tomorrow)
enum DailyVerse {
    static func todays() -> GitaVerse {
        let all = gitaVersesByMood.values.flatMap { $0 }
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return all[day % all.count]
    }
}
