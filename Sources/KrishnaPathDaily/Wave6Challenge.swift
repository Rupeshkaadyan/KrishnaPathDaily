import Foundation

// MARK: - Daily Gita Challenge bank + data behaviour
//
// Three questions a day, drawn deterministically from a bank grounded in the
// app's own documented Gita verse set (the same verses the word-by-word seed
// covers). Free: the daily set, streaks, XP and basic stats. Pro later:
// extra practice packs and deep analytics — the core daily loop stays free.

// MARK: - Deterministic randomness
//
// Swift's standard hash values are NOT stable across launches, so the seed
// is built from the yyyy-MM-dd day key itself — the same calendar day always
// shuffles the same way, in every process, on every device.

struct ChallengeDayGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed
    }

    mutating func next() -> UInt64 {
        state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
        return state
    }
}

// MARK: - Bank

enum ChallengeBank {
    /// The three questions for a calendar day (deterministic per day).
    static func questions(for day: Date = Date()) -> [ChallengeQuestion] {
        var generator = ChallengeDayGenerator(seed: numericDaySeed(PracticeDay.key(day)))
        return Array(all.shuffled(using: &generator).prefix(3))
    }

    /// Numeric seed from the "yyyy-MM-dd" day key. PracticeDay pins its
    /// calendar to en_US_POSIX, so this is stable across devices and locales.
    static func numericDaySeed(_ dayKey: String) -> UInt64 {
        let digits = dayKey.filter { $0.isNumber }
        return mix(UInt64(digits) ?? 20_260_101_00)
    }

    /// A fixed-string mix (murmur-style finalizer) so nearby days don't
    /// produce adjacent seeds.
    private static func mix(_ value: UInt64) -> UInt64 {
        var s = value
        s ^= s >> 33
        s = s &* 0xff51afd7ed558ccd
        s ^= s >> 33
        s = s &* 0xc4ceb9fe1a85ec53
        s ^= s >> 33
        return s
    }

    /// The whole bank — one question per documented verse, twelve today.
    /// Grows with the seed layer; every answer is grounded in that verse.
    static let all: [ChallengeQuestion] = [
        ChallengeQuestion(
            id: "c_2_47", verseRef: "Chapter 2 · Verse 47", chapter: 2, verse: 47,
            prompt: "What is yours by right?",
            options: [
                "To act — never to the fruits of your actions",
                "To the fruits of your actions",
                "To be free of all action",
                "To choose which actions bear fruit"
            ],
            correctIndex: 0),
        ChallengeQuestion(
            id: "c_2_48", verseRef: "Chapter 2 · Verse 48", chapter: 2, verse: 48,
            prompt: "What does the verse call even-mindedness in success and failure?",
            options: ["Yoga", "Tapas", "Vairāgya", "Jñāna"],
            correctIndex: 0),
        ChallengeQuestion(
            id: "c_2_63", verseRef: "Chapter 2 · Verse 63", chapter: 2, verse: 63,
            prompt: "In the chain this verse traces, what follows from anger?",
            options: ["Delusion", "Wisdom", "Detachment", "Devotion"],
            correctIndex: 0),
        ChallengeQuestion(
            id: "c_2_20", verseRef: "Chapter 2 · Verse 20", chapter: 2, verse: 20,
            prompt: "Beyond never being born and never dying, the soul is said to be?",
            options: [
                "Unborn and eternal",
                "Made of the five elements",
                "Created at birth, destroyed at death",
                "A spark that comes and goes"
            ],
            correctIndex: 0),
        ChallengeQuestion(
            id: "c_3_19", verseRef: "Chapter 3 · Verse 19", chapter: 3, verse: 19,
            prompt: "Why should you act without attachment?",
            options: [
                "Because the unattached attains the Supreme",
                "Because action is useless",
                "Because everyone's actions bind them the same",
                "Because results never matter to anyone"
            ],
            correctIndex: 0),
        ChallengeQuestion(
            id: "c_3_35", verseRef: "Chapter 3 · Verse 35", chapter: 3, verse: 35,
            prompt: "What is better by far?",
            options: [
                "Doing your own duty imperfectly",
                "Doing another's duty perfectly",
                "Doing no duty at all",
                "Doing whichever duty is praised most"
            ],
            correctIndex: 0),
        ChallengeQuestion(
            id: "c_6_5", verseRef: "Chapter 6 · Verse 5", chapter: 6, verse: 5,
            prompt: "Who must lift the self up?",
            options: ["The self, by the self", "The family", "The guru alone", "Rituals alone"],
            correctIndex: 0),
        ChallengeQuestion(
            id: "c_6_40", verseRef: "Chapter 6 · Verse 40", chapter: 6, verse: 40,
            prompt: "What does the verse say of the fallen yogi?",
            options: [
                "He is never lost",
                "All is lost",
                "He begins again in poverty",
                "He is barred from heaven"
            ],
            correctIndex: 0),
        ChallengeQuestion(
            id: "c_9_27", verseRef: "Chapter 9 · Verse 27", chapter: 9, verse: 27,
            prompt: "What is to be offered to Krishna?",
            options: [
                "Whatever you do, eat, give or perform as austerity",
                "Only ritual offerings",
                "Only wealth",
                "Only worship at fixed times"
            ],
            correctIndex: 0),
        ChallengeQuestion(
            id: "c_18_66", verseRef: "Chapter 18 · Verse 66", chapter: 18, verse: 66,
            prompt: "Abandoning all dharmas, take refuge in Me alone — and Krishna promises?",
            options: [
                "He will free you from all sins — do not grieve",
                "He will make you a king",
                "He will remove all your duties",
                "He will forget your past"
            ],
            correctIndex: 0),
        ChallengeQuestion(
            id: "c_18_65", verseRef: "Chapter 18 · Verse 65", chapter: 18, verse: 65,
            prompt: "By devotion one comes to know Krishna — and thereby?",
            options: ["Enters into Him", "Becomes a wealthy ruler", "Is feared by all", "Is freed only from battle"],
            correctIndex: 0),
        ChallengeQuestion(
            id: "c_2_14", verseRef: "Chapter 2 · Verse 14", chapter: 2, verse: 14,
            prompt: "The contacts of the senses — cold and heat, pleasure and pain — should be?",
            options: ["Endured", "Indulged", "Avoided by leaving the world", "Feared"],
            correctIndex: 0)
    ]
}

// MARK: - AppStore behaviour

extension AppStore {
    // Persistence (wired from the property's didSet in AppStore.swift).
    func persistChallengeState() {
        if let data = try? JSONEncoder().encode(challengeState) {
            UserDefaults.standard.set(data, forKey: "kpd.challengeState")
        }
    }

    /// Today's deterministic three questions.
    var todaysQuestions: [ChallengeQuestion] { ChallengeBank.questions() }

    /// Whether today's challenge can still be taken.
    var canTakeTodaysChallenge: Bool { !challengeState.hasCompletedToday }

    /// Record today's completion. No-op when today is already complete — one
    /// challenge a day is the free experience.
    func completeToday(correctCount: Int, answers: [Int]) {
        guard !challengeState.hasCompletedToday else { return }
        let clamped = max(min(correctCount, answers.count), 0)
        let xp = clamped * 10
        let newStreak = challengeState.canExtendStreak ? challengeState.streak + 1 : 1
        let result = ChallengeResult(
            id: UUID().uuidString,
            day: PracticeDay.key(),
            answers: answers,
            correctCount: clamped,
            xp: xp,
            completedAt: Date())
        challengeState = ChallengeState(
            lastCompletedDay: result.day,
            streak: newStreak,
            xp: challengeState.xp + xp,
            results: challengeState.results + [result])
    }
}
