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
        // Date-dependent assertions (isDateInToday against a hardcoded day)
        // only pass when the suite runs on that very day — this one sat quiet
        // for five days and then broke. The grid must simply END on the date
        // it was handed, never beyond it.
        let today = date(2026, 9, 20)
        let grid = PracticeGrid.fiveWeeks(today: today, calendar: calendar) { _ in 0 }
        XCTAssertEqual(grid.last!.date, today)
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

    private var originalLanguage: AppLanguage!

    override func setUp() {
        super.setUp()
        // The engine reads LanguageManager.shared — app-wide state the user can
        // leave in Hindi. Without pinning it, these assertions passed on a fresh
        // CI simulator and failed on any device set to हिन्दी, which is exactly
        // how this suite went red. Each test states the language it is testing.
        originalLanguage = LanguageManager.shared.current
        LanguageManager.shared.current = .english
    }

    override func tearDown() {
        LanguageManager.shared.current = originalLanguage
        super.tearDown()
    }

    func testExamQuestionReachesExamTopicEvenWithEarlierKeyword() {
        // "sleep" AND "can't sleep" both match, and they match the same words.
        // Counting them separately scored sleep 2 against exam's 1, so the sleep
        // opener answered an exam question. Merging the overlap lets the exam
        // topic win its own question.
        let reply = KrishnaGuideEngine.respond(to: "I can't sleep before my exam")
        XCTAssertNotNil(reply.verse)
        XCTAssertTrue(reply.text.contains("Equal in success and failure"),
                      "an exam question must reach the exam topic, got: \(reply.text)")
        // The grounded reply cites the verse it drew.
        XCTAssertTrue(reply.text.contains("Gita"), "reply must name its source: \(reply.text)")
    }

    func testHindiReplyIsHindiThroughout() {
        // The opener is authored body copy. It used to stay English while the
        // citation switched to Hindi, so one reply changed language halfway.
        LanguageManager.shared.current = .hindi
        let reply = KrishnaGuideEngine.respond(to: "मेरी परीक्षा का पेपर कल है")
        XCTAssertTrue(reply.text.contains("सफलता और असफलता"),
                      "a Hindi question must be answered in Hindi, got: \(reply.text)")
        XCTAssertFalse(reply.text.contains("Equal in success and failure"),
                       "English body copy leaked into a Hindi reply: \(reply.text)")
        XCTAssertTrue(reply.text.contains("गीता"),
                      "Hindi reply must cite its source: \(reply.text)")
    }

    func testEveryTopicOpenerExistsInBothLanguages() {
        // Every topic the engine can pick must have Hindi body copy, or the
        // mixed-language reply comes straight back through another door.
        let openers = KrishnaGuideEngine.debugOpenerCount
        XCTAssertGreaterThan(openers.total, 20, "the topic table should not shrink silently")
        XCTAssertEqual(openers.translated, openers.total,
                       "every topic needs a Hindi opener as well as an English one")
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
