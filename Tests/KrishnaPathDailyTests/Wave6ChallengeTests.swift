import XCTest
@testable import KrishnaPathDaily

@MainActor
final class Wave6ChallengeTests: XCTestCase {

    private func freshStore() -> AppStore {
        UserDefaults.standard.removeObject(forKey: "kpd.challengeState")
        return AppStore()
    }

    private func day(_ offset: Int) -> String {
        let date = Calendar.current.date(byAdding: .day, value: offset, to: Date()) ?? Date()
        return PracticeDay.key(date)
    }

    /// The same calendar day always yields the same three questions.
    func testDeterministicDailySelection() {
        let a = ChallengeBank.questions()
        let b = ChallengeBank.questions()
        XCTAssertEqual(a.count, 3)
        XCTAssertEqual(a.map(\.id), b.map(\.id), "same day must yield the same questions")
    }

    /// Consecutive days draw different sets from the bank.
    func testConsecutiveDaysDiffer() {
        let today = ChallengeBank.questions()
        let tomorrow = ChallengeBank.questions(for: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date())
        XCTAssertNotEqual(today.map(\.id), tomorrow.map(\.id))
    }

    /// Bank integrity: every question has 4 options, an in-range answer, and a
    /// unique id grounded in a real verse.
    func testBankIntegrity() {
        XCTAssertEqual(ChallengeBank.all.count, 12)
        XCTAssertEqual(Set(ChallengeBank.all.map(\.id)).count, 12, "question ids must be unique")
        for question in ChallengeBank.all {
            XCTAssertEqual(question.options.count, 4)
            XCTAssertTrue(question.options.indices.contains(question.correctIndex))
            XCTAssertGreaterThan(question.chapter, 0)
            XCTAssertGreaterThan(question.verse, 0)
            XCTAssertTrue(question.verseRef.contains("Chapter"))
            XCTAssertFalse(question.prompt.isEmpty)
        }
    }

    /// A fresh state can take today's challenge.
    func testFreshStateCanTakeChallenge() {
        let store = freshStore()
        XCTAssertTrue(store.canTakeTodaysChallenge)
        XCTAssertEqual(store.challengeState.streak, 0)
        XCTAssertEqual(store.challengeState.xp, 0)
        XCTAssertEqual(store.challengeState.averageCorrect, 0)
        XCTAssertNil(store.challengeState.bestDay)
    }

    /// Completing awards XP (10 per correct) and starts the streak.
    func testCompletionAwardsXpAndStreak() {
        let store = freshStore()
        store.completeToday(correctCount: 2, answers: [0, 1, 0])
        XCTAssertFalse(store.canTakeTodaysChallenge)
        XCTAssertEqual(store.challengeState.xp, 20)
        XCTAssertEqual(store.challengeState.streak, 1)
        XCTAssertEqual(store.challengeState.lastCompletedDay, PracticeDay.key())
        XCTAssertEqual(store.challengeState.results.count, 1)
        XCTAssertEqual(store.challengeState.results.first?.answers, [0, 1, 0])
        XCTAssertEqual(store.challengeState.averageCorrect, 2)
    }

    /// Completing twice the same day is a no-op — one free challenge per day.
    func testSecondCompletionSameDayIsNoOp() {
        let store = freshStore()
        store.completeToday(correctCount: 3, answers: [0, 0, 0])
        let first = store.challengeState
        store.completeToday(correctCount: 3, answers: [0, 0, 0])
        XCTAssertEqual(store.challengeState.xp, first.xp)
        XCTAssertEqual(store.challengeState.streak, first.streak)
        XCTAssertEqual(store.challengeState.results.count, first.results.count)
    }

    /// A completed yesterday extends the streak.
    func testStreakExtendsAfterYesterday() {
        let store = freshStore()
        store.challengeState = ChallengeState(lastCompletedDay: day(-1), streak: 3, xp: 30)
        store.completeToday(correctCount: 1, answers: [0, 1, 1])
        XCTAssertEqual(store.challengeState.streak, 4)
        XCTAssertEqual(store.challengeState.xp, 40)
    }

    /// A gap (day before yesterday, not yesterday) restarts the streak at 1 —
    /// a fresh start, not a shame reset.
    func testStreakRestartsAfterGap() {
        let store = freshStore()
        store.challengeState = ChallengeState(lastCompletedDay: day(-2), streak: 5, xp: 50)
        store.completeToday(correctCount: 2, answers: [0, 1, 0])
        XCTAssertEqual(store.challengeState.streak, 1, "a gap restarts, not punishes")
    }

    /// The first-ever completion starts at 1 even with a stored streak value.
    func testFirstCompletionStartsStreak() {
        let store = freshStore()
        store.challengeState = ChallengeState(lastCompletedDay: "", streak: 0, xp: 0)
        store.completeToday(correctCount: 3, answers: [0, 1, 2])
        XCTAssertEqual(store.challengeState.streak, 1)
        XCTAssertEqual(store.challengeState.bestDay?.correctCount, 3)
    }

    /// State persists through UserDefaults (didSet runs on assignment).
    func testChallengeStatePersists() {
        let store = freshStore()
        store.completeToday(correctCount: 2, answers: [0, 1, 0])
        let data = UserDefaults.standard.data(forKey: "kpd.challengeState")
        XCTAssertNotNil(data)
        let decoded = try? JSONDecoder().decode(ChallengeState.self, from: data!)
        XCTAssertEqual(decoded?.streak, store.challengeState.streak)
        XCTAssertEqual(decoded?.xp, store.challengeState.xp)
        XCTAssertEqual(decoded?.results.count, store.challengeState.results.count)
    }
}
