import SwiftUI

// MARK: - The daily path
//
// A verse a day is a library; a *sequence* is a practice. This is the spine the
// app was missing: twenty-one days that move in one arc (Arjuna's collapse, then
// action, then the mind, then devotion), each day anchored to a verse the app
// already authored a meaning and a small step for.
//
// The content here is curation plus one line of framing per day. Every verse,
// every "why this matters" and every "one small step" is the app's own text —
// nothing is borrowed, and each ref is pinned by a test so a typo can never ship
// a day whose verse does not exist.

struct SadhanaDay: Identifiable, Equatable {
    let day: Int
    let titleEn: String
    let titleHi: String
    let promiseEn: String
    let promiseHi: String
    /// Must exist in the authored verse pool. `SadhanaPathTests` enforces it.
    let verseRef: String

    var id: Int { day }
}

enum SadhanaPath {
    static let length = 21

    static let days: [SadhanaDay] = [
        SadhanaDay(day: 1, titleEn: "Start where you are", titleHi: "जहाँ हो, वहीं से शुरू करो",
                   promiseEn: "Beginning confused is still beginning.",
                   promiseHi: "उलझा हुआ शुरू करना भी शुरू करना है।",
                   verseRef: "Chapter 2 · Verse 11"),
        SadhanaDay(day: 2, titleEn: "Feelings are weather", titleHi: "भावना मौसम हैं",
                   promiseEn: "This one will pass. Sit through it.",
                   promiseHi: "यह बीत जाएगी। साथ बैठो।",
                   verseRef: "Chapter 2 · Verse 14"),
        SadhanaDay(day: 3, titleEn: "Your own hand first", titleHi: "पहला हाथ अपना",
                   promiseEn: "No one else can lift your mind for you.",
                   promiseHi: "तुम्हारा मन कोई और नहीं उठाएगा।",
                   verseRef: "Chapter 6 · Verse 5"),
        SadhanaDay(day: 4, titleEn: "Work without the grip", titleHi: "काम करो, पकड़ छोड़ो",
                   promiseEn: "Do the work; loosen your fist on the result.",
                   promiseHi: "कर्म करो; फल पर मुट्ठी ढीली रखो।",
                   verseRef: "Chapter 2 · Verse 47"),
        SadhanaDay(day: 5, titleEn: "Catch the chain early", titleHi: "ज़ंजीर जल्दी पकड़ो",
                   promiseEn: "Anger starts long before the shout.",
                   promiseHi: "गुस्सा चीख से बहुत पहले शुरू होता है।",
                   verseRef: "Chapter 2 · Verse 62"),
        SadhanaDay(day: 6, titleEn: "The cost of one hot word", titleHi: "एक कठोर शब्द की कीमत",
                   promiseEn: "Anger burns the one holding it.",
                   promiseHi: "गुस्सा पहले अपने ही हाथ जलाता है।",
                   verseRef: "Chapter 2 · Verse 63"),
        SadhanaDay(day: 7, titleEn: "Steady in both weathers", titleHi: "दोनों मौसम में स्थिर",
                   promiseEn: "Neither praise nor blame moves you.",
                   promiseHi: "न तारीफ़ डिगाए, न ताना।",
                   verseRef: "Chapter 2 · Verse 56"),
        SadhanaDay(day: 8, titleEn: "The mind can be trained", titleHi: "मन को साधा जा सकता है",
                   promiseEn: "Restlessness is not a verdict.",
                   promiseHi: "चंचलता कोई फैसला नहीं है।",
                   verseRef: "Chapter 6 · Verse 35"),
        SadhanaDay(day: 9, titleEn: "The quiet gap", titleHi: "शांत अंतराल",
                   promiseEn: "Between trigger and reaction there is a space.",
                   promiseHi: "उत्तेजना और प्रतिक्रिया के बीच एक जगह है।",
                   verseRef: "Chapter 2 · Verse 64"),
        SadhanaDay(day: 10, titleEn: "Peace is a return", titleHi: "शांति लौटना है",
                   promiseEn: "Not an achievement — a road back.",
                   promiseHi: "उपलब्धि नहीं — वापसी का रास्ता।",
                   verseRef: "Chapter 2 · Verse 65"),
        SadhanaDay(day: 11, titleEn: "Fearlessness comes first", titleHi: "पहले निर्भयता",
                   promiseEn: "Before strength, courage.",
                   promiseHi: "शक्ति से पहले साहस।",
                   verseRef: "Chapter 16 · Verse 1"),
        SadhanaDay(day: 12, titleEn: "Three doors", titleHi: "तीन द्वार",
                   promiseEn: "Desire, anger, greed — the ones to watch.",
                   promiseHi: "काम, क्रोध, लोभ — इन्हीं पर नज़र।",
                   verseRef: "Chapter 16 · Verse 21"),
        SadhanaDay(day: 13, titleEn: "The fire goes out", titleHi: "आग बुझती है",
                   promiseEn: "When craving quiets, so does the burn.",
                   promiseHi: "लालसा शांत हो तो जलन भी।",
                   verseRef: "Chapter 5 · Verse 26"),
        SadhanaDay(day: 14, titleEn: "Neither feast nor fast", titleHi: "न भोग, न उपवास",
                   promiseEn: "Balance is the practice, not the reward.",
                   promiseHi: "संतुलन ही साधना है।",
                   verseRef: "Chapter 6 · Verse 16"),
        SadhanaDay(day: 15, titleEn: "Your own duty", titleHi: "अपना धर्म",
                   promiseEn: "Not someone else's, however brighter.",
                   promiseHi: "दूसरे का नहीं, चाहे कितना भी अच्छा लगे।",
                   verseRef: "Chapter 18 · Verse 48"),
        SadhanaDay(day: 16, titleEn: "Nothing is wasted", titleHi: "कुछ भी व्यर्थ नहीं",
                   promiseEn: "No effort on this road is lost.",
                   promiseHi: "इस राह का कोई श्रम नष्ट नहीं होता।",
                   verseRef: "Chapter 2 · Verse 40"),
        SadhanaDay(day: 17, titleEn: "Devotion over perfection", titleHi: "सिद्धि नहीं, प्रेम",
                   promiseEn: "Love counts even when it is small.",
                   promiseHi: "छोटा भी प्रेम गिना जाता है।",
                   verseRef: "Chapter 11 · Verse 54"),
        SadhanaDay(day: 18, titleEn: "You are not lost", titleHi: "तुम खोए नहीं हो",
                   promiseEn: "The one who turns back is never abandoned.",
                   promiseHi: "जो मुड़ता है, वह कभी छोड़ा नहीं जाता।",
                   verseRef: "Chapter 9 · Verse 31"),
        SadhanaDay(day: 19, titleEn: "Dwell in me", titleHi: "मुझमें रहो",
                   promiseEn: "Where the mind rests, that you become.",
                   promiseHi: "मन जहाँ टिकेगा, वैसा ही बनोगे।",
                   verseRef: "Chapter 18 · Verse 65"),
        SadhanaDay(day: 20, titleEn: "Like the tortoise", titleHi: "कछुए की तरह",
                   promiseEn: "Withdraw, and nothing is lost.",
                   promiseHi: "संकुचन में कुछ खोता नहीं।",
                   verseRef: "Chapter 2 · Verse 58"),
        SadhanaDay(day: 21, titleEn: "Put it down", titleHi: "भार रख दो",
                   promiseEn: "You were never carrying it alone.",
                   promiseHi: "यह बोझ तुम अकेले नहीं उठा रहे थे।",
                   verseRef: "Chapter 18 · Verse 66")
    ]

    /// Clamped so a stale stored day can never index out of range.
    static func day(_ number: Int) -> SadhanaDay {
        days[min(max(number, 1), length) - 1]
    }

    /// The authored verse for a day, with its meaning and small step. Falls back
    /// to the day's own verse position rather than ever handing back nothing.
    static func verse(for day: SadhanaDay) -> GitaVerse {
        allGitaVerses.first { $0.ref == day.verseRef } ?? allGitaVerses[day.day % allGitaVerses.count]
    }
}

// MARK: - Path progress
//
// The rule that matters: **the path waits for you**. A day advances when you
// finish its session, not when the calendar does, so a week away costs you
// nothing — you return to the same day, greeted rather than scolded. There is no
// streak to break here, by design.
@MainActor
final class PathStore: ObservableObject {
    static let shared = PathStore()

    private enum Key {
        static let startedOn = "kpd.path.startedOn"
        static let mornings = "kpd.path.mornings"
        static let evenings = "kpd.path.evenings"
        static let lastTouch = "kpd.path.lastTouchDay"
        static let completedOn = "kpd.path.completedOn"
        static let lastMorning = "kpd.path.lastMorning"
    }

    /// Which day's morning was finished last, and on which calendar day.
    ///
    /// `currentDay` moves on the instant a session is marked, so without this the
    /// evening half would silently belong to the *next* day — the line a user was
    /// about to write would be offered for a day they have not lived yet.
    struct MorningStamp: Equatable {
        let day: Int
        let dayKey: String
    }

    private let defaults: UserDefaults

    @Published private(set) var startedOn: Date?
    @Published private(set) var mornings: Set<Int> = []
    @Published private(set) var evenings: Set<Int> = []
    @Published private(set) var lastTouchDay: String?
    @Published private(set) var completedOn: Date?
    @Published private(set) var lastMorning: MorningStamp?

    /// Injectable for tests; the app always uses `.standard`.
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    // MARK: Reading

    var hasStarted: Bool { startedOn != nil }
    var isCompleted: Bool { completedOn != nil }

    /// The first day whose session has not been finished. 1 when nothing is done,
    /// and `length` once every session is (so a finished path still shows day 21
    /// rather than vanishing).
    var currentDay: Int {
        for d in 1...SadhanaPath.length where !mornings.contains(d) { return d }
        return SadhanaPath.length
    }

    var currentDayModel: SadhanaDay { SadhanaPath.day(currentDay) }
    var finishedDays: Int { mornings.count }
    var progress: Double { Double(finishedDays) / Double(SadhanaPath.length) }

    var isMorningDone: Bool { mornings.contains(currentDay) }
    var isEveningDone: Bool { evenings.contains(currentDay) }

    func isMorningDone(_ day: Int) -> Bool { mornings.contains(day) }
    func isEveningDone(_ day: Int) -> Bool { evenings.contains(day) }

    /// The day still waiting for its one line tonight: the morning finished today
    /// whose evening is unwritten. `nil` once the line is saved or the calendar day
    /// has turned, so the app never nags about yesterday.
    var eveningTarget: Int? {
        guard let stamp = lastMorning,
              stamp.dayKey == PracticeDay.key(),
              !evenings.contains(stamp.day) else { return nil }
        return stamp.day
    }

    /// Whole days since the last session, for the "welcome back" line. Zero when
    /// today, and zero when nothing was ever done.
    var daysAway: Int {
        guard let last = lastTouchDay,
              let then = Self.date(fromKey: last) else { return 0 }
        let cal = Calendar.current
        let now = cal.startOfDay(for: Date())
        let past = cal.startOfDay(for: then)
        return max(0, cal.dateComponents([.day], from: past, to: now).day ?? 0)
    }

    var showWelcomeBack: Bool { hasStarted && !isCompleted && daysAway >= 2 }

    /// What the day's reminder says. One line, naming the day so the notification
    /// is an invitation into the practice rather than a generic nudge.
    var reminderTitle: String { "Day \(currentDay) · \(currentDayModel.titleEn)" }
    var reminderBody: String { currentDayModel.promiseEn }

    // MARK: Writing

    func start() {
        guard startedOn == nil else { return }
        startedOn = Date()
        touch()
        persist()
    }

    func markMorningDone() { markMorningDone(day: currentDay) }

    /// Records the session for `day`, which is not always `currentDay`: the screen
    /// passes the day it is showing, so a session marked while the view still sits
    /// on an earlier day cannot stamp the wrong one.
    func markMorningDone(day: Int) {
        guard (1...SadhanaPath.length).contains(day) else { return }
        if startedOn == nil { startedOn = Date() }
        mornings.insert(day)
        lastMorning = MorningStamp(day: day, dayKey: PracticeDay.key())
        if mornings.count >= SadhanaPath.length && completedOn == nil {
            completedOn = Date()
        }
        touch()
        persist()
    }

    /// The evening half is optional: it is recorded, never required to advance.
    func markEveningDone() { markEveningDone(day: currentDay) }

    func markEveningDone(day: Int) {
        guard (1...SadhanaPath.length).contains(day) else { return }
        evenings.insert(day)
        touch()
        persist()
    }

    func undoMorningDone() {
        mornings.remove(currentDay)
        if mornings.count < SadhanaPath.length { completedOn = nil }
        persist()
    }

    /// Starts over from day 1, keeping nothing but the fact that a path was finished.
    func restart() {
        startedOn = Date()
        mornings = []
        evenings = []
        completedOn = nil
        lastMorning = nil
        touch()
        persist()
    }

    // MARK: Persistence

    private func touch() {
        lastTouchDay = PracticeDay.key()
    }

    private func load() {
        startedOn = defaults.object(forKey: Key.startedOn) as? Date
        completedOn = defaults.object(forKey: Key.completedOn) as? Date
        lastTouchDay = defaults.string(forKey: Key.lastTouch)
        let m = defaults.array(forKey: Key.mornings) as? [Int] ?? []
        let e = defaults.array(forKey: Key.evenings) as? [Int] ?? []
        mornings = Set(m.filter { (1...SadhanaPath.length).contains($0) })
        evenings = Set(e.filter { (1...SadhanaPath.length).contains($0) })
        if let raw = defaults.string(forKey: Key.lastMorning),
           let hash = raw.lastIndex(of: "#"),
           let day = Int(raw[raw.index(after: hash)...]) {
            lastMorning = MorningStamp(day: day, dayKey: String(raw[..<hash]))
        }
    }

    private func persist() {
        defaults.set(startedOn, forKey: Key.startedOn)
        defaults.set(completedOn, forKey: Key.completedOn)
        defaults.set(lastTouchDay, forKey: Key.lastTouch)
        defaults.set(mornings.sorted(), forKey: Key.mornings)
        defaults.set(evenings.sorted(), forKey: Key.evenings)
        defaults.set(lastMorning.map { "\($0.dayKey)#\($0.day)" }, forKey: Key.lastMorning)
    }

    private static func date(fromKey key: String) -> Date? {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.date(from: key)
    }
}
