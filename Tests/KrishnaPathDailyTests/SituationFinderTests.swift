import XCTest
@testable import KrishnaPathDaily

/// The situation index is a promise: every path leads to verses we actually
/// ship, and nothing in it invents scripture.
final class SituationFinderTests: XCTestCase {

    func testSituationIdsAreUniqueAndNonEmpty() {
        let ids = SituationFinder.all.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count, "duplicate situation id")
        XCTAssertFalse(ids.contains(where: \.isEmpty))
        XCTAssertGreaterThanOrEqual(SituationFinder.all.count, 12)
    }

    /// The important one: a reference that does not resolve would mean the screen
    /// silently shows fewer verses than it promises — or, worse, someone typed a
    /// verse number that does not exist.
    func testEveryReferenceResolvesToAShippedVerse() {
        for situation in SituationFinder.all {
            XCTAssertGreaterThanOrEqual(situation.refs.count, 2, situation.id)
            for ref in situation.refs {
                XCTAssertNotNil(GitaLibrary.verse(chapter: ref.chapter, verse: ref.verse),
                                "\(situation.id) points at \(ref.ref), which is not in the library")
            }
            XCTAssertEqual(SituationFinder.verses(for: situation).count, situation.refs.count,
                           "\(situation.id) loses verses when resolving")
        }
    }

    func testNoSituationRepeatsAVerse() {
        for situation in SituationFinder.all {
            XCTAssertEqual(Set(situation.refs).count, situation.refs.count, situation.id)
        }
    }

    func testBothLanguagesAreWritten() {
        for situation in SituationFinder.all {
            XCTAssertFalse(situation.titleEn.isEmpty, situation.id)
            XCTAssertFalse(situation.titleHi.isEmpty, situation.id)
            XCTAssertFalse(situation.promptEn.isEmpty, situation.id)
            XCTAssertFalse(situation.promptHi.isEmpty, situation.id)
            XCTAssertFalse(situation.noteEn.isEmpty, situation.id)
            XCTAssertFalse(situation.noteHi.isEmpty, situation.id)
            XCTAssertFalse(situation.stepEn.isEmpty, situation.id)
            XCTAssertFalse(situation.stepHi.isEmpty, situation.id)
            XCTAssertFalse(situation.icon.isEmpty, situation.id)
        }
    }

    func testLookupAndSearch() {
        XCTAssertNotNil(SituationFinder.situation(id: "anger"))
        XCTAssertNil(SituationFinder.situation(id: "not-a-situation"))

        XCTAssertEqual(SituationFinder.matching("").count, SituationFinder.all.count)
        XCTAssertTrue(SituationFinder.matching("anger").contains { $0.id == "anger" })
        XCTAssertTrue(SituationFinder.matching("क्रोध").contains { $0.id == "anger" })
        XCTAssertTrue(SituationFinder.matching("zzzzz").isEmpty)
    }

    /// The screen labels our framing; a long note would start to read like
    /// commentary, which is not what this feature promises.
    func testNotesStayShortEnoughToBeFraming() {
        for situation in SituationFinder.all {
            XCTAssertLessThan(situation.noteEn.count, 260, situation.id)
        }
    }

    /// The deep link is the only way in from outside the app, so it is parsed
    /// explicitly rather than assumed.
    func testSituationDeepLinkParses() {
        XCTAssertEqual(DeepLink.Route.parse(URL(string: "kpd://situation")!), .situation)
        XCTAssertEqual(DeepLink.Route.parse(URL(string: "kpd://facing")!), .situation)
        XCTAssertNil(DeepLink.Route.parse(URL(string: "kpd://situations")!))
    }

    /// A saved path is the reader's own record plus references — it must not
    /// smuggle our framing in as if it were the verse.
    func testJournalEntryCarriesThePathAndTheReferences() {
        guard let situation = SituationFinder.all.first(where: { $0.id == "anger" }) else {
            return XCTFail("missing anger situation")
        }
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let entry = SituationFinder.journalEntry(for: situation, isHi: false, date: date)

        XCTAssertEqual(entry.date, date)
        XCTAssertTrue(entry.text.contains(situation.titleEn))
        XCTAssertTrue(entry.text.contains(situation.stepEn))
        XCTAssertTrue(entry.text.contains(situation.refs[0].ref))
        XCTAssertNil(entry.mood)
        XCTAssertTrue(entry.gratitude.isEmpty)

        let again = SituationFinder.journalEntry(for: situation, isHi: false, date: date)
        XCTAssertEqual(entry.text, again.text, "same situation must produce the same note")

        let hindi = SituationFinder.journalEntry(for: situation, isHi: true, date: date)
        XCTAssertTrue(hindi.text.contains(situation.titleHi))
        XCTAssertNotEqual(entry.text, hindi.text)
    }
}
