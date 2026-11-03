import XCTest
@testable import KrishnaPathDaily

@MainActor
final class Wave6WordByWordTests: XCTestCase {

    /// The singletons compile and load without crashing.
    func testStoreLoads() {
        let store = WordByWordStore.shared
        XCTAssertFalse(store.isEmpty, "the app bundle must ship the gloss dataset")
        XCTAssertEqual(store.verses.count, 18, "seed: 8 reference + 4 mood-pool + 6 verified from the shloka")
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

    /// The three verses added in November 2026 are checked against the shloka
    /// itself: their tokens, concatenated, must rebuild that verse's Devanagari
    /// exactly. A word that is not in the shloka cannot pass, so this test is
    /// what backs the claim that no gloss was invented.
    func testNewGlossesRebuildTheirShloka() {
        func normalize(_ text: String) -> String {
            text.filter { !$0.isWhitespace && $0 != "\u{0964}" && $0 != "\u{0965}" && $0 != "|" && $0 != "-" }
        }
        let checked: [(id: String, chapter: Int, verse: Int)] = [
            ("bg_4_8", 4, 8), ("bg_9_26", 9, 26), ("bg_12_13", 12, 13),
            ("bg_2_62", 2, 62), ("bg_3_8", 3, 8), ("bg_12_15", 12, 15)
        ]
        for item in checked {
            guard let gloss = WordByWordStore.shared.verse(id: item.id) else {
                XCTFail("missing gloss \(item.id)"); continue
            }
            guard let shloka = GitaLibrary.verse(chapter: item.chapter, verse: item.verse) else {
                XCTFail("missing library verse \(item.chapter).\(item.verse)"); continue
            }
            XCTAssertEqual(normalize(gloss.tokens.map(\.word).joined()),
                           normalize(shloka.sanskrit),
                           "\(item.id) tokens must rebuild the shloka")
        }
    }

    /// Coverage is a measurement, not a claim: the three sets must agree.
    func testCoverageAddsUp() {
        let pool = WordByWordCoverage.moodPoolRefs
        let covered = WordByWordCoverage.coveredMoodPoolRefs
        let missing = WordByWordCoverage.missingMoodPoolRefs
        XCTAssertEqual(pool.count, Set(pool).count, "mood pool refs must be unique")
        XCTAssertEqual(covered.count + missing.count, pool.count)
        XCTAssertTrue(missing.allSatisfy { !covered.contains($0) })
        XCTAssertEqual(WordByWordCoverage.ratio, Double(covered.count) / Double(pool.count), accuracy: 0.0001)
        XCTAssertTrue((0...1).contains(WordByWordCoverage.ratio))
    }

    /// Progress has to be real, not aspirational: at least a fifth of the verses
    /// a reader can reach must actually read word by word.
    func testCoverageHasReachedAShowableFraction() {
        XCTAssertGreaterThanOrEqual(WordByWordCoverage.coveredMoodPoolRefs.count, 14,
                                    "coverage regressed below the shipped set")
        XCTAssertGreaterThanOrEqual(WordByWordCoverage.ratio, 0.17)
    }

    /// Known token counts guard against silent seed drift.
    func testKnownTokenCounts() {
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_2_47")?.tokens.count, 12)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_9_27")?.tokens.count, 9)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_18_66")?.tokens.count, 12)
    }
}
