import XCTest
import SwiftUI
@testable import KrishnaPathDaily

@MainActor
final class Wave6WordByWordTests: XCTestCase {

    /// The bundled dataset is what ships; nothing here may be invented at runtime.
    func testStoreLoads() {
        let store = WordByWordStore.shared
        XCTAssertFalse(store.isEmpty, "the app bundle must ship the gloss dataset")
        XCTAssertEqual(store.verses.count, 395, "all 372 verses of chapters 1-9 (47/72/43/42/29/47/30/28/34) plus the 23 mood-pool refs drawn from chapters 10-18")
    }

    /// Every gloss claims to be checked against the shloka now, so every gloss
    /// must say so.
    func testEveryGlossIsShlokaVerified() {
        let unverified = WordByWordStore.shared.verses.filter { !$0.isShlokaVerified }
        XCTAssertTrue(unverified.isEmpty,
                      "unverified glosses: \(unverified.map(\.chapterVerse))")
    }

    /// The whole point of this cycle: every verse the mood picker can surface
    /// reads word by word.
    func testEveryMoodPoolVerseIsGlossed() {
        XCTAssertEqual(WordByWordCoverage.moodPoolRefs.count, 80)
        XCTAssertTrue(WordByWordCoverage.missingMoodPoolRefs.isEmpty,
                      "still missing: \(WordByWordCoverage.missingMoodPoolRefs)")
        XCTAssertEqual(WordByWordCoverage.coveredMoodPoolRefs.count, 80)
        XCTAssertEqual(WordByWordCoverage.ratio, 1.0, accuracy: 0.0001)
        XCTAssertTrue(WordByWordCoverage.isComplete)
    }

    /// A gloss may only claim machine-checked Devanagari if its tokens rejoin to
    /// the shloka exactly. This runs over every entry, not a sample.
    func testEveryGlossRebuildsItsShloka() {
        // Editorial notes in brackets ("(or वियुक्तैस्तु)") are annotations, not
        // shloka text; they are excluded when the rebuild is compared.
        func normalize(_ text: String) -> String {
            var out = ""
            var depth = 0
            for c in text {
                if c == "(" || c == "（" { depth += 1; continue }
                if c == ")" || c == "）" { depth = max(0, depth - 1); continue }
                guard depth == 0 else { continue }
                if c.isWhitespace || c == "\u{0964}" || c == "\u{0965}" || c == "|" { continue }
                out.append(c)
            }
            return out
        }
        for gloss in WordByWordStore.shared.verses {
            let parts = gloss.chapterVerse.split(separator: ".")
            guard parts.count == 2, let chapter = Int(parts[0]), let verse = Int(parts[1]),
                  let shloka = GitaLibrary.verse(chapter: chapter, verse: verse) else {
                XCTFail("cannot resolve \(gloss.chapterVerse)"); continue
            }
            XCTAssertEqual(normalize(gloss.tokens.map(\.word).joined()),
                           normalize(shloka.sanskrit),
                           "\(gloss.id) tokens must rebuild the shloka")
        }
    }

    /// Devanagari rebuilding proves the letters; it does not prove the IAST. A
    /// chunk could pair the right Devanagari with the transliteration of a
    /// neighbouring word and still pass. So the IAST is rebuilt too, letter by
    /// letter, against the library's own transliteration — with the one
    /// editor's alternative reading the dataset documents removed.
    func testEveryGlossRebuildsItsTransliteration() {
        // Tools/gloss_build.py drops these editorial words; the library keeps
        // them. Keys are chapterVerse, values the note's transliterated words.
        let editorial: [String: [String]] = ["2.64": ["orviyuktaistu"]]

        func letters(_ text: String) -> String {
            var out = ""
            var depth = 0
            for scalar in text.unicodeScalars {
                if scalar == "(" || scalar == "（" { depth += 1; continue }
                if scalar == ")" || scalar == "）" { depth = max(0, depth - 1); continue }
                guard depth == 0 else { continue }
                let category = scalar.properties.generalCategory
                guard category == .uppercaseLetter || category == .lowercaseLetter
                        || category == .titlecaseLetter || category == .modifierLetter
                        || category == .otherLetter || category == .nonspacingMark
                        || category == .spacingMark else { continue }
                out.append(Character(scalar))
            }
            return out.lowercased()
        }

        for gloss in WordByWordStore.shared.verses {
            let parts = gloss.chapterVerse.split(separator: ".")
            guard parts.count == 2, let chapter = Int(parts[0]), let verse = Int(parts[1]),
                  let shloka = GitaLibrary.verse(chapter: chapter, verse: verse) else {
                XCTFail("cannot resolve \(gloss.chapterVerse)"); continue
            }
            var printed = shloka.transliteration
            for note in editorial[gloss.chapterVerse] ?? [] {
                printed = printed.replacingOccurrences(of: note, with: "")
            }
            XCTAssertEqual(letters(gloss.tokens.map(\.iast).joined(separator: " ")),
                           letters(printed),
                           "\(gloss.id) transliteration must rebuild the library's")
        }
    }

    /// No token may be a reshuffled reading: each printed chunk must sit in the
    /// shloka, in order, exactly as the gloss spells it. This is what rules out
    /// an invented sandhi split hidden inside a chunk.
    func testEveryMoodPoolTokenIsPrintedInOrder() {
        XCTAssertEqual(WordByWordCoverage.moodPoolRefs.count, 80)
        for ref in WordByWordCoverage.moodPoolRefs {
            guard let gloss = WordByWordStore.shared.verse(for: ref) else {
                XCTFail("\(ref) has no gloss"); continue
            }
            let parts = gloss.chapterVerse.split(separator: ".")
            guard parts.count == 2, let chapter = Int(parts[0]), let verse = Int(parts[1]),
                  let shloka = GitaLibrary.verse(chapter: chapter, verse: verse) else {
                XCTFail("cannot resolve \(ref)"); continue
            }
            let printed = shloka.sanskrit.split(whereSeparator: \.isWhitespace).map(String.init)
            var cursor = 0
            for token in gloss.tokens {
                guard let index = printed[cursor...].firstIndex(of: token.word) else {
                    XCTFail("\(ref): '\(token.word)' is not printed at or after chunk \(cursor)")
                    break
                }
                cursor = index + 1
            }
        }
    }

    /// Every gloss must point at a verse the app actually ships — a gloss for a
    /// verse that is not in the library would be a dangling claim.
    func testEveryGlossResolvesToALibraryVerse() {
        for gloss in WordByWordStore.shared.verses {
            let parts = gloss.chapterVerse.split(separator: ".")
            XCTAssertEqual(parts.count, 2, "\(gloss.id) is not a chapter.verse ref")
            guard parts.count == 2, let chapter = Int(parts[0]), let verse = Int(parts[1]) else { continue }
            XCTAssertNotNil(GitaLibrary.verse(chapter: chapter, verse: verse),
                            "\(gloss.chapterVerse) is not in the library")
            XCTAssertEqual(gloss.id, "bg_\(chapter)_\(verse)")
            XCTAssertEqual(gloss.ref, "Chapter \(chapter) · Verse \(verse)")
        }
    }

    /// Every mood-pool ref the reader can reach must resolve to a real verse,
    /// and to the gloss that is supposed to cover it.
    func testEveryMoodPoolRefResolves() {
        for ref in WordByWordCoverage.moodPoolRefs {
            let numbers = ref.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }
            XCTAssertEqual(numbers.count, 2, "unparsable ref \(ref)")
            guard numbers.count == 2 else { continue }
            XCTAssertNotNil(GitaLibrary.verse(chapter: numbers[0], verse: numbers[1]),
                            "\(ref) is offered by the mood picker but missing from the library")
            XCTAssertNotNil(WordByWordStore.shared.verse(for: ref), "\(ref) has no gloss")
        }
    }

    /// A chunk whose transliteration spans words is a phrase, and says so: the
    /// chip is wider and the reader is told it covers a chunk, not a word.
    func testChunksAreDeclaredAsPhrases() {
        var phrases = 0
        for gloss in WordByWordStore.shared.verses {
            for token in gloss.tokens where token.iast.contains(" ") {
                XCTAssertTrue(token.isPhrase,
                              "\(gloss.id): '\(token.word)' spans words but is not marked a phrase")
                phrases += 1
            }
        }
        XCTAssertGreaterThan(phrases, 20, "the chunk format must actually be in use")
    }

    /// No empty field, no duplicate id or verse, no malformed token.
    func testDatasetIsClean() {
        let verses = WordByWordStore.shared.verses
        XCTAssertEqual(verses.count, Set(verses.map(\.id)).count, "duplicate verse id")
        XCTAssertEqual(verses.count, Set(verses.map(\.chapterVerse)).count, "duplicate chapterVerse")

        for verse in verses {
            XCTAssertFalse(verse.tokens.isEmpty, "\(verse.id) has no tokens")
            for token in verse.tokens {
                XCTAssertFalse(token.word.isEmpty, "\(verse.id): empty word")
                XCTAssertFalse(token.iast.isEmpty, "\(verse.id): empty iast")
                XCTAssertFalse(token.meaning.isEmpty, "\(verse.id): empty meaning")
                XCTAssertFalse(token.hindi?.isEmpty ?? true, "\(verse.id): empty hindi")
                XCTAssertFalse(token.word.contains(" "),
                               "\(verse.id): '\(token.word)' contains a space — chunks are split on it")
            }
        }
    }

    /// Hindi is a real translation, not the English string copied across.
    func testHindiAndEnglishRenderInTheReadersLanguage() {
        let verses = WordByWordStore.shared.verses
        var differs = 0
        for verse in verses {
            for token in verse.tokens {
                XCTAssertEqual(token.meaning(in: .english), token.meaning)
                XCTAssertEqual(token.meaning(in: .hindi), token.hindi)
                if token.meaning(in: .hindi) != token.meaning { differs += 1 }
            }
        }
        XCTAssertEqual(differs, verses.reduce(0) { $0 + $1.tokens.count },
                       "every gloss needs its own Hindi wording")
    }

    /// Chapter 3 is complete, verse by verse: every one of the 43 verses is in
    /// the dataset, verified against its own shloka, and glossed in both
    /// languages. A chapter is not "done" because the count looks right — each
    /// verse has to be present, and the corpus-wide rebuild test then proves its
    /// tokens are the shloka's own.
    func testChapterThreeIsFullyGlossed() {
        var found: [Int: WordByWordVerse] = [:]
        for verse in WordByWordStore.shared.verses where verse.chapterVerse.hasPrefix("3.") {
            let number = Int(verse.chapterVerse.split(separator: ".")[1])
            XCTAssertNotNil(number, "unparsable chapter-3 ref \(verse.chapterVerse)")
            if let number { found[number] = verse }
        }
        for verse in 1...43 {
            guard let gloss = found[verse] else {
                XCTFail("Chapter 3 · Verse \(verse) has no gloss"); continue
            }
            XCTAssertTrue(gloss.isShlokaVerified, "\(gloss.id) is not shloka-verified")
            XCTAssertGreaterThanOrEqual(gloss.tokens.count, 5, "\(gloss.id) is suspiciously thin")
            for token in gloss.tokens {
                XCTAssertFalse(token.meaning(in: .english).isEmpty, "\(gloss.id): empty English")
                XCTAssertFalse(token.meaning(in: .hindi).isEmpty, "\(gloss.id): empty Hindi")
            }
        }
        XCTAssertEqual(found.count, 43, "chapter 3 has exactly 43 verses")
        XCTAssertEqual(found.values.reduce(0) { $0 + $1.tokens.count }, 382,
                       "chapter-3 chunk total is derived from the 43 shlokas; a change means the " +
                       "printed text moved, not that the gloss should be re-counted by hand")
    }

    /// Chapter 4 is complete the same way chapter 3 is: every one of its 42
    /// verses is present, verified against its own shloka and glossed in both
    /// languages, and their printed chunks add up to the 377 the chapter
    /// actually contains.
    func testChapterFourIsFullyGlossed() {
        var found: [Int: WordByWordVerse] = [:]
        for verse in WordByWordStore.shared.verses where verse.chapterVerse.hasPrefix("4.") {
            let number = Int(verse.chapterVerse.split(separator: ".")[1])
            XCTAssertNotNil(number, "unparsable chapter-4 ref \(verse.chapterVerse)")
            if let number { found[number] = verse }
        }
        for verse in 1...42 {
            guard let gloss = found[verse] else {
                XCTFail("Chapter 4 · Verse \(verse) has no gloss"); continue
            }
            XCTAssertTrue(gloss.isShlokaVerified, "\(gloss.id) is not shloka-verified")
            XCTAssertGreaterThanOrEqual(gloss.tokens.count, 5, "\(gloss.id) is suspiciously thin")
            for token in gloss.tokens {
                XCTAssertFalse(token.meaning(in: .english).isEmpty, "\(gloss.id): empty English")
                XCTAssertFalse(token.meaning(in: .hindi).isEmpty, "\(gloss.id): empty Hindi")
            }
        }
        XCTAssertEqual(found.count, 42, "chapter 4 has exactly 42 verses")
        XCTAssertEqual(found.values.reduce(0) { $0 + $1.tokens.count }, 377,
                       "chapter-4 chunk total is derived from the 42 shlokas")
        XCTAssertEqual(found.values.reduce(0) { total, verse in
            total + verse.tokens.filter(\.isPhrase).count
        }, 17, "chapter 4 prints 17 sandhi-welded phrase chunks")
    }

    /// Chapter 5 is complete on the same terms as 3 and 4: all 29 verses
    /// present, verified, glossed in both languages, and their printed chunks
    /// adding up to the 260 the chapter contains.
    func testChapterFiveIsFullyGlossed() {
        var found: [Int: WordByWordVerse] = [:]
        for verse in WordByWordStore.shared.verses where verse.chapterVerse.hasPrefix("5.") {
            let number = Int(verse.chapterVerse.split(separator: ".")[1])
            XCTAssertNotNil(number, "unparsable chapter-5 ref \(verse.chapterVerse)")
            if let number { found[number] = verse }
        }
        for verse in 1...29 {
            guard let gloss = found[verse] else {
                XCTFail("Chapter 5 · Verse \(verse) has no gloss"); continue
            }
            XCTAssertTrue(gloss.isShlokaVerified, "\(gloss.id) is not shloka-verified")
            // 5.17 prints as three long sandhi lines; every other verse has more.
            XCTAssertGreaterThanOrEqual(gloss.tokens.count, 3, "\(gloss.id) is suspiciously thin")
            for token in gloss.tokens {
                XCTAssertFalse(token.meaning(in: .english).isEmpty, "\(gloss.id): empty English")
                XCTAssertFalse(token.meaning(in: .hindi).isEmpty, "\(gloss.id): empty Hindi")
            }
        }
        XCTAssertEqual(found.count, 29, "chapter 5 has exactly 29 verses")
        XCTAssertEqual(found.values.reduce(0) { $0 + $1.tokens.count }, 260,
                       "chapter-5 chunk total is derived from the 29 shlokas")
        XCTAssertEqual(found.values.reduce(0) { total, verse in
            total + verse.tokens.filter(\.isPhrase).count
        }, 2, "chapter 5 prints two multi-word chunks (5.17's welded compounds)")
    }

    /// Chapter 6 is complete on the same terms as chapters 3-5: all 47 verses
    /// present, verified, glossed in both languages, and their printed chunks
    /// adding up to the 420 the chapter contains.
    func testChapterSixIsFullyGlossed() {
        var found: [Int: WordByWordVerse] = [:]
        for verse in WordByWordStore.shared.verses where verse.chapterVerse.hasPrefix("6.") {
            let number = Int(verse.chapterVerse.split(separator: ".")[1])
            XCTAssertNotNil(number, "unparsable chapter-6 ref \(verse.chapterVerse)")
            if let number { found[number] = verse }
        }
        for verse in 1...47 {
            guard let gloss = found[verse] else {
                XCTFail("Chapter 6 · Verse \(verse) has no gloss"); continue
            }
            XCTAssertTrue(gloss.isShlokaVerified, "\(gloss.id) is not shloka-verified")
            XCTAssertGreaterThanOrEqual(gloss.tokens.count, 4, "\(gloss.id) is suspiciously thin")
            for token in gloss.tokens {
                XCTAssertFalse(token.meaning(in: .english).isEmpty, "\(gloss.id): empty English")
                XCTAssertFalse(token.meaning(in: .hindi).isEmpty, "\(gloss.id): empty Hindi")
            }
        }
        XCTAssertEqual(found.count, 47, "chapter 6 has exactly 47 verses")
        XCTAssertEqual(found.values.reduce(0) { $0 + $1.tokens.count }, 420,
                       "chapter-6 chunk total is derived from the 47 shlokas")
        XCTAssertEqual(found.values.reduce(0) { total, verse in
            total + verse.tokens.filter(\.isPhrase).count
        }, 11, "chapter 6 prints 11 multi-word chunks")
    }

    /// Chapter 7 is complete on the same terms as chapters 3-6: all 30 verses
    /// present, verified, glossed in both languages, and their printed chunks
    /// adding up to the 292 the chapter contains.
    func testChapterSevenIsFullyGlossed() {
        var found: [Int: WordByWordVerse] = [:]
        for verse in WordByWordStore.shared.verses where verse.chapterVerse.hasPrefix("7.") {
            let number = Int(verse.chapterVerse.split(separator: ".")[1])
            XCTAssertNotNil(number, "unparsable chapter-7 ref \(verse.chapterVerse)")
            if let number { found[number] = verse }
        }
        for verse in 1...30 {
            guard let gloss = found[verse] else {
                XCTFail("Chapter 7 · Verse \(verse) has no gloss"); continue
            }
            XCTAssertTrue(gloss.isShlokaVerified, "\(gloss.id) is not shloka-verified")
            XCTAssertGreaterThanOrEqual(gloss.tokens.count, 5, "\(gloss.id) is suspiciously thin")
            for token in gloss.tokens {
                XCTAssertFalse(token.meaning(in: .english).isEmpty, "\(gloss.id): empty English")
                XCTAssertFalse(token.meaning(in: .hindi).isEmpty, "\(gloss.id): empty Hindi")
            }
        }
        XCTAssertEqual(found.count, 30, "chapter 7 has exactly 30 verses")
        XCTAssertEqual(found.values.reduce(0) { $0 + $1.tokens.count }, 292,
                       "chapter-7 chunk total is derived from the 30 shlokas")
        XCTAssertEqual(found.values.reduce(0) { total, verse in
            total + verse.tokens.filter(\.isPhrase).count
        }, 10, "chapter 7 prints 10 multi-word chunks")
    }

    /// Chapter 8 is complete on the same terms as chapters 3-7: all 28 verses
    /// present, verified, glossed in both languages, and their printed chunks
    /// adding up to the 275 the chapter contains.
    func testChapterEightIsFullyGlossed() {
        var found: [Int: WordByWordVerse] = [:]
        for verse in WordByWordStore.shared.verses where verse.chapterVerse.hasPrefix("8.") {
            let number = Int(verse.chapterVerse.split(separator: ".")[1])
            XCTAssertNotNil(number, "unparsable chapter-8 ref \(verse.chapterVerse)")
            if let number { found[number] = verse }
        }
        for verse in 1...28 {
            guard let gloss = found[verse] else {
                XCTFail("Chapter 8 · Verse \(verse) has no gloss"); continue
            }
            XCTAssertTrue(gloss.isShlokaVerified, "\(gloss.id) is not shloka-verified")
            XCTAssertGreaterThanOrEqual(gloss.tokens.count, 5, "\(gloss.id) is suspiciously thin")
            for token in gloss.tokens {
                XCTAssertFalse(token.meaning(in: .english).isEmpty, "\(gloss.id): empty English")
                XCTAssertFalse(token.meaning(in: .hindi).isEmpty, "\(gloss.id): empty Hindi")
            }
        }
        XCTAssertEqual(found.count, 28, "chapter 8 has exactly 28 verses")
        XCTAssertEqual(found.values.reduce(0) { $0 + $1.tokens.count }, 275,
                       "chapter-8 chunk total is derived from the 28 shlokas")
        XCTAssertEqual(found.values.reduce(0) { total, verse in
            total + verse.tokens.filter(\.isPhrase).count
        }, 11, "chapter 8 prints 11 multi-word chunks")
    }

    func testChapterNineIsFullyGlossed() {
        var found: [Int: WordByWordVerse] = [:]
        for verse in WordByWordStore.shared.verses where verse.chapterVerse.hasPrefix("9.") {
            let number = Int(verse.chapterVerse.split(separator: ".")[1])
            XCTAssertNotNil(number, "unparsable chapter-9 ref \(verse.chapterVerse)")
            if let number { found[number] = verse }
        }
        for verse in 1...34 {
            guard let gloss = found[verse] else {
                XCTFail("Chapter 9 · Verse \(verse) has no gloss"); continue
            }
            XCTAssertTrue(gloss.isShlokaVerified, "\(gloss.id) is not shloka-verified")
            XCTAssertGreaterThanOrEqual(gloss.tokens.count, 5, "\(gloss.id) is suspiciously thin")
            for token in gloss.tokens {
                XCTAssertFalse(token.meaning(in: .english).isEmpty, "\(gloss.id): empty English")
                XCTAssertFalse(token.meaning(in: .hindi).isEmpty, "\(gloss.id): empty Hindi")
            }
        }
        XCTAssertEqual(found.count, 34, "chapter 9 has exactly 34 verses")
        XCTAssertEqual(found.values.reduce(0) { $0 + $1.tokens.count }, 329,
                       "chapter-9 chunk total is derived from the 34 shlokas")
        XCTAssertEqual(found.values.reduce(0) { total, verse in
            total + verse.tokens.filter(\.isPhrase).count
        }, 9, "chapter 9 prints 9 multi-word chunks")
    }

    /// A missing Hindi gloss falls back to English instead of a blank chip.
    func testMissingHindiFallsBackToEnglish() {
        let token = WordByWordToken(word: "न", iast: "na", meaning: "not", hindi: nil, phrase: nil)
        XCTAssertEqual(token.meaning(in: .hindi), "not")
        let blank = WordByWordToken(word: "न", iast: "na", meaning: "not", hindi: "", phrase: nil)
        XCTAssertEqual(blank.meaning(in: .hindi), "not")
        let both = WordByWordToken(word: "न", iast: "na", meaning: "not", hindi: "नहीं", phrase: nil)
        XCTAssertEqual(both.meaning(in: .hindi), "नहीं")
        XCTAssertEqual(both.meaning(in: .english), "not")
    }

    /// The editorial alternative reading in 2.64 is not glossed as a word.
    func testEditorialReadingIsNotGlossed() {
        let verse = WordByWordStore.shared.verse(for: "Chapter 2 · Verse 64")
        XCTAssertNotNil(verse)
        XCTAssertFalse(verse?.tokens.contains { $0.word.contains("(") || $0.word.contains(")") } ?? true)
        XCTAssertFalse(verse?.tokens.contains { $0.iast.contains("orviyukta") } ?? true)
        XCTAssertEqual(verse?.tokens.count, 4)
    }

    /// A four-chunk floor holds across the shipped corpus. A shorter "gloss"
    /// would mean the split silently dropped words from the shloka, which is
    /// the one failure the rebuild test cannot see on its own: if the generator
    /// lost chunks it would lose them from both sides.
    ///
    /// One verse is exempt because the source itself is that short: 5.17 prints
    /// as three long sandhi lines (`तद्बुद्धयस्तदात्मानस्तन्निष्ठास्तत्परायणाः`,
    /// `गच्छन्त्यपुनरावृत्तिं`, `ज्ञाननिर्धूतकल्मषाः`). The exemption is by name,
    /// not a lower global floor, so every other verse keeps the four-chunk
    /// guarantee, and 5.17's three chunks are still proven to rebuild its
    /// shloka by `testEveryGlossRebuildsItsShloka`.
    func testNoGlossIsDegenerate() {
        for gloss in WordByWordStore.shared.verses {
            if gloss.chapterVerse == "5.17" { continue }
            XCTAssertGreaterThanOrEqual(gloss.tokens.count, 4,
                                        "\(gloss.id) glosses only \(gloss.tokens.count) chunk(s)")
            XCTAssertLessThanOrEqual(gloss.tokens.count, 40,
                                     "\(gloss.id) has implausibly many chunks")
            XCTAssertGreaterThanOrEqual(gloss.tokens.map(\.iast).joined(separator: " ").split(separator: " ").count,
                                        gloss.tokens.count,
                                        "\(gloss.id): every chunk needs its own transliteration")
        }
    }

    /// A verse outside the corpus is still honestly empty — never fabricated.
    /// Chapter 6 used to be the unglossed example; it is complete now, so the
    /// gap this checks is the next chapter the corpus has not reached.
    func testUnseededVerseReturnsNil() {
        XCTAssertNil(WordByWordStore.shared.verse(id: "bg_10_1"))
        XCTAssertNil(WordByWordStore.shared.verse(for: "Chapter 10 · Verse 1"))
        XCTAssertNil(WordByWordStore.shared.verse(for: "Chapter 16 · Verse 2"))
    }

    /// Verses that used to be unglossed are now covered.
    func testFormerlyMissingVersesAreGlossed() {
        for ref in ["Chapter 5 · Verse 29", "Chapter 2 · Verse 47", "Chapter 6 · Verse 6", "Chapter 7 · Verse 1", "Chapter 8 · Verse 1", "Chapter 9 · Verse 1"] {
            XCTAssertNotNil(WordByWordStore.shared.verse(for: ref), "\(ref) should be glossed now")
        }
    }

    /// Coverage is measured, not claimed: the three sets must agree.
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

    /// Known chunk counts guard against silent drift in the generated data.
    func testKnownTokenCounts() {
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_2_47")?.tokens.count, 8)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_9_27")?.tokens.count, 9)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_18_66")?.tokens.count, 10)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_2_20")?.tokens.count, 19)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_3_1")?.tokens.count, 12)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_3_43")?.tokens.count, 10)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_4_1")?.tokens.count, 8)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_4_42")?.tokens.count, 7)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_5_1")?.tokens.count, 13)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_5_17")?.tokens.count, 3)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_6_1")?.tokens.count, 15)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_6_47")?.tokens.count, 10)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_7_1")?.tokens.count, 11)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_7_30")?.tokens.count, 11)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_8_1")?.tokens.count, 14)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_8_28")?.tokens.count, 14)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_9_1")?.tokens.count, 10)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_9_29")?.tokens.count, 16)
        XCTAssertEqual(WordByWordStore.shared.verse(id: "bg_9_34")?.tokens.count, 9)
    }

    // MARK: - Corpus integrity beyond the happy path

    /// The phrase flag is a claim about the chunk, so it has to be true in both
    /// directions: a chunk spanning words is a phrase, and nothing else is.
    func testPhraseFlagIsExact() {
        var phrases = 0
        for gloss in WordByWordStore.shared.verses {
            for token in gloss.tokens {
                let spansWords = token.iast.contains(" ")
                XCTAssertEqual(token.isPhrase, spansWords,
                               "\(gloss.id): '\(token.word)' / '\(token.iast)' has phrase=\(token.isPhrase)")
                if token.isPhrase {
                    phrases += 1
                    XCTAssertGreaterThan(token.iast.split(separator: " ").count, 1)
                    XCTAssertFalse(token.meaning.isEmpty)
                    XCTAssertFalse((token.hindi ?? "").isEmpty)
                }
            }
        }
        XCTAssertEqual(phrases, 109,
                       "10 chapter-1 + 25 chapter-2 + 10 chapter-3 + 17 chapter-4 + 2 chapter-5 + 11 chapter-6 + " +
                       "10 chapter-7 + 11 chapter-8 + 9 chapter-9 + 4 other-verse phrase chunks; the count is recounted from the " +
                       "regenerated dataset whenever chapters are glossed, and every phrase is re-verified against its shloka")
    }

    /// Every word token is Devanagari — a Latin-script or punctuation token would
    /// mean the split invented a boundary that the shloka does not print.
    func testWordTokensAreDevanagariAndClean() {
        let devanagari = CharacterSet(charactersIn: "\u{0900}"..."\u{097F}")
        for gloss in WordByWordStore.shared.verses {
            for token in gloss.tokens {
                XCTAssertTrue(token.word.unicodeScalars.allSatisfy(devanagari.contains),
                              "\(gloss.id): '\(token.word)' is not pure Devanagari")
                XCTAssertEqual(token.word, token.word.trimmingCharacters(in: .whitespacesAndNewlines))
                XCTAssertFalse(token.word.contains("  "), "\(gloss.id): doubled space in a token")
                XCTAssertEqual(token.iast, token.iast.trimmingCharacters(in: .whitespaces))
                XCTAssertFalse(token.iast.contains("  "), "\(gloss.id): doubled space in IAST")
                XCTAssertNotEqual(token.meaning, token.word, "\(gloss.id): meaning is the Devanagari")
                XCTAssertNotEqual(token.meaning, token.iast, "\(gloss.id): meaning is the IAST")
            }
        }
    }

    /// The deliverable is all 80 references, in both languages, readable — not a
    /// sample. Hindi must be Devanagari, not a transliteration of English.
    func testEveryMoodPoolVerseReadsInBothLanguages() {
        let devanagari = CharacterSet(charactersIn: "\u{0900}"..."\u{097F}")
        XCTAssertEqual(WordByWordCoverage.moodPoolRefs.count, 80)
        for ref in WordByWordCoverage.moodPoolRefs {
            guard let gloss = WordByWordStore.shared.verse(for: ref) else {
                XCTFail("\(ref) has no gloss"); continue
            }
            XCTAssertTrue(gloss.isShlokaVerified, "\(ref) is not shloka-verified")
            XCTAssertFalse(gloss.tokens.isEmpty, "\(ref) has no tokens")
            XCTAssertEqual(gloss.tokens.map(\.word).joined().filter { !$0.isWhitespace }.count,
                           gloss.tokens.map(\.word).joined().count,
                           "\(ref) tokens contain whitespace")
            for token in gloss.tokens {
                XCTAssertFalse(token.meaning(in: .english).isEmpty, "\(ref): empty English")
                let hindi = token.meaning(in: .hindi)
                XCTAssertFalse(hindi.isEmpty, "\(ref): empty Hindi")
                XCTAssertTrue(hindi.unicodeScalars.contains(where: devanagari.contains),
                              "\(ref): Hindi gloss '\(hindi)' is not Devanagari")
            }
        }
    }

    // MARK: - Chip, meaning and accessibility presentation

    /// A chip says, visibly and out loud, whether it is one word or a chunk the
    /// shloka prints as several. Asserted over the whole corpus, so no verse's
    /// chips can drift from the data.
    func testWordAndPhraseChipsAreDistinguishable() {
        var phrases = 0
        for gloss in WordByWordStore.shared.verses {
            for (index, token) in gloss.tokens.enumerated() {
                let chip = WordByWordChipPresentation(token: token, index: index,
                                                      language: .english, isHidden: false)
                XCTAssertEqual(chip.isPhrase, token.isPhrase, "\(gloss.id)#\(index): kind disagrees with the data")
                XCTAssertEqual(chip.wordCount, token.iast.split(separator: " ").count,
                               "\(gloss.id)#\(index): word count disagrees with the IAST")
                XCTAssertFalse(chip.word.isEmpty)
                XCTAssertFalse(chip.iast.isEmpty)
                XCTAssertFalse(chip.meaning.isEmpty)
                if token.isPhrase {
                    phrases += 1
                    XCTAssertGreaterThan(chip.wordCount, 1)
                    XCTAssertFalse(chip.badge.isEmpty, "\(gloss.id)#\(index): a phrase must carry a visible tag")
                    XCTAssertTrue(chip.badge.contains("\(chip.wordCount)"),
                                  "\(gloss.id)#\(index): the tag states how many words it covers")
                    XCTAssertTrue(chip.accessibilityLabel.contains("phrase"),
                                  "\(gloss.id)#\(index): VoiceOver must hear the phrase")
                } else {
                    XCTAssertEqual(chip.wordCount, 1)
                    XCTAssertTrue(chip.badge.isEmpty, "\(gloss.id)#\(index): a single word must not wear a phrase tag")
                    XCTAssertFalse(chip.accessibilityLabel.contains("phrase"),
                                   "\(gloss.id)#\(index): a single word is not a phrase")
                }
            }
        }
        XCTAssertEqual(phrases, 109, "the corpus prints 109 multi-word chunks")
    }

    /// VoiceOver gets the chunk, its transliteration, its kind and its gloss;
    /// in study mode it is told the meaning is hidden, not read the answer.
    func testChipAccessibilityLabelsAndValues() {
        guard let gloss = WordByWordStore.shared.verse(id: "bg_9_23"),
              let phraseIndex = gloss.tokens.firstIndex(where: { $0.isPhrase }) else {
            return XCTFail("bg_9_23 must carry a phrase chunk")
        }
        let token = gloss.tokens[phraseIndex]
        let shown = WordByWordChipPresentation(token: token, index: phraseIndex,
                                               language: .english, isHidden: false)
        XCTAssertTrue(shown.accessibilityLabel.hasPrefix("\(token.word), \(token.iast)"),
                      "the label starts with what the chip prints")
        XCTAssertEqual(shown.accessibilityValue, token.meaning)
        XCTAssertTrue(shown.accessibilityHint.contains("gloss"))

        let hidden = WordByWordChipPresentation(token: token, index: phraseIndex,
                                                language: .english, isHidden: true)
        XCTAssertEqual(hidden.accessibilityValue, "meaning hidden")
        XCTAssertEqual(hidden.accessibilityValue.contains(token.meaning), false,
                       "a hidden meaning must not leak through the value")
        XCTAssertTrue(hidden.accessibilityHint.contains("reveal"))

        let hindiHidden = WordByWordChipPresentation(token: token, index: phraseIndex,
                                                     language: .hindi, isHidden: true)
        XCTAssertEqual(hindiHidden.accessibilityValue, "अर्थ छुपा है")
        XCTAssertTrue(hindiHidden.badge.contains("पद"))
    }

    /// The chip's gloss follows the reader's language, Hindi renders in
    /// Devanagari, and a long meaning is carried whole rather than truncated in
    /// the model (the chip wraps it instead).
    func testChipRendersHindiAndEnglish() {
        let devanagari = CharacterSet(charactersIn: "\u{0900}"..."\u{097F}")
        var longest = ""
        for gloss in WordByWordStore.shared.verses {
            for (index, token) in gloss.tokens.enumerated() {
                let en = WordByWordChipPresentation(token: token, index: index,
                                                    language: .english, isHidden: false)
                let hi = WordByWordChipPresentation(token: token, index: index,
                                                    language: .hindi, isHidden: false)
                XCTAssertEqual(en.meaning, token.meaning)
                XCTAssertEqual(hi.meaning, token.meaning(in: .hindi))
                XCTAssertTrue(hi.meaning.unicodeScalars.contains(where: devanagari.contains),
                              "\(gloss.id)#\(index): Hindi is not Devanagari")
                XCTAssertEqual(hi.badge.isEmpty, en.badge.isEmpty,
                               "\(gloss.id)#\(index): the tag must not depend on the language")
                if en.meaning.count > longest.count { longest = en.meaning }
            }
        }
        XCTAssertGreaterThan(longest.count, 40, "the corpus contains long glosses the chip must wrap")
        XCTAssertTrue(WordByWordStore.shared.verses.contains { gloss in
            gloss.tokens.contains { $0.meaning == longest }
        }, "the longest gloss survives into the chip unchanged")
    }

    /// Both languages are presented for comparison, and a missing Hindi gloss
    /// closes its row instead of printing an empty one.
    func testBilingualMeaningRowsHaveNoOrphans() {
        for gloss in WordByWordStore.shared.verses {
            guard let focus = WordByWordFocusPresentation(verse: gloss, index: 0, language: .english) else {
                return XCTFail("\(gloss.id) has no first chunk")
            }
            XCTAssertFalse(focus.english.isEmpty, "\(gloss.id): empty English row")
            XCTAssertTrue(focus.showsHindiRow, "\(gloss.id): the dataset carries Hindi, so its row must show")
            XCTAssertFalse(focus.hindi?.isEmpty ?? true, "\(gloss.id): empty Hindi row")
            XCTAssertEqual(focus.counter, "1 / \(gloss.tokens.count)")
            XCTAssertEqual(focus.englishLabel, "English")
        }

        let noHindi = WordByWordToken(word: "न", iast: "na", meaning: "not", hindi: "", phrase: nil)
        let verse = WordByWordVerse(id: "bg_99_1", chapterVerse: "99.1", tokens: [noHindi], shlokaVerified: true)
        let focus = WordByWordFocusPresentation(verse: verse, index: 0, language: .hindi)
        XCTAssertNotNil(focus)
        XCTAssertFalse(focus?.showsHindiRow ?? true, "an empty Hindi gloss must not print an empty row")
        XCTAssertEqual(focus?.english, "not", "English still shows when Hindi is missing")
        XCTAssertNil(WordByWordFocusPresentation(verse: verse, index: 4, language: .english))
        XCTAssertNil(WordByWordFocusPresentation(verse: verse, index: nil, language: .english))
    }

    /// Stepping walks every chunk in order and stops at both ends.
    func testSteppingWalksEveryChunkAndStops() {
        let total = 10
        var visited: [Int] = []
        var stepper = WordByWordStepper(total: total, current: nil)
        XCTAssertEqual(stepper.counter, "0 / 10")
        XCTAssertNil(stepper.previous, "nothing to step back to before the first chunk")
        XCTAssertEqual(stepper.next, 0)
        var cursor = stepper.next
        while let index = cursor {
            visited.append(index)
            stepper = WordByWordStepper(total: total, current: index)
            cursor = stepper.next
        }
        XCTAssertEqual(visited, Array(0..<total))

        let last = WordByWordStepper(total: total, current: total - 1)
        XCTAssertFalse(last.hasNext)
        XCTAssertNil(last.next, "the controls stop at the end rather than wrapping")
        XCTAssertEqual(last.previous, total - 2)
        XCTAssertEqual(last.counter, "10 / 10")

        let empty = WordByWordStepper(total: 0, current: nil)
        XCTAssertNil(empty.next)
        XCTAssertNil(empty.previous)
    }

    /// Chips degrade to one full-width column at accessibility text sizes — the
    /// documented, non-clipping alternative — and wrap otherwise.
    func testChipLayoutDegradesAtAccessibilitySizes() {
        XCTAssertEqual(WordByWordChipsLayout.forTextSize(isAccessibilitySize: false), .wrap)
        for size in [DynamicTypeSize.accessibility1, .accessibility2, .accessibility3, .accessibility4, .accessibility5] {
            XCTAssertTrue(size.isAccessibilitySize, "\(size) is an accessibility size")
            XCTAssertEqual(WordByWordChipsLayout.forTextSize(isAccessibilitySize: size.isAccessibilitySize),
                           .singleColumn, "\(size) must give a chunk the full width")
        }
        for size in [DynamicTypeSize.xSmall, .small, .medium, .large, .xLarge, .xxLarge, .xxxLarge] {
            XCTAssertFalse(size.isAccessibilitySize, "\(size) is not an accessibility size")
            XCTAssertEqual(WordByWordChipsLayout.forTextSize(isAccessibilitySize: size.isAccessibilitySize),
                           .wrap, "\(size) keeps the multi-column wrap")
        }
    }

    /// Basic learning is free: the gloss, both meanings and stepping through the
    /// chunks never depend on Pro. Study mode is the only gated part.
    func testLearningInteractionIsFree() {
        XCTAssertTrue(WordByWordAccess.canReadGloss(isPro: false))
        XCTAssertTrue(WordByWordAccess.canFocusChunk(isPro: false))
        XCTAssertTrue(WordByWordAccess.canStepChunks(isPro: false))
        XCTAssertFalse(WordByWordAccess.canStudy(isPro: false))
        XCTAssertTrue(WordByWordAccess.canStudy(isPro: true))
    }
}
