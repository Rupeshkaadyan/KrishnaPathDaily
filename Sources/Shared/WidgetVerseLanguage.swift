import AppIntents

// MARK: - Widget verse language
//
// A widget runs in its own sandboxed process and — with the App Group off —
// cannot read the app's `app.language` setting. WidgetKit's own configuration
// surface is the out-of-band channel that needs no entitlement: the user
// long-presses the verse widget and picks a language.
//
// `.both` is the default so existing placements keep their current appearance,
// and it is also the honest choice: the app ships the verse bilingually.
// When the App Group wave lands, a "follow the app" option can ride the same
// snapshot that will carry the streak.

enum WidgetVerseLanguage: String, AppEnum, CaseIterable, Codable, Sendable {
    case both
    case english
    case hindi

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Verse Language")
    }

    static var caseDisplayRepresentations: [WidgetVerseLanguage: DisplayRepresentation] {
        [
            .both: DisplayRepresentation(title: "English + हिन्दी"),
            .english: DisplayRepresentation(title: "English"),
            .hindi: DisplayRepresentation(title: "हिन्दी"),
        ]
    }

    /// Whether the English line should be rendered.
    var showsEnglish: Bool { self != .hindi }

    /// Whether the Hindi line should be rendered.
    var showsHindi: Bool { self != .english }

    /// The single line to show where only one fits — the small widget, the
    /// rectangular Lock Screen slot, the inline Lock Screen line. "Both" and
    /// "English" resolve to the English verse, which is what those slots have
    /// always shown; "हिन्दी" resolves to the Hindi verse.
    func primaryText(of verse: GitaVerse) -> String {
        self == .hindi ? verse.hindi : verse.english
    }
}
