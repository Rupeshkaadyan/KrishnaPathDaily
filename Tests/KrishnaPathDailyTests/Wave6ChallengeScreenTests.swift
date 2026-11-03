import XCTest
@testable import KrishnaPathDaily

/// The challenge screen shuffles each day's options so the right answer is not
/// always first — which means the permutation itself has to be trustworthy:
/// stable for a day, complete, and pointing at the right answer.
final class Wave6ChallengeScreenTests: XCTestCase {
    private let dayKey = "2026-11-03"

    func testOptionsAreAPermutationForEveryQuestion() {
        for question in ChallengeBank.all {
            let presented = ChallengePresentation.options(for: question, dayKey: dayKey)
            XCTAssertEqual(presented.options.count, question.options.count, question.id)
            XCTAssertEqual(Set(presented.options), Set(question.options), question.id)
            XCTAssertTrue(question.options.indices.contains(presented.correctPosition), question.id)
            XCTAssertEqual(presented.options[presented.correctPosition],
                           question.options[question.correctIndex],
                           "position must point at the right answer: \(question.id)")
        }
    }

    func testOptionOrderIsStableWithinADay() {
        for question in ChallengeBank.all {
            let first = ChallengePresentation.options(for: question, dayKey: dayKey)
            let second = ChallengePresentation.options(for: question, dayKey: dayKey)
            XCTAssertEqual(first.options, second.options, question.id)
            XCTAssertEqual(first.correctPosition, second.correctPosition, question.id)
        }
    }

    func testDifferentDaysCanPresentDifferentOrders() {
        // Not a guarantee for any single question, but across the whole bank the
        // order must respond to the day at all — otherwise the seed is ignored.
        let today = ChallengeBank.all.map { ChallengePresentation.options(for: $0, dayKey: dayKey).options }
        let other = ChallengeBank.all.map { ChallengePresentation.options(for: $0, dayKey: "2026-11-04").options }
        XCTAssertNotEqual(today, other)
    }

    func testPracticeSetExcludesTodaysQuestionsAndStaysSmall() {
        let daily = ChallengeBank.questions()
        let practice = ChallengePresentation.practiceSet(dayKey: dayKey, excluding: daily, limit: 5)

        XCTAssertFalse(practice.isEmpty)
        XCTAssertLessThanOrEqual(practice.count, 5)
        XCTAssertTrue(practice.allSatisfy { !daily.map(\.id).contains($0.id) },
                      "practice must not repeat the scored questions")
        XCTAssertEqual(practice, ChallengePresentation.practiceSet(dayKey: dayKey, excluding: daily, limit: 5))
    }
}
