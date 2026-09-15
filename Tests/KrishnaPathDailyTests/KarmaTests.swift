import XCTest
@testable import KrishnaPathDaily

/// Daily karma task + personalized sankalpa: deterministic by calendar day,
/// fresh each morning, identical in app and widget.
@MainActor
final class KarmaTests: XCTestCase {

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: 8))!
    }

    // MARK: Karma tasks

    func testKarmaTaskIsDeterministicWithinOneDay() {
        let d = date(2026, 9, 16)
        XCTAssertEqual(todaysKarmaTask(d), todaysKarmaTask(d))
    }

    func testKarmaTaskChangesAcrossDays() {
        // Over 10 consecutive days we must see more than one distinct task.
        let tasks = (0..<10).map { todaysKarmaTask(date(2026, 9, 1 + $0)).text }
        XCTAssertTrue(Set(tasks).count > 1, "karma task should rotate across days")
    }

    func testKarmaTaskRotatesThroughTheWholeList() {
        // 365 consecutive days must touch all 10 tasks (10 divides 365-day cycle positions).
        let seen = Set((0..<365).map { todaysKarmaTask(date(2026, 1, 1 + $0)).text })
        XCTAssertEqual(seen.count, karmaTasks.count)
    }

    func testKarmaTasksHaveBothLanguages() {
        for t in karmaTasks {
            XCTAssertFalse(t.text.isEmpty)
            XCTAssertFalse(t.hindi.isEmpty, "missing Hindi for: \(t.text)")
        }
    }

    func testKarmaTasksAreUnique() {
        let texts = karmaTasks.map { $0.text }
        XCTAssertEqual(texts.count, Set(texts).count)
    }

    // MARK: Sankalpa (daily intention)

    func testSankalpaIsDeterministicWithinOneDay() {
        let store = AppStore()
        let d = date(2026, 9, 16)
        let a = store.todaysSankalpa(d)
        let b = store.todaysSankalpa(d)
        XCTAssertEqual(a.text, b.text)
        XCTAssertEqual(a.hindi, b.hindi)
    }

    func testSankalpaChangesAcrossDays() {
        let store = AppStore()
        let texts = (0..<8).map { store.todaysSankalpa(date(2026, 10, 1 + $0)).text }
        XCTAssertTrue(Set(texts).count > 1, "sankalpa should rotate across days")
    }

    func testSankalpaAlwaysHasHindiTranslation() {
        let store = AppStore()
        for day in 1...7 {
            let s = store.todaysSankalpa(date(2026, 11, day))
            XCTAssertFalse(s.hindi.isEmpty)
            XCTAssertFalse(s.text.isEmpty)
        }
    }
}
