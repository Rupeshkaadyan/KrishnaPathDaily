import SwiftUI

// MARK: - Profile (lightweight, offline, no accounts)
struct UserProfile: Codable, Equatable {
    var name: String = "Seeker"
    var streakDays: Int = 0
    var reflections: Int = 0
    var meditations: Int = 0
    var onboarded: Bool = false
    var lastOpenDay: String = "" // yyyy-mm-dd for streak tracking
    var freezesAvailable: Int = 1 // streak freeze: 1 forgiveness per week (max 2)
    var lastFreezeGrantDay: String = ""
    var lastMilestone: Int = 0 // highest streak milestone celebrated
    var moodPicks: [String: Int] = [:] // mood name -> lifetime count (self-knowledge)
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
    /// A missed day consumes a streak freeze (if available) instead of resetting.
    private func touchStreak() {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let today = fmt.string(from: Date())
        guard profile.lastOpenDay != today else { return }

        // Grant one freeze per calendar week (max 2 stored)
        let weekAgo = fmt.string(from: Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date())
        if profile.lastFreezeGrantDay < weekAgo, profile.freezesAvailable < 2 {
            profile.freezesAvailable += 1
            profile.lastFreezeGrantDay = today
        }

        if let last = fmt.date(from: profile.lastOpenDay),
           let diff = Calendar.current.dateComponents([.day], from: last, to: Date()).day, diff == 1 {
            profile.streakDays += 1
        } else if profile.lastOpenDay.isEmpty {
            profile.streakDays = 1
        } else if profile.freezesAvailable > 0 {
            // Streak freeze: keep the streak alive, spend a freeze
            profile.freezesAvailable -= 1
        } else {
            profile.streakDays = 1
        }
        profile.lastOpenDay = today
    }

    // MARK: Streak milestones (7 / 21 / 30 / 50 / 100)
    static let milestones = [7, 21, 30, 50, 100]

    /// The milestone just reached on this open, if any (nil = none new).
    func newMilestone() -> Int? {
        let reached = Self.milestones.last { profile.streakDays >= $0 }
        guard let reached, reached > profile.lastMilestone else { return nil }
        profile.lastMilestone = reached
        persist()
        return reached
    }

    /// Personalized sankalpa for today (deterministic by date — everyone gets a fresh one each morning).
    func todaysSankalpa() -> (text: String, hindi: String) {
        let sankalpas: [(String, String)] = [
            ("Today I act — without worrying about results.", "आज मैं कर्म करूँगा — फल की चिंता किए बिना।"),
            ("Today I notice one thing I usually rush past.", "आज मैं एक वह चीज़ देखूँगा जिसे जल्दबाज़ी में छोड़ देता हूँ।"),
            ("Today I speak one sentence more gently than needed.", "आज मैं ज़रूरत से एक वाक्य अधिक कोमलता से कहूँगा।"),
            ("Today I let one small annoyance pass without a comment.", "आज मैं एक छोटी चिढ़ को बिना टिप्पणी जाने दूँगा।"),
            ("Today I do my work as an offering, not a performance.", "आज अपना काम प्रदर्शन नहीं, अर्पण मानकर करूँगा।"),
            ("Today I pause for three slow breaths before reacting.", "आज प्रतिक्रिया से पहले तीन धीमी साँसें लूँगा।"),
            ("Today I thank someone for something small and real.", "आज किसी को एक छोटी, सच्ची चीज़ के लिए धन्यवाद दूँगा।"),
            ("Today I sit with Krishna for two quiet minutes.", "आज मैं कृष्ण के साथ दो शांत मिनट बिताऊँगा।"),
            ("Today I finish one thing before starting another.", "आज एक काम पूरा करके ही दूसरा शुरू करूँगा।"),
            ("Today I forgive myself for yesterday's stumble.", "आज मैं कल की लड़खड़ाहट के लिए खुद को क्षमा करूँगा।"),
            ("Today I choose my own path, not the loudest one.", "आज मैं सबसे ऊँची आवाज़ नहीं, अपना रास्ता चुनूँगा।"),
            ("Today I rest without guilt when my body asks.", "आज जब शरीर विश्राम माँगे, बिना अपराधबोध के आराम करूँगा।")
        ]
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return sankalpas[day % sankalpas.count]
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

    /// Track which feelings the user checks — powers mood-history insight later.
    func logMoodPick(_ mood: String) {
        profile.moodPicks[mood, default: 0] += 1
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

// MARK: - Daily rotation lives in Sources/Shared/GitaVerses.swift (shared with the widget)
enum DailyVerse {
    static func todays() -> GitaVerse { verseOfTheDay() }
}
