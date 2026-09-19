import XCTest
@testable import KrishnaPathDaily

/// Wisdom Jar: the ritual's state machine and the integrity of its content.
/// The picking logic is pure (no UI), so it can be tested exhaustively —
/// including the promise that two cards are never the same card.
final class WisdomJarTests: XCTestCase {

    /// Reproducible randomness for the state-machine tests.
    private struct SeededGenerator: RandomNumberGenerator {
        private var state: UInt64
        init(seed: UInt64) { self.state = seed &* 2_862_933_555_777_941_757 &+ 3_037_000_493 }
        mutating func next() -> UInt64 {
            state ^= state << 13
            state ^= state >> 7
            state ^= state << 17
            return state
        }
    }

    // MARK: Phases

    func testStartsAtEntry() {
        let session = WisdomJarSession()
        XCTAssertEqual(session.phase, .entry)
        XCTAssertTrue(session.drawn.isEmpty)
        XCTAssertEqual(session.mode, 1)
    }

    func testBeginPickingClearsAnyPreviousDraw() {
        var session = WisdomJarSession()
        var gen = SeededGenerator(seed: 1)
        session.beginPicking()
        session.pick(using: &gen)
        session.beginPicking()
        XCTAssertTrue(session.drawn.isEmpty, "a new ritual starts with an empty hand")
        XCTAssertEqual(session.phase, .picking)
    }

    func testRevealThenResult() {
        var session = WisdomJarSession()
        var gen = SeededGenerator(seed: 7)
        session.beginPicking()
        XCTAssertNotNil(session.pick(using: &gen))
        XCTAssertEqual(session.phase, .revealing)
        session.revealFinished()
        XCTAssertEqual(session.phase, .result)
    }

    // MARK: One card

    func testOneCardModeIsCompleteAfterASinglePick() {
        var session = WisdomJarSession()
        var gen = SeededGenerator(seed: 11)
        session.beginPicking()
        session.pick(using: &gen)
        XCTAssertTrue(session.isComplete)
        XCTAssertEqual(session.pickedCards.count, 1)
        XCTAssertNil(session.pick(using: &gen), "one-card mode never draws a second card")
    }

    // MARK: Two cards

    func testTwoCardModeNeedsTwoPicksAndNeverRepeats() {
        for seed in UInt64(1)...200 {
            var session = WisdomJarSession()
            var gen = SeededGenerator(seed: seed)
            session.setMode(2)
            session.beginPicking()
            XCTAssertNotNil(session.pick(using: &gen))
            XCTAssertFalse(session.isComplete, "one card is not the two the user asked for")
            session.revealFinished()
            session.pickAnother()
            XCTAssertNotNil(session.pick(using: &gen))
            XCTAssertTrue(session.isComplete)
            XCTAssertEqual(session.pickedCards.count, 2)
            XCTAssertNotEqual(session.drawn[0], session.drawn[1],
                              "the same card must never be drawn twice (seed \(seed))")
        }
    }

    func testTwoCardModeStopsAtTwo() {
        var session = WisdomJarSession()
        var gen = SeededGenerator(seed: 99)
        session.setMode(2)
        session.beginPicking()
        session.pick(using: &gen)
        session.pick(using: &gen)
        XCTAssertNil(session.pick(using: &gen))
        XCTAssertEqual(session.drawn.count, 2)
    }

    func testModeIsClampedToOneOrTwo() {
        var session = WisdomJarSession()
        session.setMode(9)
        XCTAssertEqual(session.mode, 2)
        session.setMode(0)
        XCTAssertEqual(session.mode, 1)
        session.setMode(-4)
        XCTAssertEqual(session.mode, 1)
    }

    func testSwitchingToOneCardAfterADrawKeepsTheFirstCard() {
        var session = WisdomJarSession()
        var gen = SeededGenerator(seed: 5)
        session.setMode(2)
        session.beginPicking()
        session.pick(using: &gen)
        session.pick(using: &gen)
        XCTAssertEqual(session.drawn.count, 2)
        session.setMode(1)
        XCTAssertEqual(session.drawn.count, 1, "the second card is released, the first stays")
        XCTAssertTrue(session.isComplete)
    }

    // MARK: Randomness and reset

    func testRandomPicksAreAlwaysInsideTheDeckAndUnique() {
        var session = WisdomJarSession()
        session.setMode(2)
        for _ in 0..<300 {
            session.reset()
            session.setMode(2)
            session.beginPicking()
            session.pick()
            session.pick()
            XCTAssertEqual(Set(session.drawn).count, session.drawn.count)
            for index in session.drawn {
                XCTAssertTrue(WisdomCard.all.indices.contains(index))
            }
        }
    }

    /// "Pick another card" after a finished ritual must actually give another card:
    /// the hand empties, so nothing is refused as a duplicate.
    func testStartingANewHandAfterCompletionCanDrawAgain() {
        var session = WisdomJarSession()
        var gen = SeededGenerator(seed: 41)
        session.setMode(2)
        session.beginPicking()
        session.pick(using: &gen)
        session.revealFinished()
        session.pickAnother()
        session.pick(using: &gen)
        session.revealFinished()
        XCTAssertTrue(session.isComplete)
        XCTAssertNil(session.pick(using: &gen), "a finished hand cannot draw")

        session.newHand()
        XCTAssertTrue(session.drawn.isEmpty, "a new hand starts empty")
        XCTAssertEqual(session.phase, .picking)
        XCTAssertNotNil(session.pick(using: &gen), "the jar must give again")
        XCTAssertEqual(session.pickedCards.count, 1)
    }

    func testResetReturnsToTheStart() {
        var session = WisdomJarSession()
        var gen = SeededGenerator(seed: 21)
        session.beginPicking()
        session.pick(using: &gen)
        session.revealFinished()
        session.reset()
        XCTAssertEqual(session.phase, .entry)
        XCTAssertTrue(session.drawn.isEmpty)
    }

    // MARK: Background / foreground

    func testBackgroundingMidRevealSettlesOnTheMessage() {
        var session = WisdomJarSession()
        var gen = SeededGenerator(seed: 33)
        session.beginPicking()
        session.pick(using: &gen)
        XCTAssertEqual(session.phase, .revealing)
        session.reconcileAfterBackground()
        XCTAssertEqual(session.phase, .result, "never come back to a half-drawn card")
        XCTAssertEqual(session.pickedCards.count, 1)
    }

    func testBackgroundingWhilePickingChangesNothing() {
        var session = WisdomJarSession()
        session.beginPicking()
        session.reconcileAfterBackground()
        XCTAssertEqual(session.phase, .picking)
    }

    // MARK: Content integrity

    func testDeckHasTwentyOriginalCardsWithUniqueReferences() {
        XCTAssertEqual(WisdomCard.all.count, 20)
        XCTAssertEqual(Set(WisdomCard.all.map(\.id)).count, 20, "card ids must be unique")
        XCTAssertEqual(Set(WisdomCard.all.map(\.ref)).count, 20, "one card per verse")
    }

    /// The message screen inherits the card's colour, so two cards sharing a colour
    /// would make the reveal feel arbitrary. Colours must be distinct.
    func testEveryCardHasItsOwnColour() {
        var seen = Set<String>()
        for card in WisdomCard.all {
            let ui = UIColor(card.accent)
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            ui.getRed(&r, green: &g, blue: &b, alpha: &a)
            let key = String(format: "%.3f-%.3f-%.3f", r, g, b)
            XCTAssertTrue(seen.insert(key).inserted, "\(card.id) shares its colour with another card")
        }
    }

    /// Every card must carry a concrete, doable action — the app's whole promise is
    /// "one small step", so a card without one is an unfinished card.
    func testEveryCardHasASmallStepInBothLanguages() {
        for card in WisdomCard.all {
            XCTAssertFalse(card.stepEn.isEmpty, "\(card.id) needs an English step")
            XCTAssertFalse(card.stepHi.isEmpty, "\(card.id) needs a Hindi step")
            XCTAssertLessThan(card.stepEn.count, 160, "\(card.id)'s step is too long to be small")
        }
    }

    /// "Did this land?" is stored locally and never shown back as a score.
    @MainActor
    func testJarFeedbackIsRecordedLocally() {
        UserDefaults.standard.removeObject(forKey: AppStore.jarFeedbackKey) // clean slate: key persists across runs
        let store = AppStore()
        store.logJarCard("peace", landed: true)
        store.logJarCard("peace", landed: true)
        store.logJarCard("peace", landed: false)
        XCTAssertEqual(store.jarCardScore("peace"), 1)
        XCTAssertNil(store.jarCardScore("never-rated-card"))
    }

    func testEveryCardIsCompleteInBothLanguages() {
        for card in WisdomCard.all {
            XCTAssertFalse(card.title.isEmpty, "\(card.id) needs a title")
            XCTAssertFalse(card.titleHi.isEmpty, "\(card.id) needs a Hindi title")
            XCTAssertFalse(card.message.isEmpty, "\(card.id) needs a message")
            XCTAssertFalse(card.messageHi.isEmpty, "\(card.id) needs a Hindi message")
            XCTAssertFalse(card.teaching.isEmpty, "\(card.id) needs a teaching line")
            XCTAssertFalse(card.teachingHi.isEmpty, "\(card.id) needs a Hindi teaching line")
        }
    }

    func testEveryCardPointsAtAVerseThatExistsInTheLibrary() {
        for card in WisdomCard.all {
            XCTAssertNotNil(GitaLibrary.verse(chapter: card.chapter, verse: card.verse),
                            "\(card.title) points at \(card.ref), which is missing from the library")
        }
    }

    func testShortEchoStaysReadable() {
        let long = String(repeating: "a", count: 400)
        XCTAssertLessThanOrEqual(WisdomJarView.shortEcho(long).count, 148)
        XCTAssertEqual(WisdomJarView.shortEcho("Life is short. Then more words follow."), "Life is short")
    }
}
