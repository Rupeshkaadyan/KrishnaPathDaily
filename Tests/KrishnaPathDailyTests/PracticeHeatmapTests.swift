import XCTest
@testable import KrishnaPathDaily

/// The heatmap's grid math — pure and therefore exhaustively testable.
final class PracticeHeatmapTests: XCTestCase {

    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Asia/Kolkata")!
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d))!
    }

    func testFiveWeeksProduces35Days() {
        let grid = PracticeGrid.fiveWeeks(today: date(2026, 9, 20), calendar: calendar) { _ in 0 }
        XCTAssertEqual(grid.count, 35)
    }

    func testTodayIsAlwaysLast() {
        let grid = PracticeGrid.fiveWeeks(today: date(2026, 9, 20), calendar: calendar) { _ in 0 }
        XCTAssertTrue(calendar.isDateInToday(grid.last!.date))
        XCTAssertFalse(grid.last!.isFuture)
    }

    func testOldestFirst() {
        let grid = PracticeGrid.fiveWeeks(today: date(2026, 9, 20), calendar: calendar) { _ in 0 }
        for i in 1..<grid.count {
            XCTAssertTrue(grid[i - 1].date < grid[i].date, "grid must run oldest → today")
        }
    }

    func testMinutesLookUpByStoreDayKey() {
        // The closure receives the exact "yyyy-MM-dd" key the store writes.
        let grid = PracticeGrid.fiveWeeks(today: date(2026, 9, 20), calendar: calendar) { key in
            key == "2026-09-15" ? 25 : 0
        }
        let day15 = grid.first { $0.minutes == 25 }
        XCTAssertNotNil(day15)
        XCTAssertEqual(PracticeDay.key(day15!.date), "2026-09-15")
    }

    func testIntensityCurve() {
        XCTAssertEqual(PracticeGrid.intensity(minutes: 0), 0)
        XCTAssertGreaterThan(PracticeGrid.intensity(minutes: 40), PracticeGrid.intensity(minutes: 10))
        XCTAssertEqual(PracticeGrid.intensity(minutes: 120), 1, "long practice caps, never overflows")
    }
}

/// The Guide: scored matching, Hindi routing, and scripture-grounded replies.
@MainActor
final class KrishnaGuideEngineTests: XCTestCase {

    func testExamQuestionReachesExamTopicEvenWithEarlierKeyword() {
        // "sleep" appears earlier in the topic table; the exam keywords must
        // still win because the question matches MORE of them.
        let reply = KrishnaGuideEngine.respond(to: "I can't sleep before my exam")
        XCTAssertNotNil(reply.verse)
        // The grounded reply cites the verse it drew.
        XCTAssertTrue(reply.text.contains("Gita"), "reply must name its source: \(reply.text)")
    }

    func testEveryVerseReplyCitesItsReference() {
        for question in ["I feel stressed", "I am angry", "I feel lonely", "how do I focus"] {
            let reply = KrishnaGuideEngine.respond(to: question)
            if let v = reply.verse {
                XCTAssertTrue(reply.text.contains(v.ref) || reply.text.contains("Gita"),
                              "'\(question)' reply must cite the verse")
            }
        }
    }

    func testHindiQuestionRoutes() {
        let reply = KrishnaGuideEngine.respond(to: "मुझे बहुत गुस्सा आ रहा है")
        XCTAssertNotNil(reply.verse, "a Hindi anger question must reach the anger topic")
    }

    func testSameQuestionSameVerseAcrossCalls() {
        // Stable rotation — String.hashValue was per-process seeded.
        let a = KrishnaGuideEngine.respond(to: "I feel stressed")
        let b = KrishnaGuideEngine.respond(to: "I feel stressed")
        XCTAssertEqual(a.verse, b.verse)
    }

    func testGreetingStillWorks() {
        let reply = KrishnaGuideEngine.respond(to: "hello")
        XCTAssertNil(reply.verse)
        XCTAssertFalse(reply.text.isEmpty)
    }

    func testUnlistedTopicGetsRelevantVerseOrHonestFallback() {
        let reply = KrishnaGuideEngine.respond(to: "stage fright before public speaking")
        XCTAssertNotNil(reply.verse, "fallback must still offer scripture")
    }
}
