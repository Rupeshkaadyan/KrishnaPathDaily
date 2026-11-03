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
    /// True when this token is a printed chunk rather than one word. Sandhi
    /// joins several words into the form the shloka actually prints, and
    /// inventing a split would put words in the verse that are not there, so the
    /// chunk is glossed as a phrase instead.
    let phrase: Bool?

    var isPhrase: Bool { phrase ?? false }
}

// One glossed verse.
struct WordByWordVerse: Sendable, Equatable, Codable {
    /// Stable seed id ("bg_2_47") from the JSON.
    let id: String
    /// "2.47" from the JSON.
    let chapterVerse: String
    /// Ordered gloss tokens matching shloka word order.
    let tokens: [WordByWordToken]
    /// True when `tokens` were taken from the shloka itself and rejoin to it
    /// exactly. Only these may claim machine-checked Devanagari.
    let shlokaVerified: Bool?

    var isShlokaVerified: Bool { shlokaVerified ?? false }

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

// MARK: - Coverage against the verses a reader can actually reach

/// The gloss layer's gap, measured rather than assumed. The mood picker can
/// surface 80 distinct verses; every one of them should eventually read word by
/// word. This reports the real numbers so the remaining work is a list, not a
/// guess — and so no one can claim coverage the bundle does not have.
enum WordByWordCoverage {
    /// The distinct verses behind the nine mood pools, in a stable order.
    static var moodPoolRefs: [String] {
        Array(Set(allGitaVerses.map(\.ref))).sorted()
    }

    static var glossedRefs: Set<String> {
        Set(WordByWordStore.shared.verses.map(\.ref))
    }

    static var coveredMoodPoolRefs: [String] {
        moodPoolRefs.filter { glossedRefs.contains($0) }
    }

    static var missingMoodPoolRefs: [String] {
        moodPoolRefs.filter { !glossedRefs.contains($0) }
    }

    /// 0...1. Zero when the dataset did not load at all, never NaN.
    static var ratio: Double {
        let total = moodPoolRefs.count
        guard total > 0 else { return 0 }
        return Double(coveredMoodPoolRefs.count) / Double(total)
    }
}
