import XCTest
@testable import KrishnaPathDaily

/// The lemma index quotes glosses; it must never author one.
///
/// Every test here asks the same question in a different way: could this entry
/// have come from anywhere other than a token of a shloka-verified verse? If a
/// single test can be satisfied by a guessed meaning, the index is wrong.
final class LemmaGlossIndexTests: XCTestCase {

    // MARK: helpers

    private func token(_ word: String, _ iast: String, _ meaning: String,
                       hindi: String? = nil, phrase: Bool = false) -> WordByWordToken {
        WordByWordToken(word: word, iast: iast, meaning: meaning, hindi: hindi, phrase: phrase)
    }

    private func verse(_ id: String, _ chapterVerse: String,
                       _ tokens: [WordByWordToken], verified: Bool = true) -> WordByWordVerse {
        WordByWordVerse(id: id, chapterVerse: chapterVerse, tokens: tokens, shlokaVerified: verified)
    }

    /// A tiny corpus with two verses that share one printed word.
    private var sample: [WordByWordVerse] {
        [
            verse("bg_2_47", "2.47", [
                token("कर्मण्येवाधिकारस्ते", "karmaṇy evādhikāraste", "your right is to action alone", hindi: "कर्म में ही तुम्हारा अधिकार है"),
                token("मा", "mā", "never", hindi: "कभी नहीं"),
            ]),
            verse("bg_2_50", "2.50", [
                token("मा", "mā", "do not", hindi: "मत"),
            ]),
            verse("bg_9_23", "9.23", [
                token("मेऽच्युत", "me acyuta", "for me, O Achyuta", hindi: "मेरा, हे अच्युत", phrase: true),
            ]),
        ]
    }

    // MARK: only verified glosses are cited

    func testIndexOnlyCitesVerifiedVerses() {
        let store = WordByWordStore.shared
        let index = LemmaGlossIndex(verses: store.verses)
        XCTAssertFalse(index.isEmpty, "the shipped dataset must produce an index")

        for word in allIndexedWords(index, verses: store.verses) {
            for entry in index.entries(for: word) {
                guard let verse = store.verse(id: entry.verseId) else {
                    XCTFail("cited verse \(entry.verseId) is not in the dataset"); continue
                }
                XCTAssertTrue(verse.isShlokaVerified,
                              "\(entry.ref) is not shloka-verified, so it may not be quoted elsewhere")
            }
        }
    }

    /// Every field of an entry is copied, not composed: the same tuple must exist
    /// as a token of the cited verse.
    func testEveryEntryMatchesATokenOfItsCitedVerseExactly() {
        let store = WordByWordStore.shared
        let index = LemmaGlossIndex(verses: store.verses)

        for entry in allEntries(index, verses: store.verses) {
            guard let verse = store.verse(id: entry.verseId) else {
                XCTFail("unresolvable verse \(entry.verseId)"); continue
            }
            let match = verse.tokens.first { token in
                LemmaSurface.key(token.word) == LemmaSurface.key(entry.word)
                    && token.iast == entry.iast
                    && token.meaning == entry.meaning
                    && token.isPhrase == entry.isPhrase
            }
            XCTAssertNotNil(match, "\(entry.ref) has no token matching the entry for \(entry.word)")
            XCTAssertNotEqual(entry.meaning.trimmingCharacters(in: .whitespacesAndNewlines), "",
                              "an empty meaning can never be cited")
            XCTAssertFalse(entry.word.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    /// A citation names a verse the reader can actually open, and that verse's
    /// shloka really prints the word.
    func testEveryCitationResolvesToARealVersePrintingThatWord() {
        let index = LemmaGlossIndex.shared
        XCTAssertGreaterThan(index.citedVerseCount, 0)

        for entry in allEntries(index, verses: WordByWordStore.shared.verses) {
            guard let parts = LemmaSurface.parse(ref: entry.ref),
                  let verse = GitaLibrary.verse(chapter: parts.chapter, verse: parts.verse) else {
                XCTFail("\(entry.ref) does not resolve to a GitaLibrary verse"); continue
            }
            let printed = LemmaSurface.words(inSanskrit: verse.sanskrit).map(LemmaSurface.key)
            XCTAssertTrue(printed.contains(LemmaSurface.key(entry.word)),
                          "\(entry.ref) prints \(entry.word) nowhere in its shloka")
        }
    }

    /// No key exists that is not a printed token of the corpus.
    func testIndexAddsNoKeyOfItsOwn() {
        let store = WordByWordStore.shared
        let index = LemmaGlossIndex(verses: store.verses)
        let tokenKeys = Set(store.verses.filter(\.isShlokaVerified)
            .flatMap { $0.tokens.map { LemmaSurface.key($0.word) } }
            .filter { !$0.isEmpty })
        XCTAssertEqual(index.wordCount, tokenKeys.count)

        for key in tokenKeys {
            XCTAssertFalse(index.entries(for: key).isEmpty, "token \(key) is not indexed")
        }
    }

    // MARK: phrases are never split

    func testPhraseChunkIsLookedUpWholeAndInsideTheChunkIsUnknown() {
        let index = LemmaGlossIndex(verses: sample)

        let whole = index.entries(for: "मेऽच्युत")
        XCTAssertEqual(whole.count, 1)
        XCTAssertTrue(whole[0].isPhrase)
        XCTAssertEqual(whole[0].meaning, "for me, O Achyuta")

        // The parts of a sandhi chunk are not words the shloka prints. Guessing
        // them would be inventing a word boundary, so the index says "unknown".
        XCTAssertTrue(index.entries(for: "मे").allSatisfy { $0.word != "मेऽच्युत" })
        XCTAssertTrue(index.entries(for: "अच्युत").isEmpty,
                      "a sandhi chunk's tail is not a printed word")
    }

    func testEveryPhraseEntryComesFromAPhraseToken() {
        let store = WordByWordStore.shared
        let index = LemmaGlossIndex(verses: store.verses)
        for entry in allEntries(index, verses: store.verses) where entry.isPhrase {
            let verse = store.verse(id: entry.verseId)
            XCTAssertTrue(verse?.tokens.contains { $0.word == entry.word && $0.isPhrase } ?? false,
                          "\(entry.word) is marked a phrase but its token is not")
        }
    }

    // MARK: normalisation forgives presentation, never letters

    func testLookupIgnoresDandaSpacingAndZeroWidthJoiners() {
        let store = WordByWordStore.shared
        let index = LemmaGlossIndex(verses: store.verses)
        let plain = index.entries(for: "कर्मण्येवाधिकारस्ते")
        XCTAssertFalse(plain.isEmpty, "the canonical form must be indexed")
        XCTAssertEqual(index.entries(for: "  कर्मण्येवाधिकारस्ते। "), plain)
        XCTAssertEqual(index.entries(for: "कर्मण्येवाधिकार\u{200D}स्ते"), plain)
    }

    func testDifferentWordsNeverCollapseIntoOneKey() {
        XCTAssertNotEqual(LemmaSurface.key("कर्म"), LemmaSurface.key("कर्मन्"))
        XCTAssertEqual(LemmaSurface.key(" धर्म "), LemmaSurface.key("धर्म।"))
        XCTAssertEqual(LemmaSurface.key(""), "")
    }

    func testUnknownAndEmptyWordsReturnNothing() {
        let index = LemmaGlossIndex(verses: sample)
        for unknown in ["", "   ", "।।", "not sanskrit", "क्zz", "xyz"] {
            XCTAssertTrue(index.entries(for: unknown).isEmpty, "\"\(unknown)\" must not resolve")
        }
    }

    // MARK: rejecting bad data rather than citing it

    func testUnverifiedVerseIsNeverCited() {
        let mixed = sample + [verse("bg_1_1", "1.1",
                                     [token("धर्मक्षेत्रे", "dharmakṣetre", "field of dharma")],
                                     verified: false)]
        let index = LemmaGlossIndex(verses: mixed)
        XCTAssertTrue(index.entries(for: "धर्मक्षेत्रे").isEmpty,
                      "an unverified gloss may not be quoted anywhere")
        XCTAssertEqual(index.citedVerseCount, 3)
    }

    func testEmptyMeaningIsNeverCited() {
        let index = LemmaGlossIndex(verses: [
            verse("bg_x", "2.1", [
                token("शब्द", "śabda", ""),
                token("अर्थ", "artha", "   "),
                token("ज्ञान", "jñāna", "knowledge"),
            ]),
        ])
        XCTAssertTrue(index.entries(for: "शब्द").isEmpty)
        XCTAssertTrue(index.entries(for: "अर्थ").isEmpty)
        XCTAssertEqual(index.entries(for: "ज्ञान").count, 1)
        XCTAssertEqual(index.wordCount, 1)
    }

    func testEmptyHindiFallsBackToEnglishInsteadOfBlank() {
        let index = LemmaGlossIndex(verses: [
            verse("bg_x", "2.1", [
                token("ज्ञान", "jñāna", "knowledge", hindi: ""),
                token("कर्म", "karma", "action", hindi: "कर्म"),
            ]),
        ])
        let jnana = index.entries(for: "ज्ञान")[0]
        XCTAssertNil(jnana.hindi)
        XCTAssertEqual(jnana.meaning(in: .hindi), "knowledge")
        XCTAssertEqual(index.entries(for: "कर्म")[0].meaning(in: .hindi), "कर्म")
        XCTAssertEqual(index.entries(for: "कर्म")[0].meaning(in: .english), "action")
    }

    // MARK: citations are places, not tallies

    func testWordIsCitedOncePerVerseAndSortedByVerseOrder() {
        let index = LemmaGlossIndex(verses: sample)
        let ma = index.entries(for: "मा")
        XCTAssertEqual(ma.map(\.ref), ["Chapter 2 · Verse 47", "Chapter 2 · Verse 50"])
        XCTAssertEqual(Set(ma.map(\.verseId)).count, ma.count, "one citation per verse")

        // Two identical words in one shloka are one place.
        let repeated = LemmaGlossIndex(verses: [
            verse("bg_y", "2.2", [token("शब्द", "śabda", "word"), token("शब्द", "śabda", "word")]),
        ])
        XCTAssertEqual(repeated.entries(for: "शब्द").count, 1)
    }

    func testDuplicateVerseIdsProduceOneCitationEach() {
        let copy = verse("bg_2_47", "2.47", [token("मा", "mā", "never")])
        let index = LemmaGlossIndex(verses: [copy, copy])
        XCTAssertEqual(index.entries(for: "मा").count, 1)
    }

    func testEarlierChaptersComeFirst() {
        let index = LemmaGlossIndex(verses: [
            verse("bg_9_1", "9.1", [token("मा", "mā", "not")]),
            verse("bg_2_1", "2.1", [token("मा", "mā", "never")]),
        ])
        XCTAssertEqual(index.entries(for: "मा").map(\.ref),
                       ["Chapter 2 · Verse 1", "Chapter 9 · Verse 1"])
    }

    // MARK: the shloka-scoped lookup

    func testKnownWordsFollowShlokaOrderAndSkipUnknowns() {
        let index = LemmaGlossIndex(verses: sample)
        let known = index.knownWords(inSanskrit: "अज्ञातम् कर्मण्येवाधिकारस्ते मा।")
        XCTAssertEqual(known.map(\.word), ["कर्मण्येवाधिकारस्ते", "मा"])
        XCTAssertTrue(known.allSatisfy { !$0.entries.isEmpty })
    }

    func testKnownWordsAreOfferedOncePerPrintedForm() {
        let index = LemmaGlossIndex(verses: sample)
        let known = index.knownWords(inSanskrit: "मा मा मा")
        XCTAssertEqual(known.map(\.word), ["मा"])
    }

    func testShlokaSplitKeepsSandhiIntact() {
        let words = LemmaSurface.words(inSanskrit: "मेऽच्युत शब्दस्तुमुलोऽभवत्।")
        XCTAssertEqual(words, ["मेऽच्युत", "शब्दस्तुमुलोऽभवत्"],
                       "splitting on whitespace and danda only, never inside a word")
    }

    func testRefParsing() {
        XCTAssertEqual(LemmaSurface.parse(ref: "Chapter 9 · Verse 23")?.chapter, 9)
        XCTAssertEqual(LemmaSurface.parse(ref: "Chapter 9 · Verse 23")?.verse, 23)
        XCTAssertNil(LemmaSurface.parse(ref: "Chapter nine"))
    }

    // MARK: copy

    func testCitationTextNamesWhereItWasSeen() {
        let one = LemmaCitation(refs: ["Chapter 2 · Verse 47"], language: .english)
        XCTAssertEqual(one.text, "Seen in Chapter 2 · Verse 47")
        XCTAssertEqual(one.refs.count, 1)

        let hi = LemmaCitation(refs: ["Chapter 2 · Verse 47"], language: .hindi)
        XCTAssertTrue(hi.text.contains("अध्याय 2"), hi.text)
        XCTAssertTrue(hi.text.contains("47"), hi.text)
        XCTAssertFalse(hi.text.contains("Chapter"), "the citation is written in the reader's language")

        // Grouped by chapter, and anything not named is counted.
        let sameChapter = LemmaCitation(refs: ["Chapter 2 · Verse 2", "Chapter 2 · Verse 11",
                                               "Chapter 2 · Verse 55", "Chapter 2 · Verse 58"],
                                        language: .english)
        XCTAssertEqual(sameChapter.text, "Seen in Chapter 2 · Verses 2, 11, 55 and 1 more")

        let many = LemmaCitation(refs: ["Chapter 2 · Verse 47", "Chapter 2 · Verse 50",
                                        "Chapter 3 · Verse 1", "Chapter 4 · Verse 2",
                                        "Chapter 5 · Verse 9"],
                                 language: .english)
        XCTAssertTrue(many.text.contains("and 1 more"), many.text)
        XCTAssertEqual(many.refs.count, 5)
        XCTAssertTrue(many.text.hasPrefix("Seen in "), "one sentence, not a list of refs")
        XCTAssertEqual(many.text.components(separatedBy: "Chapter").count - 1, 3)
        XCTAssertEqual(many.text.components(separatedBy: "Chapter").count - 1, 3,
                       "no chapter is named twice")

        XCTAssertFalse(LemmaCitation(refs: [], language: .hindi).text.isEmpty)
    }

    func testSharedWordsCopyIsBilingualAndNeverClaimsThisVerseIsGlossed() {
        let en = SharedWordsPresentation(words: ["कर्म"], language: .english)
        let hi = SharedWordsPresentation(words: ["कर्म"], language: .hindi)
        XCTAssertFalse(en.title.isEmpty); XCTAssertFalse(hi.title.isEmpty)
        XCTAssertNotEqual(en.title, hi.title)
        XCTAssertTrue(en.explanation.contains("already glossed"))
        XCTAssertFalse(en.isEmpty)

        let none = SharedWordsPresentation(words: [], language: .english)
        XCTAssertTrue(none.isEmpty)
        XCTAssertFalse(none.emptyLine.isEmpty)
    }

    // MARK: the shipped corpus

    func testShippedIndexIsWideEnoughToBeUseful() {
        let index = LemmaGlossIndex.shared
        XCTAssertGreaterThan(index.wordCount, 1500, "the corpus should offer many reusable words")
        XCTAssertEqual(index.citedVerseCount, WordByWordStore.shared.verses.filter(\.isShlokaVerified).count)
    }

    /// The point of the feature: a word from an unglossed mood verse can still be
    /// translated, and its citation is a verse that was checked.
    func testAnUnglossedMoodVerseStillHasTranslatableWords() {
        let index = LemmaGlossIndex.shared
        let unglossed = WordByWordCoverage.missingMoodPoolRefs
        // Coverage is complete today, so fall back to a verse outside the corpus.
        let candidates = unglossed.isEmpty
            ? ["Chapter 11 · Verse 32", "Chapter 15 · Verse 5", "Chapter 18 · Verse 66"]
            : unglossed

        var resolved = 0
        for ref in candidates {
            guard let parts = LemmaSurface.parse(ref: ref),
                  let verse = GitaLibrary.verse(chapter: parts.chapter, verse: parts.verse) else { continue }
            let known = index.knownWords(inSanskrit: verse.sanskrit)
            if !known.isEmpty {
                resolved += 1
                for item in known {
                    XCTAssertFalse(item.entries.isEmpty)
                    for entry in item.entries {
                        XCTAssertTrue(WordByWordStore.shared.verse(id: entry.verseId)?.isShlokaVerified ?? false)
                    }
                }
            }
        }
        XCTAssertGreaterThan(resolved, 0,
                             "at least one verse outside the gloss corpus must offer shared words")
    }

    // MARK: walking the index

    private func allIndexedWords(_ index: LemmaGlossIndex, verses: [WordByWordVerse]) -> Set<String> {
        Set(verses.filter(\.isShlokaVerified)
            .flatMap { $0.tokens.map(\.word) })
    }

    private func allEntries(_ index: LemmaGlossIndex, verses: [WordByWordVerse]) -> [LemmaGlossEntry] {
        allIndexedWords(index, verses: verses).flatMap { index.entries(for: $0) }
    }
}
