import Foundation

// MARK: - Wave 6 state models
//
// The value types behind the three persistent Wave 6 surfaces: the sunrise
// alarm, the daily challenge and chapter recitation. These compile into the
// app module; `GitaWordByWord.swift` in Shared is the one Wave 6 type the
// other targets see.

// MARK: - Sunrise alarm

/// One configured wake alarm. The free tier owns exactly one (the daily
/// "Morning Gita"); adding more is Pro and is enforced at the data path, not
/// just in the view.
struct WakeAlarm: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    /// The wake time. Only hour/minute are meaningful — the calendar date is
    /// recomputed whenever the alarm is scheduled (`nextFireDate`).
    /// `.distantPast` means "not set": a fresh (or switched-off) alarm has not
    /// been enabled by the user, so nothing should claim to ring. Surfaces show
    /// `defaultWakeTime` as the suggested 06:00 while unset.
    var wakeTime: Date
    /// Weekdays it fires, as `Calendar.component(.weekday, …)`
    /// (1 = Sunday … 7 = Saturday). Empty = every day.
    var daysActive: Set<Int>
    /// Pro option: recite Sanskrit together with the wake tone.
    var playSanskritRecitation: Bool
    /// Pro option: show a line of scripture in the wake card.
    var showSpiritualMessage: Bool

    init(id: UUID = UUID(),
         title: String = "Morning Gita",
         wakeTime: Date = .distantPast,
         daysActive: Set<Int> = [],
         playSanskritRecitation: Bool = false,
         showSpiritualMessage: Bool = false) {
        self.id = id
        self.title = title
        self.wakeTime = wakeTime
        self.daysActive = daysActive
        self.playSanskritRecitation = playSanskritRecitation
        self.showSpiritualMessage = showSpiritualMessage
    }

    /// True once the user has picked a wake time (see `wakeTime`).
    var isSet: Bool { wakeTime > .distantPast }

    /// 06:00 today — the suggested time shown while `wakeTime` is unset.
    static var defaultWakeTime: Date {
        Calendar.current.date(bySettingHour: 6, minute: 0, second: 0, of: Date()) ?? Date()
    }

    func fires(on weekday: Int) -> Bool {
        daysActive.isEmpty || daysActive.contains(weekday)
    }

    /// The next date/time this alarm fires at or after now.
    var nextFireDate: Date {
        let cal = Calendar.current
        let source = wakeTime > .distantPast ? wakeTime : WakeAlarm.defaultWakeTime
        let hour = cal.component(.hour, from: source)
        let minute = cal.component(.minute, from: source)
        var candidate = cal.date(bySettingHour: hour, minute: minute, second: 0, of: Date()) ?? Date()
        var hops = 0
        while candidate <= Date() && hops < 2 {
            candidate = cal.date(byAdding: .day, value: 1, to: candidate) ?? candidate
            hops += 1
        }
        while !fires(on: cal.component(.weekday, from: candidate)) && hops < 16 {
            candidate = cal.date(byAdding: .day, value: 1, to: candidate) ?? candidate
            hops += 1
        }
        return candidate
    }
}

/// All alarm state. The daily alarm persists even when disabled (it is the
/// free tier's slot) and `additional` stays empty for non-Pro users.
struct AlarmConfiguration: Codable, Equatable {
    var primary: WakeAlarm
    var additional: [WakeAlarm]

    init(primary: WakeAlarm = WakeAlarm(), additional: [WakeAlarm] = []) {
        self.primary = primary
        self.additional = additional
    }

    var allAlarms: [WakeAlarm] { [primary] + additional }
}

/// What the current device can honestly do for wake alarms.
///
/// With the iOS 26 deployment target AlarmKit is the *real* path: a system
/// alarm that rings with the app not running and carries stop/snooze. The
/// notification case exists so the platform decision is a value, not an
/// implementation detail — if the entitlement or authorization is ever
/// missing, the app MUST disclose "this is a notification, not a system
/// alarm" and never imply equivalence. See ALARMKIT.md.
enum AlarmPlatformState: Equatable {
    case alarmKit
    case notificationFallback
}

// MARK: - Daily challenge

/// One question. Options and the correct answer are fixed data; a view may
/// shuffle presentation order but never reshuffles `correctIndex` alone.
struct ChallengeQuestion: Identifiable, Codable, Equatable {
    let id: String
    /// "Chapter 2 · Verse 47" — grounds the question in real scripture.
    let verseRef: String
    let chapter: Int
    let verse: Int
    let prompt: String
    let options: [String]
    let correctIndex: Int

    init(id: String, verseRef: String, chapter: Int, verse: Int,
         prompt: String, options: [String], correctIndex: Int) {
        precondition(options.count == 4, "every challenge question offers 4 options")
        precondition(options.indices.contains(correctIndex), "correctIndex must be in range")
        self.id = id
        self.verseRef = verseRef
        self.chapter = chapter
        self.verse = verse
        self.prompt = prompt
        self.options = options
        self.correctIndex = correctIndex
    }
}

/// One completed day.
struct ChallengeResult: Identifiable, Codable, Equatable {
    let id: String
    /// yyyy-MM-dd day key — the same format as the app's other day keys.
    let day: String
    let answers: [Int]
    let correctCount: Int
    let xp: Int
    let completedAt: Date
}

/// Persisted daily-challenge state.
struct ChallengeState: Codable, Equatable {
    var lastCompletedDay: String
    var streak: Int
    var xp: Int
    var results: [ChallengeResult]

    init(lastCompletedDay: String = "", streak: Int = 0, xp: Int = 0,
         results: [ChallengeResult] = []) {
        self.lastCompletedDay = lastCompletedDay
        self.streak = streak
        self.xp = xp
        self.results = results
    }

    var hasCompletedToday: Bool { lastCompletedDay == PracticeDay.key() }

    var completedYesterday: Bool {
        guard let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()) else {
            return false
        }
        return lastCompletedDay == PracticeDay.key(yesterday)
    }

    /// A new completion extends the streak only on the first-ever completion
    /// or when yesterday was completed; a gap restarts at 1 — a fresh start,
    /// not a shame reset (the same spirit as the streak freeze system).
    var canExtendStreak: Bool { lastCompletedDay.isEmpty || completedYesterday }

    /// Basic progress (free): the mean of correct answers over completed days.
    var averageCorrect: Double {
        guard !results.isEmpty else { return 0 }
        return Double(results.reduce(0) { $0 + $1.correctCount }) / Double(results.count)
    }

    /// Basic progress (free): the best day so far.
    var bestDay: ChallengeResult? {
        results.max { $0.correctCount < $1.correctCount }
    }
}

// MARK: - Chapter recitation

/// Playback-facing recitation state. Only what the UI needs to render; the
/// AVPlayer wiring lands with the recitation screen in Phase E.
struct RecitationState: Codable, Equatable {
    var chapter: Int?
    var isPlaying: Bool

    init(chapter: Int? = nil, isPlaying: Bool = false) {
        self.chapter = chapter
        self.isPlaying = isPlaying
    }

    var isLoaded: Bool { chapter != nil }
}
