import Foundation

// MARK: - Lemma index: the meanings the corpus already has
//
// The gloss layer is complete for 395 verses and honest about the rest. That
// leaves a reader on an unglossed shloka with nothing — even though words like
// `कर्म`, `ज्ञान` or `श्रद्धा` are already glossed, in the very same printed
// form, a few verses away.
//
// This index answers exactly one question: "this word is printed here — where
// has the app already translated that same word?" It is derived, never authored.
// Everything below is built from `WordByWordVerse.tokens` of verses whose tokens
// were checked to rebuild their shloka (`isShlokaVerified`), so an entry can only
// ever quote a gloss that already exists, under the verse it already belongs to.
//
// The rules that keep it honest:
//   • Exact printed form only. Sandhi joins words into forms the shloka prints;
//     splitting one to look up its parts would be inventing word boundaries, so
//     a phrase chunk is indexed under the whole printed chunk and its inner words
//     are not resolvable at all — the honest answer is "not known here".
//   • Only verified verses are cited. An unverified gloss could be wrong; the
//     index does not repeat it elsewhere.
//   • Empty glosses are skipped, and a verse is cited at most once per word, so
//     "seen in" is a list of places, not a tally of repetitions.
//   • Normalisation only forgives presentation (danda, spacing, zero-width
//     joiners). It never changes a letter, so two different Sanskrit words never
//     collapse into one key.

/// One place a printed word carries the gloss it already has elsewhere.
struct LemmaGlossEntry: Sendable, Equatable, Identifiable {
    /// The Devanagari form exactly as that shloka prints it.
    let word: String
    /// Plain IAST, from the same token.
    let iast: String
    /// One-line English gloss, from the same token. Never rewritten here.
    let meaning: String
    /// The same gloss in Hindi, when the token carried one.
    let hindi: String?
    /// True when the token covers a sandhi-joined chunk rather than one word.
    let isPhrase: Bool
    /// Seed id of the verse the gloss belongs to, e.g. "bg_9_23".
    let verseId: String
    /// Display reference, e.g. "Chapter 9 · Verse 23".
    let ref: String

    var id: String { verseId + "#" + word }

    /// The gloss in the reader's language, with the same fallback the chips use:
    /// a missing Hindi line shows English rather than a blank.
    func meaning(in language: AppLanguage) -> String {
        if language == .hindi, let hindi, !hindi.isEmpty { return hindi }
        return meaning
    }
}

/// Presentation-only normalisation. Keys compare printed forms without caring
/// about punctuation or spacing — never about letters.
enum LemmaSurface {
    /// Scalars that are presentation, not Sanskrit: the dandas that end a verse,
    /// the vertical bar some editions use, and zero-width joiners.
    ///
    /// This works on scalars, not `Character`s, deliberately: in Devanagari
    /// "र्‍म" is one extended grapheme cluster, so a per-character filter would
    /// keep the joiner it is meant to drop and the word would not be found.
    private static let dropped: Set<Unicode.Scalar> = ["\u{0964}", "\u{0965}", "|", "\u{200C}", "\u{200D}"]

    /// The lookup key for one printed word: no whitespace, no dandas, no ZWJ.
    /// NFC so a decomposition difference between two files cannot split a word.
    static func key(_ printed: String) -> String {
        let kept = printed.precomposedStringWithCanonicalMapping.unicodeScalars.filter { scalar in
            !CharacterSet.whitespacesAndNewlines.contains(scalar) && !dropped.contains(scalar)
        }
        return String(String.UnicodeScalarView(kept))
    }

    /// The words a shloka prints, in order. Splits on whitespace and dandas
    /// only: a shloka's own sandhi is left untouched.
    static func words(inSanskrit sanskrit: String) -> [String] {
        sanskrit
            .split(whereSeparator: { $0.isWhitespace || $0 == "\u{0964}" || $0 == "\u{0965}" })
            .map(String.init)
            .filter { !key($0).isEmpty }
    }

    /// "Chapter 9 · Verse 23" → (9, 23). Nil for anything else.
    static func parse(ref: String) -> (chapter: Int, verse: Int)? {
        let numbers = ref.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }
        guard numbers.count == 2 else { return nil }
        return (numbers[0], numbers[1])
    }
}

/// The derived index. Immutable after init, so it is safe to share.
final class LemmaGlossIndex: Sendable {
    /// Built from the shipped dataset — the only source of gloss text.
    static let shared = LemmaGlossIndex(verses: WordByWordStore.shared.verses)

    /// Distinct printed forms the index can answer for.
    let wordCount: Int
    /// Verified verses the index cites.
    let citedVerseCount: Int

    private let byKey: [String: [LemmaGlossEntry]]

    init(verses: [WordByWordVerse]) {
        var building: [String: [LemmaGlossEntry]] = [:]
        var seen: Set<String> = []
        var cited: Set<String> = []

        for verse in verses where verse.isShlokaVerified {
            for token in verse.tokens {
                // A gloss with no text is a gap, not a meaning: skip it rather
                // than hand the reader an empty line from another verse.
                guard !token.meaning.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { continue }
                let key = LemmaSurface.key(token.word)
                guard !key.isEmpty else { continue }
                let entry = LemmaGlossEntry(word: token.word,
                                            iast: token.iast,
                                            meaning: token.meaning,
                                            hindi: (token.hindi?.isEmpty ?? true) ? nil : token.hindi,
                                            isPhrase: token.isPhrase,
                                            verseId: verse.id,
                                            ref: verse.ref)
                // One citation per verse and word: a repeated word in one shloka
                // is still one place the meaning was seen.
                guard seen.insert(entry.id).inserted else { continue }
                building[key, default: []].append(entry)
                cited.insert(verse.id)
            }
        }

        // Stable order: the order a reader would meet the verses in.
        byKey = building.mapValues { entries in
            entries.sorted { lhs, rhs in
                let left = LemmaSurface.parse(ref: lhs.ref) ?? (0, 0)
                let right = LemmaSurface.parse(ref: rhs.ref) ?? (0, 0)
                if left.chapter != right.chapter { return left.chapter < right.chapter }
                return left.verse < right.verse
            }
        }
        wordCount = byKey.count
        citedVerseCount = cited.count
    }

    var isEmpty: Bool { byKey.isEmpty }

    /// Every place this printed word already carries a meaning. Exact printed
    /// form only — nil is the honest answer for a word the corpus never glossed.
    func entries(for printed: String) -> [LemmaGlossEntry] {
        byKey[LemmaSurface.key(printed)] ?? []
    }

    /// The entries for a shloka's words, in the shloka's own order, each word
    /// paired with what the index knows. A word with no entry is dropped, so the
    /// caller cannot accidentally show a blank lookup.
    func knownWords(inSanskrit sanskrit: String) -> [KnownShlokaWord] {
        var out: [KnownShlokaWord] = []
        var seen: Set<String> = []
        for word in LemmaSurface.words(inSanskrit: sanskrit) {
            let entries = entries(for: word)
            guard !entries.isEmpty else { continue }
            // The same printed word may appear twice in one shloka; the lookup
            // lists places, so it is offered once.
            let key = LemmaSurface.key(word)
            guard seen.insert(key).inserted else { continue }
            out.append(KnownShlokaWord(word: word, entries: entries))
        }
        return out
    }
}

/// One word of a shloka the index can translate, with every place it is glossed.
struct KnownShlokaWord: Sendable, Equatable, Identifiable {
    let word: String
    let entries: [LemmaGlossEntry]
    var id: String { word }
}

// MARK: - What the shared-words block says

/// Copy and rows for the "these words are glossed elsewhere" block, as a value
/// type so both languages and every citation string are testable without a
/// snapshot runner.
struct SharedWordsPresentation: Equatable {
    /// The words of the shloka this index can translate, in shloka order.
    let words: [String]
    /// Header line above the words.
    let title: String
    /// One sentence saying where the meanings come from — never a claim that
    /// this verse itself is glossed.
    let explanation: String
    /// Shown under the words when nothing is known.
    let emptyLine: String

    init(words: [String], language: AppLanguage) {
        self.words = words
        let isHi = language == .hindi
        title = isHi ? "इन शब्दों का अर्थ ज्ञात है" : "WORDS ALREADY KNOWN"
        explanation = isHi
            ? "ये शब्द उन श्लोकों में पहले से समझाए गए हैं जिन्हें आप पढ़ सकते हैं। अर्थ देखने के लिए टैप करें।"
            : "These words are already glossed in verses you can read. Tap one to see its meaning and where it appears."
        emptyLine = isHi
            ? "इस श्लोक के शब्द अभी कहीं समझाए नहीं गए हैं।"
            : "None of this verse's words have been glossed anywhere yet."
    }

    var isEmpty: Bool { words.isEmpty }
}

/// The citation line under a looked-up word: which verses already say this.
///
/// Refs are grouped by chapter rather than repeated in full — "Seen in Chapter 2
/// · Verses 2, 11, 55 and 12 more" is read at a glance; three times "Chapter 2"
/// is not. Anything not named is counted, never dropped silently.
struct LemmaCitation: Equatable {
    let refs: [String]
    /// The sentence shown under the word.
    let text: String

    /// At most `chapterLimit` chapters and `verseLimit` verses per chapter are
    /// named; the rest are counted.
    init(refs: [String], language: AppLanguage,
         chapterLimit: Int = 3, verseLimit: Int = 3) {
        self.refs = refs
        let isHi = language == .hindi
        let parsed = refs.compactMap { ref -> (chapter: Int, verse: Int)? in
            guard let parts = LemmaSurface.parse(ref: ref) else { return nil }
            return parts
        }
        guard !parsed.isEmpty else {
            text = isHi ? "कहीं और नहीं मिला।" : "Not glossed elsewhere yet."
            return
        }

        var order: [Int] = []
        var versesByChapter: [Int: [Int]] = [:]
        for item in parsed {
            if versesByChapter[item.chapter] == nil { order.append(item.chapter) }
            versesByChapter[item.chapter, default: []].append(item.verse)
        }

        var segments: [String] = []
        var named = 0
        for chapter in order.prefix(max(0, chapterLimit)) {
            let verses = versesByChapter[chapter] ?? []
            let shown = verses.prefix(max(0, verseLimit))
            named += shown.count
            let list = shown.map(String.init).joined(separator: ", ")
            if shown.count == 1 {
                segments.append(isHi ? "अध्याय \(chapter) · श्लोक \(list)"
                                     : "Chapter \(chapter) · Verse \(list)")
            } else {
                segments.append(isHi ? "अध्याय \(chapter) · श्लोक \(list)"
                                     : "Chapter \(chapter) · Verses \(list)")
            }
        }

        let remaining = refs.count - named
        let head = isHi ? "यहाँ देखा गया: " : "Seen in "
        let more = isHi ? " और \(remaining) अन्य" : " and \(remaining) more"
        text = head + segments.joined(separator: ", ") + (remaining > 0 ? more : "")
    }
}
