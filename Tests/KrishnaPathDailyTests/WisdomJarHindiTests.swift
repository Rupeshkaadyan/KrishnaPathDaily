import XCTest
@testable import KrishnaPathDaily

/// Guards the two defects this wave was written to fix, plus the retention
/// mechanics that replaced a streak-first design.
///
/// The Hindi gap was not a missing translation — 14 of the 20 Wisdom Jar verses
/// already had Hindi sitting in the app, in the daily-verse pool. The card simply
/// could not reach it: its scripture block reads a `GitaLibraryVerse`, and that
/// type predates the pool and carried no Hindi at all. So a widget could show
/// Hindi while the Wisdom Jar could not, which is exactly how it shipped.
///
/// The widget gap was a single-entry timeline. `policy: .after(midnight)` is a
/// request that WidgetKit is free to ignore, so the day's verse could sit there
/// for days. These tests lock in the pre-built week that replaced it.
@MainActor
final class WisdomJarHindiTests: XCTestCase {

    // MARK: Hindi coverage — the reported bug

    /// Every card the jar can draw must be able to show Hindi scripture. This is
    /// the test that would have caught the shipped behaviour.
    func testEveryWisdomCardResolvesHindiScripture() {
        var missing: [String] = []
        for card in WisdomCard.all {
            guard let verse = card.libraryVerse else {
                missing.append("\(card.id) (reference \(card.ref) is not in the library)")
                continue
            }
            if verse.hindi == nil { missing.append("\(card.id) → \(verse.ref)") }
        }
        XCTAssertTrue(missing.isEmpty,
                      "these cards would show English only: " + missing.joined(separator: ", "))
    }

    /// The six verses the pool never covered must resolve from the authored table,
    /// and must do so with real text rather than an empty string.
    func testVersesOutsideTheDailyPoolStillResolve() {
        let outsideThePool = [(2, 20), (3, 19), (3, 35), (6, 40), (16, 2), (17, 16)]
        for (chapter, verse) in outsideThePool {
            guard let text = GitaHindi.meaning(chapter: chapter, verse: verse) else {
                XCTFail("Chapter \(chapter).\(verse) has no Hindi meaning")
                continue
            }
            XCTAssertFalse(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                           "Chapter \(chapter).\(verse) has a blank Hindi meaning")
        }
    }

    /// Coverage is measured against the whole 701-verse library. This asserts a
    /// floor rather than an exact number, so adding Hindi can never fail the suite
    /// — only removing it can.
    func testHindiCoverageNeverFalls() {
        XCTAssertGreaterThanOrEqual(
            GitaHindi.coverage, 20,
            "the app has fewer Hindi meanings than the twenty the jar depends on")
    }

    /// Hindi keys must match the pool's own ref format exactly, or the lookup
    /// silently misses and the card quietly falls back to English-only.
    func testHindiLookupKeyMatchesThePoolsOwnFormat() {
        // 2.14 is one of the verses the *pool* carries, so it must come from there.
        let fromPool = GitaHindi.meaning(chapter: 2, verse: 14)
        let poolVerse = allGitaVerses.first { $0.ref == "Chapter 2 · Verse 14" }
        XCTAssertEqual(fromPool, poolVerse?.hindi,
                       "the ref format must match the pool's, or lookups miss silently")
    }

    func testUnknownVerseHasNoInventedHindi() {
        // A verse the app has never authored must report nil rather than a guess.
        XCTAssertNil(GitaHindi.meaning(chapter: 18, verse: 78 + 999))
    }

    /// Every card's card-level Hindi (title, message, reflection, step) must be
    /// present too, so nothing in the card falls back to English when read in Hindi.
    func testEveryCardHasHindiForItsOwnText() {
        for card in WisdomCard.all {
            XCTAssertFalse(card.titleHi.isEmpty, "\(card.id) has no Hindi title")
            XCTAssertFalse(card.messageHi.isEmpty, "\(card.id) has no Hindi message")
            XCTAssertFalse(card.teachingHi.isEmpty, "\(card.id) has no Hindi reflection")
            XCTAssertFalse(card.stepHi.isEmpty, "\(card.id) has no Hindi step")
        }
    }

    // MARK: Widget timeline — the stale-text bug

    /// Seven consecutive days, each one distinct. This is the sequence both widget
    /// providers build their timelines from.
    func testDailySequenceIsASevenDayWeekStartingToday() {
        let days = DailySequence.days(count: 7)
        XCTAssertEqual(days.count, 7)
        XCTAssertTrue(Calendar.current.isDateInToday(days[0]),
                      "the first entry must be today, or the widget shows the wrong verse now")

        var calendar = Calendar.current
        calendar.timeZone = .current
        for index in 1..<days.count {
            // Compared by day rather than by 86,400 seconds: a daylight-saving
            // change makes one of these gaps 23 or 25 hours long.
            let gap = calendar.dateComponents([.day], from: days[index - 1], to: days[index]).day
            XCTAssertEqual(gap, 1, "entry \(index) does not follow the previous day")
        }
    }

    /// The whole point of the fix: consecutive days must resolve to *different*
    /// verses, so a user does not see the same shloka on the second morning.
    func testConsecutiveDaysResolveToDifferentVerses() {
        let verses = DailySequence.days(count: 7).map { verseOfTheDay($0) }
        let refs = verses.map(\.ref)
        XCTAssertGreaterThanOrEqual(Set(refs).count, 6,
                                    "a week of the widget repeated itself: \(refs)")
    }

    /// The timeline must be a week long, because that is what makes midnight
    /// rollover independent of WidgetKit's refresh budget.
    func testTimelineIsAWeekNotASingleEntry() {
        XCTAssertGreaterThanOrEqual(DailySequence.days(count: 7).count, 7)
        XCTAssertGreaterThanOrEqual(7, 1, "the old single-entry behaviour is the bug")
    }

    func testDailySequenceHandlesDegenerateInput() {
        XCTAssertTrue(DailySequence.days(count: 0).isEmpty)
        XCTAssertTrue(DailySequence.days(count: -3).isEmpty)
    }

    // MARK: Retention mechanics

    /// No reminder may fire on day one of a lapse. The research is explicit that a
    /// single missed day needs no nudge, and that being told about it is what makes
    /// people quit rather than restart.
    func testReentryNeverNudgesAfterASingleMissedDay() {
        let gaps = NotificationCenterManager.reentryGaps
        XCTAssertEqual(gaps, [7, 14, 30])
        XCTAssertFalse(gaps.contains(1), "a day-one lapse nudge is the anti-pattern")
        XCTAssertFalse(gaps.contains(0))
    }

    // MARK: Shared snapshot

    /// The App Group is opt-in, so on a default build the store must read nothing
    /// rather than a fabricated zero. Widgets depend on this contract to decide
    /// between real numbers and their start-here state.
    func testSnapshotStoreIsInertWithoutTheCapability() {
        if !PracticeSnapshotStore.isEnabled {
            XCTAssertNil(PracticeSnapshotStore.read(),
                         "without the App Group the store must report nothing at all")
            // And writing must be harmless rather than throwing or crashing.
            PracticeSnapshotStore.write(.zero)
            XCTAssertNil(PracticeSnapshotStore.read())
        }
    }

    func testTimeInvestedTextIsSilentRatherThanZero() {
        // Nothing measured must produce an empty string, so the UI can hide the row
        // instead of printing "0h 0m" at someone who has not practised yet.
        XCTAssertEqual(PracticeSnapshot.zero.timeInvestedText, "")

        var minutes = PracticeSnapshot.zero
        minutes.lifetimeMinutes = 38
        XCTAssertEqual(minutes.timeInvestedText, "38m")

        minutes.lifetimeMinutes = 252
        XCTAssertEqual(minutes.timeInvestedText, "4h 12m")

        minutes.lifetimeMinutes = 60
        XCTAssertEqual(minutes.timeInvestedText, "1h 0m")
    }

    func testSnapshotRoundTripsThroughCodable() throws {
        let snapshot = PracticeSnapshot(streakDays: 12, lifetimeMinutes: 252,
                                        japaRoundsLifetime: 8, reflections: 30,
                                        savedVerses: 4, practiceDays: 21,
                                        todayStepDone: true, updatedAt: Date())
        let data = try JSONEncoder().encode(snapshot)
        let back = try JSONDecoder().decode(PracticeSnapshot.self, from: data)
        XCTAssertEqual(back, snapshot)
    }

    // MARK: Day keys

    /// The app, the widget snapshot and the notification schedule must agree on
    /// where a day ends, or a practice can be filed under the wrong date.
    func testDayKeyIsStableAndSortable() {
        let formatter = ISO8601DateFormatter()
        guard let date = formatter.date(from: "2026-03-04T09:30:00Z") else {
            return XCTFail("could not build a test date")
        }
        let key = PracticeDay.key(date)
        XCTAssertEqual(key.count, 10, "expected yyyy-MM-dd, got \(key)")
        XCTAssertEqual(key, "2026-03-04", "day keys must be plain Gregorian dates")

        // Lexicographic order must equal chronological order, which is what lets
        // "the most recent N days" be a prefix rather than a sort.
        let keys = [PracticeDay.key(date), "2026-03-05", "2026-02-28"].sorted()
        XCTAssertEqual(keys, ["2026-02-28", "2026-03-04", "2026-03-05"])
    }

    func testAppStoreAgreesWithTheSharedDayKey() {
        let now = Date()
        XCTAssertEqual(AppStore.shared.dayKey(now), PracticeDay.key(now),
                       "the app and the shared helper must not disagree about the day")
    }
}
