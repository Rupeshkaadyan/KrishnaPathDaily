import SwiftUI
import WidgetKit

// MARK: - Profile (lightweight, offline, no accounts)
// Tolerant decoding: missing or extra fields never wipe a user's data.
/// The ritual surfaces a user can return to with one tap from Home. Raw
/// strings in the profile (not this enum) so old/unknown values decode.
enum RitualKind: String, CaseIterable {
    case mood, jar, diya, breathe, verse, mala
    var route: DeepLink.Route {
        switch self {
        case .mood: return .mood("")
        case .jar: return .jar
        case .diya: return .todayStep
        case .breathe: return .meditate
        case .verse: return .verse
        case .mala: return .mala
        }
    }
}

struct UserProfile: Codable, Equatable {
    enum CodingKeys: String, CodingKey {
        case name, streakDays, reflections, meditations, onboarded, lastOpenDay
        case freezesAvailable, lastFreezeGrantDay, lastMilestone, moodPicks
        case collections, lastKarmaDoneDay, textScale, moodLogByDay, meditationsByDay
        case malaBeadsToday, malaLastCountDay, malaRoundsLifetime, malaRoundsByDay, gratitudeEntries
        case soundEffectsEnabled, soundEffectVolume, hapticsEnabled, visitedChapters, journalLockEnabled
        case coachMoodTipSeen
        case diyaLitDay, diyaLitDaysTotal, diyaRitualDoneDay
        case practiceMinutesLifetime, practiceMinutesByDay, practiceDays
        case lastRitualKind, lastRitualDay
        case streakAckDay, streakAckCount
    }

    init(name: String = "Seeker", streakDays: Int = 0, reflections: Int = 0, meditations: Int = 0,
         onboarded: Bool = false, lastOpenDay: String = "", freezesAvailable: Int = 1,
         lastFreezeGrantDay: String = "", lastMilestone: Int = 0, moodPicks: [String: Int] = [:],
         collections: [String: [String]] = [:], lastKarmaDoneDay: String = "", textScale: Double = 1.0,
         moodLogByDay: [String: [String]] = [:], meditationsByDay: [String: Int] = [:],
         malaBeadsToday: Int = 0, malaLastCountDay: String = "", malaRoundsLifetime: Int = 0,
         malaRoundsByDay: [String: Int] = [:], gratitudeEntries: [GratitudeEntry] = [],
         soundEffectsEnabled: Bool = true, soundEffectVolume: Double = 0.85,
         hapticsEnabled: Bool = true,
         visitedChapters: [Int] = [],
         journalLockEnabled: Bool = false,
         coachMoodTipSeen: Bool = false,
         diyaLitDay: String = "", diyaLitDaysTotal: Int = 0, diyaRitualDoneDay: String = "",
         practiceMinutesLifetime: Int = 0, practiceMinutesByDay: [String: Int] = [:],
         practiceDays: [String] = [],
         lastRitualKind: String = "", lastRitualDay: String = "",
         streakAckDay: String = "", streakAckCount: Int = 0) {
        self.name = name; self.streakDays = streakDays; self.reflections = reflections
        self.meditations = meditations; self.onboarded = onboarded; self.lastOpenDay = lastOpenDay
        self.freezesAvailable = freezesAvailable; self.lastFreezeGrantDay = lastFreezeGrantDay
        self.lastMilestone = lastMilestone; self.moodPicks = moodPicks
        self.collections = collections; self.lastKarmaDoneDay = lastKarmaDoneDay
        self.textScale = textScale
        self.moodLogByDay = moodLogByDay
        self.meditationsByDay = meditationsByDay
        self.malaBeadsToday = malaBeadsToday
        self.malaLastCountDay = malaLastCountDay
        self.malaRoundsLifetime = malaRoundsLifetime
        self.malaRoundsByDay = malaRoundsByDay
        self.gratitudeEntries = gratitudeEntries
        self.soundEffectsEnabled = soundEffectsEnabled
        self.soundEffectVolume = soundEffectVolume
        self.hapticsEnabled = hapticsEnabled
        self.journalLockEnabled = journalLockEnabled
        self.visitedChapters = visitedChapters
        self.coachMoodTipSeen = coachMoodTipSeen
        self.diyaLitDay = diyaLitDay
        self.diyaLitDaysTotal = diyaLitDaysTotal
        self.diyaRitualDoneDay = diyaRitualDoneDay
        self.practiceMinutesLifetime = practiceMinutesLifetime
        self.practiceMinutesByDay = practiceMinutesByDay
        self.practiceDays = practiceDays
        self.lastRitualKind = lastRitualKind
        self.lastRitualDay = lastRitualDay
        self.streakAckDay = streakAckDay
        self.streakAckCount = streakAckCount
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? "Seeker"
        streakDays = try c.decodeIfPresent(Int.self, forKey: .streakDays) ?? 0
        reflections = try c.decodeIfPresent(Int.self, forKey: .reflections) ?? 0
        meditations = try c.decodeIfPresent(Int.self, forKey: .meditations) ?? 0
        onboarded = try c.decodeIfPresent(Bool.self, forKey: .onboarded) ?? false
        lastOpenDay = try c.decodeIfPresent(String.self, forKey: .lastOpenDay) ?? ""
        freezesAvailable = try c.decodeIfPresent(Int.self, forKey: .freezesAvailable) ?? 1
        lastFreezeGrantDay = try c.decodeIfPresent(String.self, forKey: .lastFreezeGrantDay) ?? ""
        lastMilestone = try c.decodeIfPresent(Int.self, forKey: .lastMilestone) ?? 0
        moodPicks = try c.decodeIfPresent([String: Int].self, forKey: .moodPicks) ?? [:]
        collections = try c.decodeIfPresent([String: [String]].self, forKey: .collections) ?? [:]
        lastKarmaDoneDay = try c.decodeIfPresent(String.self, forKey: .lastKarmaDoneDay) ?? ""
        textScale = try c.decodeIfPresent(Double.self, forKey: .textScale) ?? 1.0
        moodLogByDay = try c.decodeIfPresent([String: [String]].self, forKey: .moodLogByDay) ?? [:]
        meditationsByDay = try c.decodeIfPresent([String: Int].self, forKey: .meditationsByDay) ?? [:]
        malaBeadsToday = try c.decodeIfPresent(Int.self, forKey: .malaBeadsToday) ?? 0
        malaLastCountDay = try c.decodeIfPresent(String.self, forKey: .malaLastCountDay) ?? ""
        malaRoundsLifetime = try c.decodeIfPresent(Int.self, forKey: .malaRoundsLifetime) ?? 0
        malaRoundsByDay = try c.decodeIfPresent([String: Int].self, forKey: .malaRoundsByDay) ?? [:]
        gratitudeEntries = try c.decodeIfPresent([GratitudeEntry].self, forKey: .gratitudeEntries) ?? []
        soundEffectsEnabled = try c.decodeIfPresent(Bool.self, forKey: .soundEffectsEnabled) ?? true
        soundEffectVolume = try c.decodeIfPresent(Double.self, forKey: .soundEffectVolume) ?? 0.85
        hapticsEnabled = try c.decodeIfPresent(Bool.self, forKey: .hapticsEnabled) ?? true
        journalLockEnabled = try c.decodeIfPresent(Bool.self, forKey: .journalLockEnabled) ?? false
        visitedChapters = try c.decodeIfPresent([Int].self, forKey: .visitedChapters) ?? []
        coachMoodTipSeen = try c.decodeIfPresent(Bool.self, forKey: .coachMoodTipSeen) ?? false
        diyaLitDay = try c.decodeIfPresent(String.self, forKey: .diyaLitDay) ?? ""
        diyaLitDaysTotal = try c.decodeIfPresent(Int.self, forKey: .diyaLitDaysTotal) ?? 0
        diyaRitualDoneDay = try c.decodeIfPresent(String.self, forKey: .diyaRitualDoneDay) ?? ""
        practiceMinutesLifetime = try c.decodeIfPresent(Int.self, forKey: .practiceMinutesLifetime) ?? 0
        practiceMinutesByDay = try c.decodeIfPresent([String: Int].self, forKey: .practiceMinutesByDay) ?? [:]
        practiceDays = try c.decodeIfPresent([String].self, forKey: .practiceDays) ?? []
        lastRitualKind = try c.decodeIfPresent(String.self, forKey: .lastRitualKind) ?? ""
        lastRitualDay = try c.decodeIfPresent(String.self, forKey: .lastRitualDay) ?? ""
        streakAckDay = try c.decodeIfPresent(String.self, forKey: .streakAckDay) ?? ""
        streakAckCount = try c.decodeIfPresent(Int.self, forKey: .streakAckCount) ?? 0
    }
    var name: String
    var streakDays: Int = 0
    var reflections: Int = 0
    var meditations: Int = 0
    var onboarded: Bool = false
    var lastOpenDay: String = "" // yyyy-mm-dd for streak tracking
    var freezesAvailable: Int = 1 // streak freeze: 1 forgiveness per week (max 2)
    var lastFreezeGrantDay: String = ""
    var lastMilestone: Int = 0 // highest streak milestone celebrated
    var moodPicks: [String: Int] = [:] // mood name -> lifetime count (self-knowledge)
    var collections: [String: [String]] = [:] // name -> [verse ref]
    var lastKarmaDoneDay: String = "" // yyyy-mm-dd — today's karma task completed
    var textScale: Double = 1.0 // user text-size preference: 0.9 / 1.0 / 1.15 / 1.3
    var moodLogByDay: [String: [String]] = [:] // yyyy-mm-dd -> moods picked that day (weekly report)
    var meditationsByDay: [String: Int] = [:] // yyyy-mm-dd -> sessions completed (weekly report)
    var malaBeadsToday: Int = 0 // beads counted today (0-108)
    var malaLastCountDay: String = "" // yyyy-mm-dd — for daily reset
    var malaRoundsLifetime: Int = 0 // completed 108s
    var malaRoundsByDay: [String: Int] = [:] // yyyy-mm-dd -> rounds (mala streak)
    var gratitudeEntries: [GratitudeEntry] = [] // one line a day, the jar
    var soundEffectsEnabled: Bool = true // UI sound effects toggle (Settings)
    var soundEffectVolume: Double = 0.85 // UI effects level 0…1 (Settings slider)
    var hapticsEnabled: Bool = true // touch feedback toggle (Settings)
    var visitedChapters: [Int] = [] // Gita journey map: chapters browsed
    var journalLockEnabled: Bool = false // Face ID lock over the Journal tab (Settings → Privacy)
    var coachMoodTipSeen: Bool = false // first-run hint bar on Home shown/tapped once
    var diyaLitDay: String = "" // yyyy-mm-dd — last day the morning diya was lit
    var diyaLitDaysTotal: Int = 0 // "Lit for N days" — resets softly after a gap, never shames
    var diyaRitualDoneDay: String = "" // yyyy-mm-dd — today's ritual already shown
    /// Time actually sat with, in minutes. Only ever incremented by sessions that
    /// measure their own length (timed breathing and meditation), so this number
    /// is real rather than estimated.
    var practiceMinutesLifetime: Int = 0
    var practiceMinutesByDay: [String: Int] = [:] // yyyy-mm-dd -> minutes (trimmed to 35 days)
    /// Every distinct day anything was practised, sorted ascending. Kept as keys
    /// rather than a count so "was today counted?" is answerable, and so a practice
    /// calendar becomes possible later without another migration.
    var practiceDays: [String] = []
    /// The last ritual surface the user actually did (see `RitualKind`) and the day
    /// they did it — powers Home's "continue where you left off" card.
    var lastRitualKind: String = ""
    var lastRitualDay: String = ""
    /// The last day the new-day streak acknowledgment fired, and the count shown
    /// then — so the same day never repeats, and a changed count can show again.
    var streakAckDay: String = ""
    var streakAckCount: Int = 0


    /// Effective text scale. 0.0 = Auto: follow the user's system Dynamic Type
    /// (xLarge body ≈ 1.15, accessibility sizes go higher). Custom picks pass through.
    var effectiveTextScale: Double {
        guard textScale > 0 else {
            guard Thread.isMainThread else { return 1.0 }
            let category = MainActor.assumeIsolated { UIApplication.shared.preferredContentSizeCategory }
            switch category {
            case .extraSmall, .small, .medium, .large: return 1.0
            case .extraLarge: return 1.1
            case .extraExtraLarge: return 1.2
            case .extraExtraExtraLarge: return 1.3
            case .accessibilityMedium: return 1.45
            case .accessibilityLarge: return 1.6
            case .accessibilityExtraLarge: return 1.75
            case .accessibilityExtraExtraLarge: return 1.9
            case .accessibilityExtraExtraExtraLarge: return 2.05
            default: return 1.0
            }
        }
        return textScale
    }
}

// MARK: - Gratitude entry (evening ritual)
struct GratitudeEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    var text: String
    init(id: UUID = UUID(), date: Date = Date(), text: String) {
        self.id = id; self.date = date; self.text = text
    }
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

// MARK: - Saved verse (bookmark, keeps the text so collections are self-contained)
struct SavedVerse: Identifiable, Codable, Equatable {
    let id: String // "Chapter X · Verse Y"
    let date: Date
    var text: String? // english line, captured at save time (older saves: nil → looked up live)

    init(id: String, date: Date = Date(), text: String? = nil) {
        self.id = id; self.date = date; self.text = text
    }

    enum CodingKeys: String, CodingKey { case id, date, text }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        date = try c.decode(Date.self, forKey: .date)
        text = try? c.decodeIfPresent(String.self, forKey: .text)
    }
}

// MARK: - App Store (single source of app state, persisted)
@MainActor
final class AppStore: ObservableObject {
    static let shared = AppStore()

    @Published var profile: UserProfile { didSet { persist() } }
    @Published var journal: [JournalEntry] { didSet { journalChanged() } }
    @Published var savedVerses: [SavedVerse] { didSet { persist() } }
    // Wave 6 persistent state: sunrise alarm, daily challenge, recitation.
    @Published var alarmConfig: AlarmConfiguration { didSet { persistAlarmConfig() } }
    @Published var challengeState: ChallengeState { didSet { persistChallengeState() } }
    @Published var recitationState: RecitationState { didSet { persistRecitationState() } }

    // MARK: Journal write coalescing
    /// The journal is by far the most expensive thing to write: atomic write with
    /// Complete File Protection, then a read-back decode to verify it. Because
    /// `persist()` is called from `profile` and `savedVerses` too, a mood pick used
    /// to rewrite (and re-read) the private journal as a side effect — and typing a
    /// sentence rewrote it on every keystroke. Writes now coalesce for half a second
    /// and flush on anything that must not be lost (new entry, backgrounding).
    private var journalDirty = false
    private var journalSaveWork: DispatchWorkItem?

    private func journalChanged() {
        journalDirty = true
        journalSaveWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            Task { @MainActor in self?.flushJournal() }
        }
        journalSaveWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: work)
    }

    /// Write the journal right now if it changed. Safe to call often; cheap when
    /// nothing is pending. Called on new entries and when the app leaves the
    /// foreground, so nothing the user typed is ever left in memory only.
    func flushJournal() {
        guard journalDirty else { return }
        journalSaveWork?.cancel()
        journalSaveWork = nil
        journalDirty = false
        // On failure keep the flag so the next persist retries — never lose data.
        if !Self.saveJournal(journal) { journalDirty = true }
    }

    /// Internal (not private) so unit tests can construct isolated stores.
    init() {
        let d = UserDefaults.standard
        if let data = d.data(forKey: "kpd.profile"),
           let p = try? JSONDecoder().decode(UserProfile.self, from: data) {
            profile = p
        } else {
            profile = UserProfile(name: UserDefaults.standard.string(forKey: "kpd.name") ?? "Seeker")
        }
        journal = Self.loadJournal()
        if let data = d.data(forKey: "kpd.saved"),
           let s = try? JSONDecoder().decode([SavedVerse].self, from: data) {
            savedVerses = s
        } else { savedVerses = [] }
        if let data = d.data(forKey: "kpd.alarmConfig"),
           let a = try? JSONDecoder().decode(AlarmConfiguration.self, from: data) {
            alarmConfig = a
        } else { alarmConfig = AlarmConfiguration() }
        if let data = d.data(forKey: "kpd.challengeState"),
           let c = try? JSONDecoder().decode(ChallengeState.self, from: data) {
            challengeState = c
        } else { challengeState = ChallengeState() }
        if let data = d.data(forKey: "kpd.recitationState"),
           let r = try? JSONDecoder().decode(RecitationState.self, from: data) {
            recitationState = r
        } else { recitationState = RecitationState() }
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
    func todaysSankalpa(_ now: Date = Date()) -> (text: String, hindi: String) {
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
        let day = Calendar.current.ordinality(of: .day, in: .year, for: now) ?? 0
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
        // Writing a reflection is a practice in its own right.
        notePractice()
        // A new entry is a deliberate act — land it on disk immediately.
        flushJournal()
        profile.reflections = journal.count
    }

    /// Track which feelings the user checks — lifetime counts + per-day log for the weekly report.
    func logMoodPick(_ mood: String) {
        profile.moodPicks[mood, default: 0] += 1
        let day = dayKey()
        profile.moodLogByDay[day, default: []].append(mood)
        // keep only the last 35 days
        if profile.moodLogByDay.count > 35 {
            let keep = profile.moodLogByDay.sorted { $0.key > $1.key }.prefix(35).map { ($0.key, $0.value) }
            profile.moodLogByDay = Dictionary(keep, uniquingKeysWith: { a, _ in a })
        }
    }

    /// Called when a meditation session completes.
    /// Gita journey map: remember that the user browsed this chapter (idempotent per chapter).
    func markChapterVisited(_ number: Int) {
        guard !profile.visitedChapters.contains(number) else { return }
        profile.visitedChapters.append(number)
    }

    /// A completed sit. `minutes` is the session's own measured length — pass 0
    /// when the caller genuinely cannot know it, so the lifetime total never
    /// contains a guessed number.
    func logMeditation(minutes: Int = 0) {
        profile.meditations += 1
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let day = fmt.string(from: Date())
        profile.meditationsByDay[day, default: 0] += 1
        if profile.meditationsByDay.count > 35 {
            let keep = profile.meditationsByDay.sorted { $0.key > $1.key }.prefix(35).map { ($0.key, $0.value) }
            profile.meditationsByDay = Dictionary(keep, uniquingKeysWith: { a, _ in a })
        }
        if minutes > 0 {
            profile.practiceMinutesLifetime += minutes
            profile.practiceMinutesByDay[day, default: 0] += minutes
            if profile.practiceMinutesByDay.count > 35 {
                let keep = profile.practiceMinutesByDay.sorted { $0.key > $1.key }.prefix(35).map { ($0.key, $0.value) }
                profile.practiceMinutesByDay = Dictionary(keep, uniquingKeysWith: { a, _ in a })
            }
        }

        notePractice()
    }

    /// Marks the day as practised and refreshes the widget snapshot.
    ///
    /// Called only from genuine completions — never from a settings change, which
    /// would count a day for merely toggling a switch.
    func notePractice(now: Date = Date()) {
        markPractisedToday(now: now)
        writeSharedSnapshot(now: now)
        // Today now has its own practice in it, so tonight's "you haven't
        // practised yet" nudge would be a lie. Cancel it.
        NotificationCenterManager.shared.cancelEveningNudge()
        // Push the "gently returning" messages further out. Practising today is
        // exactly what should silence them, so this runs on every completion.
        NotificationCenterManager.shared.reentryAfterPractice(now: now)
    }

    // MARK: Daily-return loop
    //
    // The streak answers "did I show up?" but never "where do I resume?". These
    // two pieces close that gap: remember the ritual the user last actually did,
    // and let Home offer it back with one tap the next day.

    /// Records the ritual surface the user just genuinely did. Called only on
    /// completion moments — opening a screen is browsing, finishing one is practice.
    func recordLastRitual(_ kind: RitualKind, now: Date = Date()) {
        profile.lastRitualKind = kind.rawValue
        profile.lastRitualDay = PracticeDay.key(now)
    }

    /// Today's one-tap resume, or nil when there is nothing honest to offer:
    /// never on a practiced day (the loop already closed), never for a ritual
    /// recorded today (they are already there), never before a first ritual.
    func continueSuggestion(now: Date = Date()) -> RitualKind? {
        guard let kind = RitualKind(rawValue: profile.lastRitualKind) else { return nil }
        guard profile.lastRitualDay != PracticeDay.key(now) else { return nil }
        guard !profile.practiceDays.contains(PracticeDay.key(now)) else { return nil }
        return kind
    }

    /// The new-day acknowledgment for Home: the streak count itself, once per day
    /// per value. Milestones get the full-screen celebration; this is the quiet
    /// daily moment — showing up is seen, without a jackpot every morning.
    func acknowledgeNewDay(now: Date = Date()) -> (days: Int, isNew: Bool)? {
        let today = PracticeDay.key(now)
        guard profile.streakDays >= 2 else { return nil }
        if profile.streakAckDay == today, profile.streakAckCount == profile.streakDays { return nil }
        let isNew = profile.streakAckDay != today
        profile.streakAckDay = today
        profile.streakAckCount = profile.streakDays
        return (profile.streakDays, isNew)
    }

    #if DEBUG
    /// Dev only: pretend a calendar day has passed, so the daily-return loop
    /// (Home's "continue yesterday's practice") can be exercised without
    /// waiting for midnight. Shifts every yyyy-MM-dd day-key in the profile —
    /// scalar day fields, dictionary keys, and the practice-day list — back by
    /// exactly one day. Values that aren't day-keys (empty or otherwise
    /// unparseable) are left untouched. `profile`'s didSet persists for us.
    func debugShiftDay(now: Date = Date()) {
        let calendar = Calendar.current
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.calendar = Calendar(identifier: .gregorian)
        fmt.dateFormat = "yyyy-MM-dd"
        func backOne(_ key: String) -> String {
            guard let day = fmt.date(from: key),
                  let prev = calendar.date(byAdding: .day, value: -1, to: day) else { return key }
            return fmt.string(from: prev)
        }
        profile.lastOpenDay = backOne(profile.lastOpenDay)
        profile.lastFreezeGrantDay = backOne(profile.lastFreezeGrantDay)
        profile.lastKarmaDoneDay = backOne(profile.lastKarmaDoneDay)
        profile.malaLastCountDay = backOne(profile.malaLastCountDay)
        profile.diyaLitDay = backOne(profile.diyaLitDay)
        profile.diyaRitualDoneDay = backOne(profile.diyaRitualDoneDay)
        profile.lastRitualDay = backOne(profile.lastRitualDay)
        profile.streakAckDay = backOne(profile.streakAckDay)
        profile.moodLogByDay = Dictionary(uniqueKeysWithValues:
            profile.moodLogByDay.map { (backOne($0.key), $0.value) })
        profile.meditationsByDay = Dictionary(uniqueKeysWithValues:
            profile.meditationsByDay.map { (backOne($0.key), $0.value) })
        profile.malaRoundsByDay = Dictionary(uniqueKeysWithValues:
            profile.malaRoundsByDay.map { (backOne($0.key), $0.value) })
        profile.practiceMinutesByDay = Dictionary(uniqueKeysWithValues:
            profile.practiceMinutesByDay.map { (backOne($0.key), $0.value) })
        profile.practiceDays = profile.practiceDays.map(backOne).sorted()
    }
    #endif

    /// Records today as a practised day, at most once. Every practice route funnels
    /// through here, so the tally counts distinct days rather than sessions — which
    /// is the honest denominator for "on how many days have I actually turned up?".
    func markPractisedToday(now: Date = Date()) {
        let day = PracticeDay.key(now)
        guard !profile.practiceDays.contains(day) else { return }
        profile.practiceDays.append(day)
        profile.practiceDays.sort()
        // A decade of daily practice is ~3,650 short strings; beyond that, drop the
        // oldest so the file cannot grow without bound.
        if profile.practiceDays.count > 3_650 {
            profile.practiceDays.removeFirst(profile.practiceDays.count - 3_650)
        }
    }

    /// Mirror the numbers a widget can show into the App Group container.
    ///
    /// A no-op unless the build carries the App Group capability, so calling it
    /// from ordinary mutations costs nothing on a build without one.
    func writeSharedSnapshot(now: Date = Date()) {
        // Wake the widgets whether or not they can read the snapshot: the verse
        // widget's own day can roll over on the back of a single practice, and
        // without an App Group it still has a week of pre-built entries to move on to.
        WidgetCenter.shared.reloadAllTimelines()
        guard PracticeSnapshotStore.isEnabled else { return }
        let today = PracticeDay.key(now)
        PracticeSnapshotStore.write(
            PracticeSnapshot(
                streakDays: profile.streakDays,
                lifetimeMinutes: profile.practiceMinutesLifetime,
                japaRoundsLifetime: profile.malaRoundsLifetime,
                reflections: profile.reflections,
                savedVerses: savedVerses.count,
                practiceDays: profile.practiceDays.count,
                todayStepDone: profile.lastKarmaDoneDay == today,
                updatedAt: now
            )
        )
    }

    // MARK: Weekly reflection report

    struct WeeklyReport: Equatable {
        let totalPicks: Int
        let topMood: String?
        let perDay: [Int]      // 7 values, oldest -> today
        let meditationCount: Int
        let reflectionCount: Int
    }

    /// Last 7 days including today.
    func weeklyReport() -> WeeklyReport {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let cal = Calendar.current
        var perDay: [Int] = []
        var all: [String] = []
        for offset in stride(from: 6, through: 0, by: -1) {
            let day = fmt.string(from: cal.date(byAdding: .day, value: -offset, to: Date())!)
            let moods = profile.moodLogByDay[day] ?? []
            perDay.append(moods.count)
            all.append(contentsOf: moods)
        }
        var top: String?
        if !all.isEmpty {
            let counts = Dictionary(grouping: all, by: { $0 }).mapValues(\.count)
            top = counts.max { $0.value < $1.value }?.key
        }
        // meditations this week: counted from daily log too
        var medThisWeek = 0
        for offset in stride(from: 6, through: 0, by: -1) {
            let day = fmt.string(from: cal.date(byAdding: .day, value: -offset, to: Date())!)
            medThisWeek += profile.meditationsByDay[day] ?? 0
        }
        let reflectionsThisWeek = journal.filter { entry in
            guard let d = cal.dateInterval(of: .day, for: entry.date)?.start else { return false }
            return cal.dateInterval(of: .day, for: Date())!.contains(d) ||
                   (cal.dateComponents([.day], from: entry.date, to: Date()).day ?? 99) < 7
        }.count
        return WeeklyReport(totalPicks: all.count, topMood: top, perDay: perDay,
                            meditationCount: medThisWeek, reflectionCount: reflectionsThisWeek)
    }

    func toggleSaved(_ ref: String, text: String? = nil) {
        if let idx = savedVerses.firstIndex(where: { $0.id == ref }) {
            savedVerses.remove(at: idx)
        } else {
            savedVerses.insert(SavedVerse(id: ref, date: Date(), text: text), at: 0)
            // Keeping a verse is a deliberate act of practice — remember it for
            // tomorrow's continue card. (Removing one records nothing.)
            recordLastRitual(.verse)
        }
    }

    // MARK: Collections (folders of saved verses)

    func addToCollection(_ name: String, verse ref: String) {
        var list = profile.collections[name] ?? []
        guard !list.contains(ref) else { return }
        list.append(ref)
        profile.collections[name] = list
    }

    func removeFromCollection(_ name: String, verse ref: String) {
        var list = profile.collections[name] ?? []
        list.removeAll { $0 == ref }
        profile.collections[name] = list
    }

    /// Verse refs in a collection, oldest-save-first for stable order.
    func verses(inCollection name: String) -> [String] {
        profile.collections[name] ?? []
    }

    // MARK: Daily karma task

    /// Today's karma task, deterministic by date (model lives in Shared for the widget).
    func todaysKarma() -> KarmaTask { todaysKarmaTask() }

    var karmaDoneToday: Bool {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return profile.lastKarmaDoneDay == fmt.string(from: Date())
    }

    func completeKarma() {
        profile.lastKarmaDoneDay = dayKey()
        notePractice()
    }

    // MARK: Japa Mala (108-bead counter)

    struct MalaState: Equatable {
        var beadsToday: Int
        var roundsToday: Int
        var roundsLifetime: Int
        var roundJustCompleted: Bool
    }

    /// Current mala position. Beads reset when the calendar day changes.
    func malaState() -> MalaState {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let today = fmt.string(from: Date())
        let beads = profile.malaLastCountDay == today ? profile.malaBeadsToday : 0
        return MalaState(beadsToday: beads,
                         roundsToday: profile.malaRoundsByDay[today] ?? 0,
                         roundsLifetime: profile.malaRoundsLifetime,
                         roundJustCompleted: beads == 107) // this tap completes the round
    }

    /// One bead per tap. Returns true when this tap completed a full round (108).
    @discardableResult
    func countMalaBead() -> Bool {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let today = fmt.string(from: Date())
        if profile.malaLastCountDay != today {
            profile.malaBeadsToday = 0
            profile.malaLastCountDay = today
        }
        profile.malaBeadsToday += 1
        if profile.malaBeadsToday >= 108 {
            profile.malaBeadsToday = 0
            profile.malaRoundsLifetime += 1
            profile.malaRoundsByDay[today, default: 0] += 1
            notePractice()
            recordLastRitual(.mala)
            return true
        }
        return false
    }

    /// Long-press reset: clear today's beads without counting a round.
    func resetMalaToday() {
        profile.malaBeadsToday = 0
    }

    // MARK: Gratitude jar (evening ritual)

    func addGratitude(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        profile.gratitudeEntries.insert(GratitudeEntry(text: trimmed), at: 0)
        if profile.gratitudeEntries.count > 365 {
            profile.gratitudeEntries = Array(profile.gratitudeEntries.prefix(365))
        }
    }

    /// Lines written today (for the jar UI).
    func gratitudeWrittenToday() -> [GratitudeEntry] {
        let cal = Calendar.current
        return profile.gratitudeEntries.filter { cal.isDateInToday($0.date) }
    }

    // MARK: Monthly insight

    struct MonthlyReport: Equatable {
        let moodCheckins: Int
        let topMood: String?
        let meditations: Int
        let reflections: Int
        let malaRounds: Int
        let gratitudeLines: Int
    }

    func monthlyReport() -> MonthlyReport {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let cal = Calendar.current
        let monthStart = cal.dateInterval(of: .month, for: Date())!.start
        var moodCount = 0
        var allMoods: [String] = []
        for (day, moods) in profile.moodLogByDay {
            if let d = fmt.date(from: day), d >= monthStart {
                moodCount += moods.count
                allMoods.append(contentsOf: moods)
            }
        }
        var medCount = 0
        var malaCount = 0
        for (day, n) in profile.meditationsByDay {
            if let d = fmt.date(from: day), d >= monthStart { medCount += n }
        }
        for (day, n) in profile.malaRoundsByDay {
            if let d = fmt.date(from: day), d >= monthStart { malaCount += n }
        }
        let reflectionCount = journal.filter { $0.date >= monthStart }.count
        let gratitudeCount = profile.gratitudeEntries.filter { $0.date >= monthStart }.count
        let top = allMoods.isEmpty ? nil : Dictionary(grouping: allMoods, by: { $0 }).max { $0.value.count < $1.value.count }?.key
        return MonthlyReport(moodCheckins: moodCount, topMood: top, meditations: medCount,
                             reflections: reflectionCount, malaRounds: malaCount, gratitudeLines: gratitudeCount)
    }

    func isSaved(_ ref: String) -> Bool {
        savedVerses.contains { $0.id == ref }
    }

    // MARK: Wisdom Jar — "Did this land?"
    /// One quiet tap after a card. Stored locally, never shown back as a score,
    /// never a streak. It exists only so the app stops pretending every card
    /// lands equally.
    static let jarFeedbackKey = "kpd.jar.feedback" // internal so tests can reset it

    func logJarCard(_ cardID: String, landed: Bool) {
        var dict = UserDefaults.standard.dictionary(forKey: Self.jarFeedbackKey) as? [String: Int] ?? [:]
        dict[cardID, default: 0] += landed ? 1 : -1
        UserDefaults.standard.set(dict, forKey: Self.jarFeedbackKey)
    }

    /// Positive means it has helped more often than not; nil means never rated.
    func jarCardScore(_ cardID: String) -> Int? {
        (UserDefaults.standard.dictionary(forKey: Self.jarFeedbackKey) as? [String: Int])?[cardID]
    }

    func persist() {
        let d = UserDefaults.standard
        if let data = try? JSONEncoder().encode(profile) { d.set(data, forKey: "kpd.profile") }
        flushJournal()
        if let data = try? JSONEncoder().encode(savedVerses) { d.set(data, forKey: "kpd.saved") }
    }

    // MARK: Journal storage — a file with Complete File Protection.
    // The journal is the most private thing in the app; UserDefaults cannot
    // set data-protection classes, so it lives in Application Support instead.
    // The file is unreadable while the device is locked (NSFileProtectionComplete).
    private static var journalURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("journal.json")
    }

    /// Writes the journal to the protected file. Returns true ONLY when the
    /// bytes are confirmed on disk — no other copy may be deleted until this
    /// returns true (the migration safety rule).
    @discardableResult
    private static func saveJournal(_ entries: [JournalEntry]) -> Bool {
        guard let data = try? JSONEncoder().encode(entries) else { return false }
        do {
            try data.write(to: journalURL, options: [.atomic, .completeFileProtection])
        } catch {
            NSLog("[KPD] journal write failed: %@", error.localizedDescription as NSString)
            return false
        }
        // Read-back verification: the file must decode to what we meant to save.
        guard let back = try? Data(contentsOf: journalURL),
              let verified = try? JSONDecoder().decode([JournalEntry].self, from: back),
              verified.count == entries.count else {
            NSLog("[KPD] journal write verification failed")
            return false
        }
        return true
    }

    private static func loadJournal() -> [JournalEntry] {
        // Primary: the Complete-File-Protection file.
        if let data = try? Data(contentsOf: journalURL),
           let j = try? JSONDecoder().decode([JournalEntry].self, from: data) {
            return j
        }
        // One-time migration from the pre-3.0 UserDefaults copy, in the SAFE order:
        // decode legacy -> write protected file -> verify -> ONLY THEN remove legacy.
        // If any step fails, the legacy copy is kept and we retry on the next launch.
        guard let data = UserDefaults.standard.data(forKey: "kpd.journal"),
              let j = try? JSONDecoder().decode([JournalEntry].self, from: data) else {
            return [] // no legacy data, or unreadable legacy data (left untouched, never deleted)
        }
        if saveJournal(j) {
            UserDefaults.standard.removeObject(forKey: "kpd.journal")
        }
        return j
    }
}

// MARK: - Daily rotation lives in Sources/Shared/GitaVerses.swift (shared with the widget)
enum DailyVerse {
    static func todays() -> GitaVerse { verseOfTheDay() }
}

// MARK: - Morning Diya Ritual
// One soft moment at the first open of each day: bell, breath, light the diya.
// "Lit for N days" continues while lit daily; a gap simply begins a new flame.
// Never guilt, never resets to zero-shame — the diya is "always here when you return."

extension AppStore {

    /// Kept as a method because call sites read better as `dayKey(now)`, but the
    /// implementation lives in one place now — `PracticeDay` — so the app, the
    /// widget snapshot and the tests can never disagree about where a day ends.
    func dayKey(_ date: Date = Date()) -> String {
        PracticeDay.key(date)
    }

    /// True when today's morning ritual hasn't been completed yet.
    func needsDiyaRitual(now: Date = Date()) -> Bool {
        profile.diyaRitualDoneDay != dayKey(now)
    }

    /// Mark today's ritual finished. `lit` = the user lit the diya (vs. skipped).
    func completeDiyaRitual(lit: Bool, now: Date = Date()) {
        let today = dayKey(now)
        guard profile.diyaRitualDoneDay != today else { return }
        profile.diyaRitualDoneDay = today
        if lit {
            let yesterday = dayKey(Calendar.current.date(byAdding: .day, value: -1, to: now) ?? now)
            if profile.diyaLitDay == yesterday {
                profile.diyaLitDaysTotal += 1
            } else if profile.diyaLitDay != today {
                // A new flame — no judgment about the gap.
                profile.diyaLitDaysTotal = 1
            }
            profile.diyaLitDay = today
            // The ritual counts as practice only when it was actually performed;
            // skipping it is a valid choice, not a day of practice.
            notePractice()
            recordLastRitual(.diya, now: now)
        }
        persist()
    }

    /// Continue-with-yesterday logic lives in `completeDiyaRitual`; this is read-only.
    var diyaDaysLabel: Int { profile.diyaLitDaysTotal }
}
