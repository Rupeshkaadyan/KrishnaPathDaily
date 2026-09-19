import Foundation

// MARK: - Hindi meanings for library verses
//
// The app ships two verse sources, and they are not symmetrical:
//
//   • `GitaVerse`        — the 80-verse daily pool. Has carried its own `hindi`
//                          since it was written (the widget and the Watch use it).
//   • `GitaLibraryVerse` — the 701-verse reading library. Sanskrit,
//                          transliteration and English only.
//
// That asymmetry is the whole reason the daily widget could show Hindi and the
// Wisdom Jar could not: the jar's scripture block reads a `GitaLibraryVerse`,
// and that type had no Hindi to read.
//
// Rather than duplicate eighty strings, this table is *derived* from the pool
// that already exists, and extended only where the pool has no entry. The
// authored entries are Krishna Path's own plain-word Hindi, written against the
// public-domain Sanskrit — never a copied translation.

enum GitaHindi {

    /// Ref for a verse, in the same shape the rest of the app uses
    /// ("Chapter 2 · Verse 14") so it matches `GitaVerse.ref` exactly.
    private static func ref(_ chapter: Int, _ verse: Int) -> String {
        "Chapter \(chapter) · Verse \(verse)"
    }

    /// Every Hindi string already in the app, flattened out of the mood pool.
    /// The pool files the same verse under several moods; first writer wins so
    /// the result is deterministic.
    private static let fromPool: [String: String] = {
        var table: [String: String] = [:]
        for verse in allGitaVerses where !verse.hindi.isEmpty {
            if table[verse.ref] == nil { table[verse.ref] = verse.hindi }
        }
        return table
    }()

    /// Verses the app shows that the pool never included. Both the Wisdom Jar
    /// and the library can reach these.
    private static let authored: [String: String] = [
        ref(2, 20): "आत्मा का न कभी जन्म होता है और न कभी मृत्यु। यह अजन्मा, नित्य, शाश्वत और पुरातन है — शरीर मरता है, यह नहीं।",
        ref(3, 19): "इसलिए आसक्ति छोड़कर अपना कर्तव्य कर्म निरंतर और समभाव से करो — क्योंकि आसक्ति से रहित होकर कर्म करने वाला ही परम पद को प्राप्त होता है।",
        ref(3, 35): "अपना स्वभावजन्य कर्म, चाहे उसमें कमियाँ हों, दूसरे के उत्तम रूप से किए गए कर्म से श्रेष्ठ है। अपने धर्म में मरना भी कल्याणकारी है; पराए धर्म में भय है।",
        ref(6, 40): "हे पार्थ! उसका न इस लोक में नाश होता है और न परलोक में। जो कल्याण का मार्ग चलता है, उसकी कभी दुर्गति नहीं होती।",
        ref(16, 2): "अहिंसा, सत्य, अक्रोध, त्याग, शांति, किसी की निंदा न करना, सब प्राणियों पर दया, निर्लोभता, सरलता, लज्जा और चंचलता का अभाव — ये दैवी गुण हैं।",
        ref(17, 16): "मन की प्रसन्नता, सौम्यता, मौन, आत्म-संयम और भावों की शुद्धि — इसे मन का तप कहा जाता है।"
    ]

    /// The Hindi meaning for a verse, or nil when the app has none.
    static func meaning(chapter: Int, verse: Int) -> String? {
        let key = ref(chapter, verse)
        return fromPool[key] ?? authored[key]
    }

    /// How many of the 701 library verses currently have a Hindi meaning.
    /// Reported by a unit test so coverage can only be seen to rise.
    static var coverage: Int {
        gitaLibrary.reduce(into: 0) { total, verse in
            if meaning(chapter: verse.chapter, verse: verse.verse) != nil { total += 1 }
        }
    }
}

extension GitaLibraryVerse {
    /// The Hindi meaning of this verse, when the app has one.
    ///
    /// Deliberately computed rather than stored: adding a stored `hindi` field
    /// would mean editing all 701 literal initialisers in `GitaLibrary.swift`,
    /// and the library is content, not code. This keeps the two concerns apart.
    var hindi: String? { GitaHindi.meaning(chapter: chapter, verse: verse) }
}
