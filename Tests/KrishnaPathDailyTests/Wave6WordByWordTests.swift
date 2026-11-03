import XCTest
@testable import KrishnaPathDaily

@MainActor
final class Wave6WordByWordTests: XCTestCase {

    /// The singletons compile and load without crashing.
    func testStoreLoads() {
        let store = WordByWordStore.shared
        XCTAssertFalse(store.isEmpty, "the app bundle must ship the gloss dataset")
        XCTAssertEqual(store.verses.count, 12, "seed: 8 reference + 4 mood-pool verses")
    }

    /// Every documented seed verse is reachable by its seed id and carries
    /// tokens.
    func testSeedVersesPresent() {
        let ids = [
            "bg_18_66", "bg_2_63", "bg_2_47", "bg_2_14",
            "bg_6_5", "bg_2_48", "bg_9_27", "bg_18_65",
            "bg_2_20", "bg_3_19", "bg_3_35", "bg_6_40"
        ]
        for id in ids {
            let verse = WordByWordStore.shared.verse(id: id)
            XCTAssertNotNil(verse, "seed verse \(id) must load")
            XCTAssertFalse(verse?.tokens.isEmpty ?? true, "\(id) must have tokens")
        }
    }

    /// A verse not in the seed must NEVER fabricate a gloss.
    func testUnseededVerseReturnsNil() {
        XCTAssertNil(WordByWordStore.shared.verse(id: "bg_5_29"))
        XCTAssertNil(WordByWordStore.shared.verse(for: "Chapter 5 · Verse 29"))
        XCTAssertNil(WordByWordStore.shared.verse(for: "Chapter 16 · Verse 2"), "deliberately deferred — must stay nil until the data lands")
    }

    /// The ref format the app uses matches the store's built ref.
    func testRefLookupMatchesAppRefs() {
        XCTAssertNotNil(WordByWordStore.shared.verse(for: "Chapter 2 · Verse 47"))
        XCTAssertNotNil(WordByWordStore.shared.verse(for: "Chapter 18 · Verse 66"))
    }

    /// Every token carries all three fields, in our own wording.
    func testTokenIntegrity() {
        for verse in WordByWordStore.shared.verses {
            for token in verse.tokens {
                XCTAssertFalse(token.word.isEmpty, "\(verse.id): empty word")
                XCTAssertFalse(token.iast.isEmpty, "\(verse.id): empty iast")
                XCTAssertFalse(token.meaning.isEmpty, "\(verse.id): empty meaning")
            }
        }
    }

    /// Known token counts guard against silent seed drift.
    func testKnownTokenCounts() {
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_2_47")?.tokens.count, 12)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_9_27")?.tokens.count, 9)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_18_66")?.tokens.count, 12)
    }
}
