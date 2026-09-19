import XCTest
@testable import KrishnaPathDaily

/// Locks the String Catalog and the compile-checked `L10n` table together.
///
/// The catalog (Resources/Localizable.xcstrings) is the shipping artefact; the
/// `L10n` table is the resolver that also works in the test host and reacts to
/// the in-app language toggle. Neither is allowed to drift: every `L10n` case
/// must exist in the catalog with BOTH an English and a Hindi translation, and
/// every catalog key must be named by a case. Hindi coverage can therefore only
/// ever be seen to rise — a missing translation is a red test, not a blank
/// label in the app.
final class StringCatalogCompletenessTests: XCTestCase {

    private func loadCatalog() throws -> [String: Any] {
        // Read the catalog from the SOURCE tree: Xcode compiles .xcstrings into
        // per-language .lproj tables at build time, so the raw JSON deliberately
        // does not exist in the app bundle. Checking the source file is what
        // makes this a completeness gate on the file developers actually edit.
        let testDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        let catalog = testDir
            .deletingLastPathComponent()   // KrishnaPathDailyTests
            .deletingLastPathComponent()   // Tests
            .appendingPathComponent("Resources/Localizable.xcstrings")
        guard let data = try? Data(contentsOf: catalog),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            XCTFail("Localizable.xcstrings missing or unparsable at \(catalog.path)")
            return [:]
        }
        return json
    }

    func testCatalogHasEveryL10nCaseInBothLanguages() throws {
        let json = try loadCatalog()
        guard let strings = json["strings"] as? [String: Any] else {
            XCTFail("catalog has no strings table")
            return
        }

        for key in L10n.allCases {
            guard let entry = strings[key.rawValue] as? [String: Any],
                  let localizations = entry["localizations"] as? [String: Any] else {
                XCTFail("catalog is missing key '\(key.rawValue)' — add it to Localizable.xcstrings")
                continue
            }
            for lang in ["en", "hi"] {
                guard let loc = localizations[lang] as? [String: Any],
                      let unit = loc["stringUnit"] as? [String: Any],
                      let value = unit["value"] as? String else {
                    XCTFail("catalog key '\(key.rawValue)' is missing a '\(lang)' translation")
                    continue
                }
                XCTAssertFalse(value.isEmpty, "catalog key '\(key.rawValue)' has an empty '\(lang)' value")
            }
        }
    }

    func testCatalogHasNoOrphanKeys() throws {
        let json = try loadCatalog()
        guard let strings = json["strings"] as? [String: Any] else { return }
        let caseNames = Set(L10n.allCases.map(\.rawValue))
        let orphans = Set(strings.keys).subtracting(caseNames)
        XCTAssertTrue(orphans.isEmpty,
                      "catalog keys not named by any L10n case: \(orphans.sorted()). " +
                      "Add a case, or remove the key if it is genuinely unused.")
    }

    /// Table vs catalog consistency: where the catalog carries a value, the
    /// built-in table must agree — the table is what actually renders.
    func testTableMatchesCatalogValues() throws {
        let json = try loadCatalog()
        guard let strings = json["strings"] as? [String: Any] else { return }

        for key in L10n.allCases {
            guard let entry = strings[key.rawValue] as? [String: Any],
                  let localizations = entry["localizations"] as? [String: Any] else { continue }
            for (lang, expected) in [("en", AppLanguage.english), ("hi", AppLanguage.hindi)] {
                guard let loc = localizations[lang] as? [String: Any],
                      let unit = loc["stringUnit"] as? [String: Any],
                      let catalogValue = unit["value"] as? String else { continue }
                let tableValue = key.text(expected)
                XCTAssertEqual(tableValue, catalogValue,
                               "'\(key.rawValue)' (\(lang)) diverged between table and catalog")
            }
        }
    }
}
