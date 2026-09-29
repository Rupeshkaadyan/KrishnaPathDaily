import XCTest
@testable import KrishnaPathDaily

/// Streak logic, milestones, festival engine, and backward-compatible decoding
/// of profiles saved by older app versions.
@MainActor
final class StreakAndProfileTests: XCTestCase {

    private let fmt: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    /// Wipe persisted profile state so tests never inherit each other's data.
    private func freshStore() -> AppStore {
        UserDefaults.standard.removeObject(forKey: "kpd.profile")
        return AppStore()
    }

    // MARK: Streak milestones

    func testMilestoneListIsSane() {
        XCTAssertEqual(AppStore.milestones, [7, 21, 30, 50, 100])
    }

    func testNewMilestoneReturnsEachNewThresholdOnce() {
        let store = freshStore()
        store.profile.streakDays = 7
        store.profile.lastMilestone = 0
        XCTAssertEqual(store.newMilestone(), 7)
        XCTAssertNil(store.newMilestone(), "same milestone must not fire twice")
    }

    func testNoMilestoneBelowSevenDays() {
        let store = freshStore()
        store.profile.streakDays = 6
        store.profile.lastMilestone = 0
        XCTAssertNil(store.newMilestone())
    }

    // MARK: Backward-compatible decoding (tolerant of missing new fields)

    func testDecodingOldProfileWithoutNewFields() {
        // A v1-era profile JSON: only the original fields, no mala/gratitude/chapters.
        let oldJSON = """
        {"name":"Rupesh","streakDays":12,"reflections":3,"meditations":5,
         "onboarded":true,"lastOpenDay":"2026-01-10","freezesAvailable":1}
        """.data(using: .utf8)!
        let p = try! JSONDecoder().decode(UserProfile.self, from: oldJSON)
        XCTAssertEqual(p.name, "Rupesh")
        XCTAssertEqual(p.streakDays, 12)
        XCTAssertEqual(p.malaRoundsLifetime, 0, "old profiles decode with zero mala history")
        XCTAssertEqual(p.visitedChapters, [])
        XCTAssertEqual(p.coachMoodTipSeen, false)
        XCTAssertEqual(p.freezesAvailable, 1)
    }

    func testDecodingCorruptProfileFallsBackToDefaults() {
        let garbage = "not json at all".data(using: .utf8)!
        XCTAssertThrowsError(try JSONDecoder().decode(UserProfile.self, from: garbage))
        // AppStore.load() uses try? and falls back to UserProfile() — assert the default is valid.
        XCTAssertEqual(UserProfile().name, "Seeker")
    }

    func testProfileRoundTripsThroughJSON() {
        var p = UserProfile(name: "Test")
        p.streakDays = 30
        p.malaRoundsLifetime = 12
        p.visitedChapters = [1, 2, 18]
        p.moodPicks = ["Sad": 4, "Peaceful": 9]
        let data = try! JSONEncoder().encode(p)
        let back = try! JSONDecoder().decode(UserProfile.self, from: data)
        XCTAssertEqual(back, p, "profile must survive save/load unchanged")
    }

    // MARK: Journal entries survive a round trip (the undo path depends on this)

    func testJournalEntryRoundTrips() {
        let entry = JournalEntry(text: "Remembered 2.47 today.")
        let data = try! JSONEncoder().encode([entry])
        let back = try! JSONDecoder().decode([JournalEntry].self, from: data)
        XCTAssertEqual(back.first?.text, entry.text)
    }

    // MARK: Festival engine (pure date logic — safe to test directly)

    func testFestivalEngineHandlesOrdinaryDays() {
        // A random quiet day should return a valid optional state without crashing.
        let quiet = Calendar.current.date(from: DateComponents(year: 2026, month: 7, day: 15))!
        let f = FestivalEngine.today(quiet)
        // Either a festival falls here or none does — both are valid, just assert consistency.
        if let f { XCTAssertFalse(f.id.isEmpty) }
    }

    func testJanmashtami2026IsDetected() {
        // The app's lunar table places Janmashtami 2026 on Sep 4.
        let d = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 4))!
        let f = FestivalEngine.today(d)
        XCTAssertEqual(f?.id, "Janmashtami")
        XCTAssertEqual(f?.verse.ch, 4)
    }

    func testEkadashiApproximationFiresOn11thAnd26th() {
        for day in [11, 26] {
            let d = Calendar.current.date(from: DateComponents(year: 2026, month: 7, day: day))!
            XCTAssertEqual(FestivalEngine.today(d)?.id, "Ekādaśī")
        }
    }

    // MARK: Store helpers (no StoreKit network — pure fallback paths)

    func testDisplayPriceFallsBackWithoutStoreKitData() {
        let store = PaywallStore()
        let price = store.displayPrice(PaywallStore.yearlyID, fallback: "$29.99")
        XCTAssertEqual(price, "$29.99", "without loaded products the list price must show")
    }

    func testProductLookupWithoutProductsIsNil() {
        let store = PaywallStore()
        XCTAssertNil(store.product(for: PaywallStore.yearlyID))
    }
}

// MARK: - Journal protection (v3.0: journal lives in a Complete-File-Protection file)

@MainActor
final class JournalStorageTests: XCTestCase {
    private var journalURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("journal.json")
    }

    override func setUp() {
        UserDefaults.standard.removeObject(forKey: "kpd.profile")
        UserDefaults.standard.removeObject(forKey: "kpd.journal")
        try? FileManager.default.removeItem(at: journalURL)
    }

    private func installLegacy(_ entries: [JournalEntry]) {
        UserDefaults.standard.set(try! JSONEncoder().encode(entries), forKey: "kpd.journal")
    }

    // MIGRATION SUCCESS: legacy -> protected file -> legacy removed
    func testJournalPersistsToProtectedFileAndMigrates() throws {
        installLegacy([JournalEntry(text: "protected entry")])
        let store = AppStore()
        XCTAssertEqual(store.journal.first?.text, "protected entry", "legacy entries must load")
        XCTAssertEqual(store.journal.count, 1)
        let data = try Data(contentsOf: journalURL)
        let back = try JSONDecoder().decode([JournalEntry].self, from: data)
        XCTAssertEqual(back.first?.text, "protected entry")
        XCTAssertNil(UserDefaults.standard.data(forKey: "kpd.journal"), "legacy copy must be removed ONLY after verified write")
    }

    // CORRUPTED LEGACY DATA: never crash, never delete, app still runs
    func testCorruptedLegacyJournalIsNotDeleted() {
        UserDefaults.standard.set(Data("not json at all".utf8), forKey: "kpd.journal")
        let store = AppStore()
        XCTAssertTrue(store.journal.isEmpty)
        XCTAssertNotNil(UserDefaults.standard.data(forKey: "kpd.journal"),
                        "unreadable legacy data must be left untouched (may be recoverable later)")
    }

    // EMPTY LEGACY DATA: empty array migrates cleanly
    func testEmptyLegacyJournalMigrates() {
        installLegacy([])
        let store = AppStore()
        XCTAssertTrue(store.journal.isEmpty)
        XCTAssertNil(UserDefaults.standard.data(forKey: "kpd.journal"))
    }

    // REPEATED MIGRATION: second launch with no legacy data reads the file
    func testSecondLaunchReadsProtectedFileNotLegacy() throws {
        installLegacy([JournalEntry(text: "first launch")])
        _ = AppStore()
        XCTAssertNil(UserDefaults.standard.data(forKey: "kpd.journal"))
        // Simulate relaunch
        let second = AppStore()
        XCTAssertEqual(second.journal.first?.text, "first launch", "protected file must be the source of truth on relaunch")
    }

    // PERSIST + RELOAD round trip through the protected file
    func testJournalWriteSurvivesStoreRecreation() throws {
        UserDefaults.standard.removeObject(forKey: "kpd.journal")
        let store = AppStore()
        store.journal = [JournalEntry(text: "survives relaunch")]
        store.persist()
        let second = AppStore()
        XCTAssertEqual(second.journal.first?.text, "survives relaunch")
        XCTAssertEqual(second.journal.count, 1)
    }
}

// MARK: - Daily-return loop (continue card + evening nudge gate + ack)

@MainActor
final class DailyReturnLoopTests: XCTestCase {

    private func freshStore() -> AppStore {
        UserDefaults.standard.removeObject(forKey: "kpd.profile")
        return AppStore()
    }

    func testNoSuggestionBeforeTheFirstRitual() {
        let store = freshStore()
        XCTAssertNil(store.continueSuggestion(), "nothing recorded yet — nothing to continue")
    }

    func testYesterdayRitualIsOfferedUntilTodayIsPractised() {
        let store = freshStore()
        let yesterday = PracticeDay.key(Calendar.current.date(byAdding: .day, value: -1, to: Date())!)
        store.profile.lastRitualKind = RitualKind.jar.rawValue
        store.profile.lastRitualDay = yesterday
        XCTAssertEqual(store.continueSuggestion(), .jar, "yesterday's jar should be offered today")
        // The moment today has practice, the loop is closed and the card is gone.
        store.notePractice()
        XCTAssertNil(store.continueSuggestion(),
                     "a practised day must not also ask the user to continue")
    }

    func testTodayRitualIsNeverOfferedBackToday() {
        let store = freshStore()
        store.recordLastRitual(.mala)
        XCTAssertNil(store.continueSuggestion(),
                     "the user is already in the ritual; resuming it today is noise")
    }

    func testUnknownRitualKindDecodesToNothing() {
        let store = freshStore()
        store.profile.lastRitualKind = "meditation-cave" // a kind removed in a future version
        XCTAssertNil(store.continueSuggestion(), "unknown kinds must degrade to no card")
    }

    func testEveryRitualKindMapsToARoute() {
        for kind in RitualKind.allCases {
            _ = kind.route // exhaustive: adding a case must update routing too
        }
        XCTAssertEqual(RitualKind.allCases.count, 6)
    }

    func testStreakAcknowledgmentFiresOncePerDayPerValue() {
        let store = freshStore()
        store.profile.streakDays = 5
        let first = store.acknowledgeNewDay()
        XCTAssertEqual(first?.days, 5)
        XCTAssertEqual(first?.isNew, true)
        XCTAssertNil(store.acknowledgeNewDay(), "same day + same count must not repeat")
        // A changed count (practice completed today) may show again.
        store.profile.streakDays = 6
        let again = store.acknowledgeNewDay()
        XCTAssertEqual(again?.days, 6)
        XCTAssertEqual(again?.isNew, false, "same-day growth is an update, not a new day")
    }

    func testStreakAcknowledgmentStaysQuietBelowTwoDays() {
        let store = freshStore()
        store.profile.streakDays = 1
        XCTAssertNil(store.acknowledgeNewDay(), "day 1 is the milestone system's territory")
    }
}

// MARK: - Journal lock preference (v3.0: opt-in Face ID lock)

@MainActor
final class JournalLockPrefTests: XCTestCase {
    func testOldProfilesDecodeWithLockDisabled() throws {
        let oldJSON = """
        {"name":"Seeker","streakDays":1,"reflections":0,"meditations":0,
         "onboarded":true,"lastOpenDay":"","freezesAvailable":1}
        """.data(using: .utf8)!
        let p = try JSONDecoder().decode(UserProfile.self, from: oldJSON)
        XCTAssertFalse(p.journalLockEnabled, "old profiles must default to lock OFF")
    }
}
