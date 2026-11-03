import XCTest
@testable import KrishnaPathDaily

/// The 21-day practice is the app's daily spine, so its two promises are pinned
/// here: every day points at a verse that really exists, and a missed day never
/// costs progress.
@MainActor
final class SadhanaPathTests: XCTestCase {

    private var suiteName = ""
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "kpd.path.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    private func makeStore() -> PathStore { PathStore(defaults: defaults) }

    // MARK: Content

    func testEveryDayPointsAtAVerseThatExists() {
        for day in SadhanaPath.days {
            let verse = SadhanaPath.verse(for: day)
            XCTAssertEqual(verse.ref, day.verseRef,
                           "day \(day.day) fell back — '\(day.verseRef)' is not in the authored pool")
            XCTAssertFalse(verse.why.isEmpty, "day \(day.day) verse has no authored 'why this matters'")
            XCTAssertFalse(verse.action.isEmpty, "day \(day.day) verse has no authored small step")
        }
    }

    func testThePathIsTwentyOneOrderedDaysWithNoRepeatedVerse() {
        XCTAssertEqual(SadhanaPath.days.count, 21)
        XCTAssertEqual(SadhanaPath.days.map(\.day), Array(1...21))
        XCTAssertEqual(Set(SadhanaPath.days.map(\.verseRef)).count, 21,
                       "a repeated verse would make two days feel like the same day")
        XCTAssertTrue(SadhanaPath.days.allSatisfy { !$0.titleEn.isEmpty && !$0.titleHi.isEmpty },
                      "every day needs both languages — this screen is read first thing")
    }

    func testDayLookupIsClamped() {
        XCTAssertEqual(SadhanaPath.day(0).day, 1)
        XCTAssertEqual(SadhanaPath.day(-4).day, 1)
        XCTAssertEqual(SadhanaPath.day(99).day, 21)
    }

    // MARK: Pause, don't reset

    func testFreshPathSitsOnDayOne() {
        let store = makeStore()
        XCTAssertFalse(store.hasStarted)
        XCTAssertEqual(store.currentDay, 1)
        XCTAssertEqual(store.progress, 0)
        XCTAssertFalse(store.showWelcomeBack, "nothing to welcome back to before the path starts")
    }

    func testFinishingADayAdvancesIt() {
        let store = makeStore()
        store.start()
        XCTAssertEqual(store.currentDay, 1)
        store.markMorningDone()
        XCTAssertEqual(store.currentDay, 2, "the next day only opens once this one is finished")
        XCTAssertEqual(store.finishedDays, 1)
        XCTAssertEqual(store.progress, 1.0 / 21.0, accuracy: 0.0001)
    }

    func testAWeekAwayCostsNothing() {
        let store = makeStore()
        store.start()
        store.markMorningDone()
        // Simulate six days passing without opening the app.
        let past = Calendar.current.date(byAdding: .day, value: -6, to: Date())!
        defaults.set(PracticeDay.key(past), forKey: "kpd.path.lastTouchDay")

        let reopened = makeStore()
        XCTAssertEqual(reopened.currentDay, 2, "the path waits where it was left")
        XCTAssertEqual(reopened.finishedDays, 1)
        XCTAssertTrue(reopened.showWelcomeBack)
        XCTAssertEqual(reopened.daysAway, 6)
    }

    func testTodayIsNotAWelcomeBack() {
        let store = makeStore()
        store.start()
        store.markMorningDone()
        XCTAssertFalse(store.showWelcomeBack)
        XCTAssertEqual(store.daysAway, 0)
    }

    func testTheEveningHalfIsRecordedButNeverBlocksTheDay() {
        let store = makeStore()
        store.start()
        store.markEveningDone()
        XCTAssertTrue(store.isEveningDone)
        XCTAssertEqual(store.currentDay, 1, "a missing morning session is the thing that holds the path")
        XCTAssertEqual(store.finishedDays, 0)
    }

    func testFinishingADayLeavesTheEveningWithThatSameDay() {
        let store = makeStore()
        store.start()
        store.markMorningDone()          // day 1's session
        XCTAssertEqual(store.currentDay, 2, "the path itself moves on")
        XCTAssertEqual(store.eveningTarget, 1, "but tonight's line still belongs to day 1")

        store.markEveningDone(day: 1)
        XCTAssertTrue(store.isEveningDone(1))
        XCTAssertNil(store.eveningTarget)
        XCTAssertFalse(store.isEveningDone(2), "day 2 was not closed by day 1's line")
    }

    func testTheEveningTargetSurvivesARelaunchOnTheSameDay() {
        let store = makeStore()
        store.start()
        store.markMorningDone()
        XCTAssertEqual(makeStore().eveningTarget, 1,
                       "an app reopened at night must still offer the line")
    }

    func testTheEveningTargetExpiresWithTheCalendarDay() {
        let store = makeStore()
        store.start()
        store.markMorningDone()
        // What a user comes back to the next morning: day 1 finished yesterday.
        defaults.set("2000-01-01#1", forKey: "kpd.path.lastMorning")
        XCTAssertNil(makeStore().eveningTarget, "yesterday's line is not tonight's")
    }

    func testMarkingADayByNumberStampsThatDayNotTheCurrentOne() {
        let store = makeStore()
        store.start()
        store.markMorningDone(day: 1)
        store.markEveningDone(day: 1)
        XCTAssertTrue(store.isMorningDone(1))
        XCTAssertTrue(store.isEveningDone(1))
        XCTAssertFalse(store.isMorningDone(2))
        XCTAssertEqual(store.currentDay, 2)

        // Out-of-range days are ignored rather than corrupting the path.
        store.markMorningDone(day: 0)
        store.markMorningDone(day: 99)
        XCTAssertEqual(store.finishedDays, 1)
    }

    func testFinishingEveryDayCompletesThePathAndCanRestart() {
        let store = makeStore()
        store.start()
        for _ in 1...21 { store.markMorningDone() }
        XCTAssertTrue(store.isCompleted)
        XCTAssertEqual(store.finishedDays, 21)
        XCTAssertEqual(store.progress, 1.0, accuracy: 0.0001)

        store.restart()
        XCTAssertFalse(store.isCompleted)
        XCTAssertEqual(store.currentDay, 1)
        XCTAssertEqual(store.finishedDays, 0)
    }

    func testUndoingADayReopensItAndClearsCompletion() {
        let store = makeStore()
        store.start()
        for _ in 1...21 { store.markMorningDone() }
        XCTAssertTrue(store.isCompleted)
        store.undoMorningDone()            // undoes day 21, the last one
        XCTAssertFalse(store.isCompleted)
        XCTAssertEqual(store.finishedDays, 20)
    }

    func testProgressSurvivesARelaunch() {
        let store = makeStore()
        store.start()
        store.markMorningDone()
        store.markMorningDone()

        let relaunched = makeStore()
        XCTAssertTrue(relaunched.hasStarted)
        XCTAssertEqual(relaunched.finishedDays, 2)
        XCTAssertEqual(relaunched.currentDay, 3)
    }

    func testStoredDaysOutsideThePathAreIgnored() {
        defaults.set([0, 3, 44], forKey: "kpd.path.mornings")
        let store = makeStore()
        XCTAssertEqual(store.finishedDays, 1, "only day 3 is a real day")
        XCTAssertEqual(store.currentDay, 1)
    }

    // MARK: The reminder follows the path

    func testReminderNamesTheDayAndItsPromise() {
        let store = makeStore()
        store.start()
        XCTAssertTrue(store.reminderTitle.hasPrefix("Day 1 · "), store.reminderTitle)
        XCTAssertTrue(store.reminderTitle.contains(SadhanaPath.day(1).titleEn))
        XCTAssertEqual(store.reminderBody, SadhanaPath.day(1).promiseEn)
    }

    // MARK: Reset practice

    func testEveryHeavyFeelingHasAVerseWithAStep() {
        for mood in ResetPractice.heavyMoods {
            let verse = ResetPractice.verse(mood: mood)
            XCTAssertNotNil(verse, "\(mood) has no verse — the sixty-second door would open empty")
            XCTAssertFalse(verse?.action.isEmpty ?? true, "\(mood) verse has no step to do")
        }
    }

    func testResetPracticeRotatesAndRejectsUnknownFeelings() {
        let d1 = Date(timeIntervalSince1970: 1_700_000_000)
        let d2 = Calendar.current.date(byAdding: .day, value: 1, to: d1)!
        let first = ResetPractice.verse(mood: "Angry", on: d1)
        let second = ResetPractice.verse(mood: "Angry", on: d2)
        XCTAssertNotNil(first)
        XCTAssertNotNil(second)
        XCTAssertNotEqual(first?.ref, second?.ref, "the same feeling should not always get the same verse")
        XCTAssertNil(ResetPractice.verse(mood: "Ecstatic"))
    }

    // MARK: Journal memory

    private func entry(daysAgo: Int, text: String) -> JournalEntry {
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date())!
        return JournalEntry(date: date, text: text)
    }

    func testMemoryPrefersAnEntryAboutAMonthOld() {
        let entries = [entry(daysAgo: 3, text: "recent"), entry(daysAgo: 30, text: "a month"),
                       entry(daysAgo: 90, text: "a season")]
        XCTAssertEqual(JournalMemory.pick(from: entries)?.text, "a month")
    }

    func testMemoryFallsBackToAWeekOldAndThenToNothing() {
        XCTAssertEqual(JournalMemory.pick(from: [entry(daysAgo: 8, text: "last week")])?.text, "last week")
        XCTAssertNil(JournalMemory.pick(from: [entry(daysAgo: 2, text: "yesterday-ish")]),
                     "a two-day-old line is not a memory, it is this week")
        XCTAssertNil(JournalMemory.pick(from: []))
    }

    func testMemoryIgnoresBlankAndFutureEntries() {
        let future = JournalEntry(date: Date().addingTimeInterval(86_400 * 3), text: "not yet written")
        XCTAssertNil(JournalMemory.pick(from: [entry(daysAgo: 40, text: "   "), future]))
    }

    func testMemoryLabelReadsNaturally() {
        XCTAssertEqual(JournalMemory.label(for: 30, isHindi: false), "1 month ago you wrote")
        XCTAssertEqual(JournalMemory.label(for: 60, isHindi: false), "2 months ago you wrote")
        XCTAssertEqual(JournalMemory.label(for: 21, isHindi: false), "3 weeks ago you wrote")
        XCTAssertEqual(JournalMemory.label(for: 400, isHindi: false), "About a year ago you wrote")
    }

    // MARK: Deep links

    func testNewRoutesParseAndReachHome() {
        for (urlString, route) in [("kpd://path", DeepLink.Route.path), ("kpd://today", .path),
                                   ("kpd://reset", .reset), ("kpd://sixty", .reset)] {
            XCTAssertEqual(DeepLink.Route.parse(URL(string: urlString)!), route, urlString)
        }
        let link = DeepLink.shared
        link.open(URL(string: "kpd://path")!)
        XCTAssertEqual(link.pendingHomeNav, .path)
        link.pendingHomeNav = nil
        link.open(URL(string: "kpd://reset")!)
        XCTAssertEqual(link.pendingHomeNav, .reset)
        link.pendingHomeNav = nil
        link.pendingRoute = nil
    }
}
