import XCTest
@testable import KrishnaPathDaily

/// The share block is what leaves the app, so it has to be exact, stable, and
/// honest about a score it cannot exceed.
final class Wave6ChallengeShareTests: XCTestCase {
    private let day = "2026-11-03"

    func testExactBlock() {
        let text = ChallengeShare.text(dayKey: day, correct: 2, total: 3, streak: 4)
        XCTAssertEqual(text, """
        Bhagavad Gita · Daily Challenge · 2026-11-03
        🟩🟩⬜ 2/3
        🔥 4-day streak
        krishnapath://challenge
        """)
    }

    func testSameInputsAlwaysProduceTheSameBlock() {
        let a = ChallengeShare.text(dayKey: day, correct: 1, total: 3, streak: 2)
        let b = ChallengeShare.text(dayKey: day, correct: 1, total: 3, streak: 2)
        XCTAssertEqual(a, b)
    }

    func testSquaresMatchTheScore() {
        let text = ChallengeShare.text(dayKey: day, correct: 3, total: 3, streak: 1)
        XCTAssertEqual(text.filter { $0 == "🟩" }.count, 3)
        XCTAssertEqual(text.filter { $0 == "⬜" }.count, 0)

        let zero = ChallengeShare.text(dayKey: day, correct: 0, total: 3, streak: 0)
        XCTAssertEqual(zero.filter { $0 == "🟩" }.count, 0)
        XCTAssertEqual(zero.filter { $0 == "⬜" }.count, 3)
    }

    func testScoreIsClampedToTheQuestionCount() {
        let text = ChallengeShare.text(dayKey: day, correct: 9, total: 3, streak: 0)
        XCTAssertTrue(text.contains("3/3"))
        XCTAssertEqual(text.filter { $0 == "🟩" }.count, 3)
        XCTAssertFalse(text.contains("9/3"))
    }

    func testNoStreakLineBeforeTheFirstCompletion() {
        let text = ChallengeShare.text(dayKey: day, correct: 1, total: 3, streak: 0)
        XCTAssertFalse(text.contains("🔥"))
        XCTAssertTrue(text.hasSuffix(ChallengeShare.link))
    }
}
