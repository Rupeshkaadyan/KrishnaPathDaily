import XCTest
@testable import KrishnaPathDaily

/// The verse widget's language resolution — pure logic, so the contract that
/// matters most is testable directly: `.both` must resolve exactly as the
/// widget behaved before configuration existed, or every existing placement
/// would change appearance the moment this ships.
final class WidgetVerseLanguageTests: XCTestCase {

    private var verse: GitaVerse { verseOfTheDay() }

    func testBothResolvesToEnglishPrimary() {
        // The small widget, rectangular and inline lock slots always showed
        // the English verse. "Both" (the default) must keep doing that.
        XCTAssertEqual(WidgetVerseLanguage.both.primaryText(of: verse), verse.english)
    }

    func testEnglishResolvesToEnglish() {
        XCTAssertEqual(WidgetVerseLanguage.english.primaryText(of: verse), verse.english)
    }

    func testHindiResolvesToHindi() {
        XCTAssertEqual(WidgetVerseLanguage.hindi.primaryText(of: verse), verse.hindi)
    }

    func testVisibilityFlags() {
        XCTAssertTrue(WidgetVerseLanguage.both.showsEnglish)
        XCTAssertTrue(WidgetVerseLanguage.both.showsHindi)

        XCTAssertTrue(WidgetVerseLanguage.english.showsEnglish)
        XCTAssertFalse(WidgetVerseLanguage.english.showsHindi)

        XCTAssertFalse(WidgetVerseLanguage.hindi.showsEnglish)
        XCTAssertTrue(WidgetVerseLanguage.hindi.showsHindi)
    }

    func testBothAndEnglishAreExclusiveOpposites() {
        // exactly one of the two single-language cases hides each text
        for lang in WidgetVerseLanguage.allCases {
            XCTAssertNotEqual(lang.showsEnglish, lang == .hindi)
            XCTAssertNotEqual(lang.showsHindi, lang == .english)
        }
    }

    func testEnumIsCodableSoWidgetKitCanPersistIt() {
        // WidgetKit stores the configuration parameter out-of-band; the enum
        // must survive a Codable round-trip to do that.
        for lang in WidgetVerseLanguage.allCases {
            let data = try! JSONEncoder().encode(lang)
            let back = try! JSONDecoder().decode(WidgetVerseLanguage.self, from: data)
            XCTAssertEqual(back, lang)
        }
    }
}
