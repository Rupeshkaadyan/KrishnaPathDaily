import Foundation

// MARK: - Word-by-word gloss layer (Sanskrit → IAST → plain meaning)
//
// Format is the fixed JSON under Docs/Reference/word-by-word-starter.json,
// shipped as a bundle resource in Resources/Data. Each token carries:
//   • `word`    — the Devanagari word as it appears in the shloka
//   • `iast`    — a plain IAST transliteration
//   • `meaning` — a short plain-English gloss in our own wording
//
// Coverage is exactly the verses in that file, nothing more. A verse not in
// the file returns nil here and the UI says "not glossed yet" — a gloss is
// never invented to fill a gap. Expanding coverage is a data task tracked in
// ROADMAP.md.
//
// This type is Shared so all three targets compile it; the main app is the
// only target that bundles the JSON, so the other targets read the honest
// empty state — the same contract as "verse not seeded".

// One glossed word.
struct WordByWordToken: Sendable, Equatable, Codable {
    let word: String       // Devanagari, as it appears in the shloka
    let iast: String       // plain IAST transliteration
    let meaning: String    // one-line plain-English gloss, own wording
}

// One glossed verse.
struct WordByWordVerse: Sendable, Equatable, Codable {
    /// Stable seed id ("bg_2_47") from the JSON.
    let id: String
    /// "2.47" from the JSON.
    let chapterVerse: String
    /// Ordered gloss tokens matching shloka word order.
    let tokens: [WordByWordToken]

    /// The reference style the app uses elsewhere ("Chapter 2 · Verse 47").
    var ref: String {
        let parts = chapterVerse.split(separator: ".")
        guard parts.count == 2,
              let chapter = Int(parts[0]),
              let verse = Int(parts[1]) else { return chapterVerse }
        return "Chapter \(chapter) · Verse \(verse)"
    }
}

private struct WordByWordRoot: Decodable {
    let verses: [WordByWordVerse]
}

/// Loads the bundled dataset once. Immutable after init, so it is safe to
/// read from the main thread, the widgets and the tests under Swift 6 rules.
final class WordByWordStore: Sendable {
    static let shared = WordByWordStore()

    /// Every glossed verse, in seed order.
    let verses: [WordByWordVerse]

    private let byId: [String: WordByWordVerse]
    private let byRef: [String: WordByWordVerse]

    private init() {
        let url = Bundle.main.url(forResource: "word-by-word-starter", withExtension: "json", subdirectory: "Data")
            ?? Bundle.main.url(forResource: "word-by-word-starter", withExtension: "json")
            ?? Bundle.main.url(forResource: "word-by-word-starter", withExtension: "json", subdirectory: "Docs/Reference")

        var loaded: [WordByWordVerse] = []
        if let url,
           let data = try? Data(contentsOf: url),
           let root = try? JSONDecoder().decode(WordByWordRoot.self, from: data) {
            loaded = root.verses
        }
        verses = loaded
        byId = Dictionary(uniqueKeysWithValues: loaded.map { ($0.id, $0) })
        byRef = Dictionary(uniqueKeysWithValues: loaded.map { ($0.ref, $0) })
    }

    /// Lookup by seed id ("bg_2_47").
    func verse(id: String) -> WordByWordVerse? { byId[id] }

    /// Lookup by the app's display ref ("Chapter 2 · Verse 47").
    func verse(for ref: String) -> WordByWordVerse? { byRef[ref] }

    /// True when the current bundle carries no gloss data at all.
    var isEmpty: Bool { verses.isEmpty }
}
