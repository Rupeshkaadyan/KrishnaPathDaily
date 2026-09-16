import XCTest
@testable import KrishnaPathDaily

/// Morning Diya Ritual: day continuation, gap restart, skip behavior,
/// idempotence, and tolerant decoding of profiles saved before the ritual existed.
@MainActor
final class DiyaRitualTests: XCTestCase {

    private func freshStore() -> AppStore {
        UserDefaults.standard.removeObject(forKey: "kpd.profile")
        UserDefaults.standard.removeObject(forKey: "kpd.insightDismissedDay")
        return AppStore()
    }

    private func day(_ offset: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: offset, to: Date())!
    }

    func testRitualDueOnFirstOpenOfDay() {
        let store = freshStore()
        XCTAssertTrue(store.needsDiyaRitual(), "ritual must be due when nothing recorded")
    }

    func testRitualNotDueTwiceSameDay() {
        let store = freshStore()
        store.completeDiyaRitual(lit: true)
        XCTAssertFalse(store.needsDiyaRitual(), "ritual must not re-show on the same day")
    }

    func testLightingContinuesFromYesterday() {
        let store = freshStore()
        store.completeDiyaRitual(lit: true, now: day(-1))
        let before = store.diyaDaysLabel
        XCTAssertEqual(before, 1)
        // Simulate the next day by clearing only the done-marker (lit day stays yesterday).
        store.profile.diyaRitualDoneDay = ""
        store.completeDiyaRitual(lit: true)
        XCTAssertEqual(store.diyaDaysLabel, 2, "consecutive lighting continues the count")
    }

    func testGapStartsNewFlameWithoutGuilt() {
        let store = freshStore()
        store.completeDiyaRitual(lit: true, now: day(-5))
        store.profile.diyaRitualDoneDay = ""
        store.completeDiyaRitual(lit: true)
        XCTAssertEqual(store.diyaDaysLabel, 1, "a gap starts a new flame at 1 — never shames")
    }

    func testSkipRecordsDoneWithoutLighting() {
        let store = freshStore()
        store.completeDiyaRitual(lit: false)
        XCTAssertFalse(store.needsDiyaRitual())
        XCTAssertEqual(store.diyaDaysLabel, 0, "skipping must not extinguish or count the flame")
    }

    func testSkippedDayBreaksChainLikeARealDiya() {
        let store = freshStore()
        store.completeDiyaRitual(lit: true, now: day(-2))   // lit        -> total 1
        store.profile.diyaRitualDoneDay = ""
        store.completeDiyaRitual(lit: false, now: day(-1))  // skipped    -> no count
        store.profile.diyaRitualDoneDay = ""
        store.completeDiyaRitual(lit: true)                 // lit today  -> yesterday unlit => new flame
        XCTAssertEqual(store.diyaDaysLabel, 1,
                       "a skipped day is an unlit day — the next lighting is a new flame, honestly counted")
    }

    func testCompleteIsIdempotentPerDay() {
        let store = freshStore()
        store.completeDiyaRitual(lit: true, now: day(-1))
        store.profile.diyaRitualDoneDay = ""
        store.completeDiyaRitual(lit: true)
        store.completeDiyaRitual(lit: true) // same-day double call is a no-op
        XCTAssertEqual(store.diyaDaysLabel, 2)
    }

    func testOldProfileDecodesWithoutDiyaFields() {
        let oldJSON = """
        {"name":"Rupesh","streakDays":4,"onboarded":true,"lastOpenDay":"2026-01-10"}
        """.data(using: .utf8)!
        let p = try! JSONDecoder().decode(UserProfile.self, from: oldJSON)
        XCTAssertEqual(p.diyaLitDay, "")
        XCTAssertEqual(p.diyaLitDaysTotal, 0)
        XCTAssertEqual(p.diyaRitualDoneDay, "")
    }

    func testWeeklyInsightRequiresHistory() {
        let store = freshStore()
        // Simulate three picks this week via the real logging path.
        store.logMoodPick("Peaceful")
        store.logMoodPick("Peaceful")
        store.logMoodPick("Tired")
        let report = store.weeklyReport()
        XCTAssertGreaterThanOrEqual(report.totalPicks, 3)
        XCTAssertEqual(report.topMood, "Peaceful")
    }
}
