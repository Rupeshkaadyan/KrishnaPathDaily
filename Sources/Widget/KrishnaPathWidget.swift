import WidgetKit
import SwiftUI
import AppIntents
#if canImport(ActivityKit)
import ActivityKit
#endif

// MARK: - Timeline entry
struct VerseEntry: TimelineEntry {
    let date: Date
    let verse: GitaVerse
    /// The language the user picked for THIS widget placement, via long-press
    /// → Edit. Defaults to .both, which is exactly what the widget has always
    /// shown — so every existing placement renders unchanged until edited.
    let language: WidgetVerseLanguage
}

// MARK: - Provider — seven pre-built days, advanced by the system clock
//
// This used to submit a *single* entry and ask WidgetKit to come back after
// midnight with `policy: .after(nextMidnight)`. That policy is a request, not a
// promise: WidgetKit budgets refreshes, and when the budget is tight the one
// dated entry just sits there — which is why the widget could show yesterday's
// verse for days.
//
// Building a week of entries up front removes the dependency entirely. The
// timeline loader advances through them by date on its own, so midnight
// rollover needs no refresh budget at all. `.atEnd` then asks for a new week
// once the last entry has passed.
/// The long-press configuration: which language this placement shows.
struct VerseLanguageIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Verse Language"
    static let description = IntentDescription("Choose the language this widget shows.")

    @Parameter(title: "Language", default: .both) var language: WidgetVerseLanguage
}

// AppIntentTimelineProvider (not the plain one) is what lets the user's
// configuration reach the timeline: WidgetKit hands the chosen language to
// every entry built here, without any App Group or shared storage.
struct VerseProvider: AppIntentTimelineProvider {
    /// How many days are pre-built in one timeline.
    static let daysAhead = 7

    func placeholder(in context: Context) -> VerseEntry {
        VerseEntry(date: Date(), verse: verseOfTheDay(), language: .both)
    }

    func snapshot(for configuration: VerseLanguageIntent, in context: Context) async -> VerseEntry {
        VerseEntry(date: Date(), verse: verseOfTheDay(), language: configuration.language)
    }

    func timeline(for configuration: VerseLanguageIntent, in context: Context) async -> Timeline<VerseEntry> {
        // Each entry is dated at midnight and resolves its own day's verse, so the
        // handover is exact rather than approximate.
        let entries = DailySequence.days(count: Self.daysAhead).map {
            VerseEntry(date: $0, verse: verseOfTheDay($0), language: configuration.language)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }
}

// MARK: - Shared widget palette (day parchment / night navy — mirrors the app)
struct WidgetTheme {
    let bgTop: Color, bgBottom: Color
    let text: Color, secondary: Color, gold: Color
    let isDark: Bool

    static func theme(_ scheme: ColorScheme) -> WidgetTheme {
        scheme == .dark
            ? WidgetTheme(bgTop: Color(red: 13/255, green: 20/255, blue: 38/255),
                          bgBottom: Color(red: 24/255, green: 33/255, blue: 56/255),
                          text: Color(red: 0.94, green: 0.91, blue: 0.85),
                          secondary: Color(red: 0.94, green: 0.91, blue: 0.85).opacity(0.62),
                          gold: Color(red: 224/255, green: 184/255, blue: 110/255),
                          isDark: true)
            : WidgetTheme(bgTop: Color(red: 0.976, green: 0.961, blue: 0.918),
                          bgBottom: Color(red: 0.949, green: 0.925, blue: 0.859),
                          text: Color(red: 0.173, green: 0.157, blue: 0.145),
                          secondary: Color(red: 0.42, green: 0.38, blue: 0.33),
                          gold: Color(red: 0.62, green: 0.45, blue: 0.16),
                          isDark: false)
    }

    /// iOS 18 lets people set the Home Screen to Tinted or Clear, where the system
    /// applies its own tint on top of the widget. Painting the parchment gradient
    /// underneath that produces mud, so in those modes the widget drops to
    /// hierarchical system colours and hands the background back to the system.
    static func monochrome(_ scheme: ColorScheme) -> WidgetTheme {
        WidgetTheme(bgTop: .clear, bgBottom: .clear,
                    text: .primary, secondary: .secondary, gold: .primary,
                    isDark: scheme == .dark)
    }
}

// Tiny drawn lotus (self-contained — no asset dependency)
struct MiniLotus: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height, cx = w / 2
        // center petal
        p.move(to: CGPoint(x: cx, y: 0))
        p.addQuadCurve(to: CGPoint(x: cx, y: h), control: CGPoint(x: cx + w * 0.34, y: h * 0.55))
        p.addQuadCurve(to: CGPoint(x: cx, y: 0), control: CGPoint(x: cx - w * 0.34, y: h * 0.55))
        // side petals
        p.move(to: CGPoint(x: cx, y: h * 0.25))
        p.addQuadCurve(to: CGPoint(x: w * 0.06, y: h), control: CGPoint(x: w * 0.02, y: h * 0.45))
        p.addQuadCurve(to: CGPoint(x: cx, y: h * 0.25), control: CGPoint(x: w * 0.3, y: h * 0.9))
        p.move(to: CGPoint(x: cx, y: h * 0.25))
        p.addQuadCurve(to: CGPoint(x: w * 0.94, y: h), control: CGPoint(x: w * 0.98, y: h * 0.45))
        p.addQuadCurve(to: CGPoint(x: cx, y: h * 0.25), control: CGPoint(x: w * 0.7, y: h * 0.9))
        return p
    }
}

// MARK: - Widget view
struct VerseEntryView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme
    @Environment(\.widgetRenderingMode) private var renderingMode
    let entry: VerseEntry

    private var v: GitaVerse { entry.verse }

    /// Full colour is the default Home Screen look. Tinted and Clear modes are
    /// the system's, and the widget follows them instead of fighting them.
    private var isFullColor: Bool { renderingMode == .fullColor }
    private var t: WidgetTheme {
        isFullColor ? WidgetTheme.theme(scheme) : WidgetTheme.monochrome(scheme)
    }

    var body: some View {
        content
            .widgetBackground(t, fullColor: isFullColor)
            .widgetURL(URL(string: "kpd://verse"))
    }

    // "Chapter 2 · Verse 47" -> "2.47"
    private var shortRef: String {
        let parts = v.ref.split(whereSeparator: { !$0.isNumber })
        return parts.isEmpty ? v.ref : parts.map(String.init).joined(separator: ".")
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .systemSmall:
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 4) {
                    MiniLotus().fill(t.gold).frame(width: 12, height: 11)
                    Text(shortRef)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(t.gold)
                    Spacer()
                    Text("DAILY")
                        .font(.system(size: 8, weight: .bold))
                        .tracking(1.2)
                        .foregroundColor(t.secondary)
                }
                Rectangle().fill(t.gold.opacity(0.4)).frame(height: 0.8).padding(.vertical, 7)
                // One line fits here: it follows the placement's language pick
                // ("Both" resolves to English, as this slot has always shown).
                Text(entry.language.primaryText(of: v))
                    .font(.custom("Georgia", size: 14).italic())
                    .foregroundColor(t.text)
                    .lineLimit(5)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                HStack(spacing: 4) {
                    Rectangle().fill(t.gold.opacity(0.5)).frame(width: 10, height: 0.8)
                    Text("Krishna Path Daily")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(t.secondary)
                }
            }
            .padding(2)

        case .systemMedium:
            // Two columns when "Both"; a single full-width column for one language.
            HStack(alignment: .top, spacing: 13) {
                if entry.language.showsEnglish {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 5) {
                            MiniLotus().fill(t.gold).frame(width: 13, height: 12)
                            Text(v.ref.replacingOccurrences(of: "Chapter ", with: "Ch. "))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(t.gold)
                        }
                        Rectangle().fill(t.gold.opacity(0.4)).frame(width: 30, height: 0.8)
                        Text(v.english)
                            .font(.custom("Georgia", size: 14).italic())
                            .foregroundColor(t.text)
                            .lineLimit(4)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                if entry.language.showsHindi && entry.language.showsEnglish {
                    Rectangle().fill(t.gold.opacity(0.35)).frame(width: 0.8)
                }
                if entry.language.showsHindi {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("हिन्दी")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(1)
                            .foregroundColor(t.secondary)
                        Text(v.hindi)
                            .font(.system(size: 13.5))
                            .foregroundColor(t.text.opacity(0.92))
                            .lineLimit(7)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: entry.language.showsEnglish ? 122 : .infinity,
                           alignment: .leading)
                }
            }

        case .systemLarge:
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 5) {
                    MiniLotus().fill(t.gold).frame(width: 15, height: 14)
                    Text(v.ref.replacingOccurrences(of: "Chapter ", with: "Ch. "))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(t.gold)
                    Spacer()
                    Text("DAILY VERSE")
                        .font(.system(size: 8, weight: .bold))
                        .tracking(1.2)
                        .foregroundColor(t.secondary)
                }
                Rectangle().fill(t.gold.opacity(0.4)).frame(height: 0.8)
                if entry.language.showsEnglish {
                    Text(v.english)
                        .font(.custom("Georgia", size: 16).italic())
                        .foregroundColor(t.text)
                        .lineLimit(4)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if entry.language.showsHindi {
                    Text(v.hindi)
                        .font(.system(size: 14))
                        .foregroundColor(t.text.opacity(0.9))
                        .lineLimit(entry.language.showsEnglish ? 3 : 6)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 2)
                HStack(spacing: 6) {
                    Image(systemName: "hands.sparkles.fill")
                        .font(.system(size: 10))
                        .foregroundColor(t.gold)
                    Text(entry.language == .hindi ? todaysKarmaTask().hindi : todaysKarmaTask().text)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(t.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(t.gold.opacity(0.08)))
            }

        case .accessoryCircular:
            ZStack {
                Circle().stroke(t.gold.opacity(0.55), lineWidth: 1.2)
                VStack(spacing: 1.5) {
                    MiniLotus().fill(t.gold).frame(width: 15, height: 13)
                    Text(shortRef)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(t.text)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                }
            }

        case .accessoryInline:
            // Single text slot on the Lock Screen
            Text("🪷 \(shortRef) · \(entry.language.primaryText(of: v))")
                .font(.system(size: 13).italic())
                .lineLimit(1)

        default: // accessoryRectangular + anything new
            VStack(alignment: .leading, spacing: 2.5) {
                HStack(spacing: 4) {
                    MiniLotus().fill(t.gold).frame(width: 11, height: 10)
                    Text(v.ref.replacingOccurrences(of: "Chapter ", with: "Ch. "))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(t.gold)
                }
                Text(entry.language.primaryText(of: v))
                    .font(.custom("Georgia", size: 12.5).italic())
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
            }
        }
    }
}

extension View {
    /// The widget's own background, which mirrors the app's parchment/night palette.
    /// In Tinted and Clear modes the system supplies the background, so we hand it
    /// over rather than layering a gradient under a tint.
    @ViewBuilder
    func widgetBackground(_ t: WidgetTheme, fullColor: Bool = true) -> some View {
        if fullColor {
            containerBackground(for: .widget) {
                LinearGradient(colors: [t.bgTop, t.bgBottom],
                               startPoint: .top, endPoint: .bottom)
            }
        } else {
            containerBackground(for: .widget) { Color.clear }
        }
    }
}

// MARK: - Widget declaration
struct DailyVerseWidget: Widget {
    var body: some WidgetConfiguration {
        // AppIntentConfiguration is what gives every placement its own
        // long-press → Edit language picker. The kind string is unchanged, so
        // existing placements keep their timeline data.
        AppIntentConfiguration(kind: "DailyVerseWidget",
                               intent: VerseLanguageIntent.self,
                               provider: VerseProvider()) { entry in
            VerseEntryView(entry: entry)
        }
        .configurationDisplayName("Verse of the Day")
        .description("A new shloka every day — English & Hindi, matching your day and night theme. Tap to read more.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

@main
struct KrishnaPathWidgets: WidgetBundle {
    var body: some Widget {
        DailyVerseWidget()
        // Motivation, not obligation: what the user has built, and one small act
        // for today. Both degrade honestly when the App Group is not enabled.
        PracticeWidget()
        TodayStepWidget()
        // Interactive mala: counts a bead in the widget when the App Group
        // exists; otherwise opens the app's real counter. Never invents a zero.
        JapaWidget()
        #if canImport(ActivityKit)
        MeditationLiveActivity()
        #endif
        // Control Center: reaching a breath, today's verse or today's small step
        // without unlocking the phone or hunting for the app icon. No availability
        // check — the deployment target is iOS 26.
        KrishnaBreathingControl()
        DailyVerseControl()
        TodayStepControl()
    }
}
