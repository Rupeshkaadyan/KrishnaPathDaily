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
    func testJournalPersistsToProtectedFileAndMigrates() throws {
        UserDefaults.standard.removeObject(forKey: "kpd.profile")
        let store = AppStore()
        store.journal = [JournalEntry(text: "protected entry")]
        store.persist()

        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let url = dir.appendingPathComponent("journal.json")
        let data = try Data(contentsOf: url)
        let back = try JSONDecoder().decode([JournalEntry].self, from: data)
        XCTAssertEqual(back.first?.text, "protected entry")
        XCTAssertNil(UserDefaults.standard.data(forKey: "kpd.journal"), "legacy copy must be migrated away")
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
