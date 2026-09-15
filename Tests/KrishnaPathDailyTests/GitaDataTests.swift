import XCTest
@testable import KrishnaPathDaily

/// All 12 moods must have usable, unique, well-formed verse pools.
@MainActor
final class GitaDataTests: XCTestCase {

    private let expectedMoods = ["Sad", "Angry", "Worried", "Tired", "Lost",
                                 "Peaceful", "Grateful", "Focus",
                                 "Lonely", "Hopeful", "Overwhelmed", "Excited"]

    // MARK: Mood pools

    func testEveryMoodHasVerses() {
        for mood in expectedMoods {
            let pool = gitaVersesByMood[mood]
            XCTAssertNotNil(pool, "\(mood) has no verse pool")
            XCTAssertGreaterThanOrEqual(pool?.count ?? 0, 3, "\(mood) needs at least 3 verses")
        }
    }

    func testMoodPoolsAreExactlyTheTwelveShippedMoods() {
        XCTAssertEqual(Set(gitaVersesByMood.keys), Set(expectedMoods))
    }

    func testVersePoolReferencesAreUniqueGlobally() {
        let refs = allGitaVerses.map { $0.ref }
        XCTAssertEqual(refs.count, Set(refs).count, "duplicate verse refs in the mood pools")
    }

    func testEveryVerseHasContent() {
        for v in allGitaVerses {
            XCTAssertFalse(v.sanskrit.trimmingCharacters(in: .whitespaces).isEmpty, "\(v.ref): empty Sanskrit")
            XCTAssertFalse(v.english.trimmingCharacters(in: .whitespaces).isEmpty, "\(v.ref): empty English")
            XCTAssertFalse(v.hindi.trimmingCharacters(in: .whitespaces).isEmpty, "\(v.ref): empty Hindi")
            XCTAssertTrue(v.ref.contains("Chapter"), "\(v.ref): ref should name its chapter")
        }
    }

    // MARK: Cycling (swipe left/right)

    func testVerseCyclingWrapsForward() {
        let first = allGitaVerses[0]
        let last = allGitaVerses[allGitaVerses.count - 1]
        XCTAssertEqual(GitaVerses.verse(after: first, offset: 1), allGitaVerses[1])
        XCTAssertEqual(GitaVerses.verse(after: last, offset: 1), first, "next from last verse should wrap to first")
    }

    func testVerseCyclingWrapsBackward() {
        let first = allGitaVerses[0]
        let last = allGitaVerses[allGitaVerses.count - 1]
        XCTAssertEqual(GitaVerses.verse(after: first, offset: -1), last, "previous from first verse should wrap to last")
        XCTAssertEqual(GitaVerses.verse(after: last, offset: -1), allGitaVerses[allGitaVerses.count - 2])
    }

    func testVerseOffsetZeroReturnsSameVerse() {
        let v = allGitaVerses[3]
        XCTAssertEqual(GitaVerses.verse(after: v, offset: 0), v)
    }

    func testUnknownVerseFallsBackToFirst() {
        let ghost = GitaVerse(sanskrit: "om", hindi: "om", english: "om", ref: "Chapter 0 · Verse 0")
        XCTAssertEqual(GitaVerses.verse(after: ghost, offset: 1), allGitaVerses[0])
    }

    // MARK: Search

    func testSearchFindsEnglishKeywords() {
        XCTAssertTrue(GitaVerses.search("duty").contains { $0.english.lowercased().contains("duty") })
    }

    func testSearchFindsByReference() {
        let results = GitaVerses.search("Chapter 2 · Verse 47")
        XCTAssertEqual(results.count, 1, "refs are unique — an exact ref finds exactly one verse")
        XCTAssertEqual(results.first?.ref, "Chapter 2 · Verse 47")
    }

    func testSearchEmptyQueryReturnsEmpty() {
        XCTAssertTrue(GitaVerses.search("").isEmpty)
        XCTAssertTrue(GitaVerses.search("   ").isEmpty)
    }

    // MARK: Verse of the day

    func testVerseOfTheDayIsDeterministicForSameDay() {
        let date = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 16, hour: 9))!
        XCTAssertEqual(verseOfTheDay(date), verseOfTheDay(date))
    }

    func testVerseOfTheDayIsValid() {
        let v = verseOfTheDay()
        XCTAssertTrue(allGitaVerses.contains(v))
    }

    // MARK: Gita library (701 verses, 18 chapters)

    func testLibraryCoversAllEighteenChapters() {
        for chapter in 1...18 {
            XCTAssertFalse(GitaLibrary.verses(chapter: chapter).isEmpty, "chapter \(chapter) empty")
        }
    }

    func testChapterInfoMatchesLibraryContent() {
        XCTAssertEqual(gitaChapterInfos.count, 18)
        for info in gitaChapterInfos {
            let verses = GitaLibrary.verses(chapter: info.number)
            XCTAssertEqual(verses.count, info.verseCount,
                           "chapter \(info.number): info says \(info.verseCount), library has \(verses.count)")
        }
    }

    func testLibraryLookupFindsKnownVerse() {
        XCTAssertNotNil(GitaLibrary.verse(chapter: 2, verse: 47))
        XCTAssertNil(GitaLibrary.verse(chapter: 19, verse: 1), "there is no chapter 19")
        XCTAssertNil(GitaLibrary.verse(chapter: 2, verse: 999))
    }

    func testLibrarySearchFindsTranslations() {
        XCTAssertFalse(GitaLibrary.search("duty").isEmpty)
        XCTAssertFalse(GitaLibrary.search("karma").isEmpty)
        XCTAssertTrue(GitaLibrary.search("zzz-no-such-word").isEmpty)
    }

    func testLibraryVersesHaveSanskritAndEnglish() {
        let sample = GitaLibrary.verses(chapter: 2)
        for v in sample {
            XCTAssertFalse(v.sanskrit.isEmpty)
            XCTAssertFalse(v.english.isEmpty)
            XCTAssertFalse(v.transliteration.isEmpty)
        }
    }
}
