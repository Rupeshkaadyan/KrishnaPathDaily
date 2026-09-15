import XCTest
@testable import KrishnaPathDaily

/// Japa Mala: 108 beads per round, daily reset, lifetime round counting.
@MainActor
final class MalaTests: XCTestCase {

    /// Each test gets a store with no persisted profile — UserDefaults is shared,
    /// so leftover mala counts from a previous test would leak in.
    private func freshStore() -> AppStore {
        UserDefaults.standard.removeObject(forKey: "kpd.profile")
        return AppStore()
    }

    // MARK: A full round is exactly 108 taps

    func testOneRoundIsExactlyOneHundredEightTaps() {
        let store = freshStore()
        for _ in 0..<107 {
            XCTAssertFalse(store.countMalaBead(), "round must not complete before 108 taps")
        }
        XCTAssertTrue(store.countMalaBead(), "the 108th tap completes the round")
    }

    func testCompletedRoundResetsBeadsAndCountsLifetime() {
        let store = freshStore()
        for _ in 0..<108 { store.countMalaBead() }
        let state = store.malaState()
        XCTAssertEqual(state.beadsToday, 0, "beads reset after a completed round")
        XCTAssertEqual(state.roundsToday, 1)
        XCTAssertEqual(state.roundsLifetime, 1)
    }

    func testTwoRoundsLifetimeCountsTwo() {
        let store = freshStore()
        for _ in 0..<216 { store.countMalaBead() }
        XCTAssertEqual(store.malaState().roundsLifetime, 2)
        XCTAssertEqual(store.malaState().roundsToday, 2)
    }

    // MARK: Round-completion flag drives the gold burst animation

    func testRoundJustCompletedFlagOnlyOn107thBead() {
        let store = freshStore()
        for _ in 0..<107 {
            XCTAssertFalse(store.malaState().roundJustCompleted)
            store.countMalaBead()
        }
        XCTAssertTrue(store.malaState().roundJustCompleted, "flag set at 107 beads — next tap finishes the round")
        store.countMalaBead()
        XCTAssertFalse(store.malaState().roundJustCompleted)
    }

    // MARK: Reset

    func testResetTodayClearsBeadsButKeepsRounds() {
        let store = freshStore()
        for _ in 0..<54 { store.countMalaBead() }
        store.resetMalaToday()
        XCTAssertEqual(store.malaState().beadsToday, 0)
        XCTAssertEqual(store.malaState().roundsToday, 0)
    }

    // MARK: Calendar-day rollover

    func testBeadsResetWhenTheDayChanges() {
        let store = freshStore()
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"

        // Count today…
        for _ in 0..<40 { store.countMalaBead() }
        XCTAssertEqual(store.malaState().beadsToday, 40)

        // …then pretend the last count happened yesterday.
        let yesterday = fmt.string(from: Calendar.current.date(byAdding: .day, value: -1, to: Date())!)
        store.profile.malaLastCountDay = yesterday
        XCTAssertEqual(store.malaState().beadsToday, 0, "new day must start from zero beads")
    }

    func testMidRoundRolloverDoesNotCreateAGhostRound() {
        let store = freshStore()
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        for _ in 0..<50 { store.countMalaBead() }
        store.profile.malaLastCountDay = fmt.string(from: Calendar.current.date(byAdding: .day, value: -1, to: Date())!)
        // First tap on the new day restarts the count.
        XCTAssertFalse(store.countMalaBead())
        XCTAssertEqual(store.profile.malaBeadsToday, 1)
        XCTAssertEqual(store.malaState().roundsToday, 0, "an unfinished round must not count")
    }
}
