import WidgetKit
import SwiftUI

// MARK: - Timeline entry
struct VerseEntry: TimelineEntry {
    let date: Date
    let verse: GitaVerse
}

// MARK: - Provider — one entry per calendar day, refresh after midnight
struct VerseProvider: TimelineProvider {
    func placeholder(in context: Context) -> VerseEntry {
        VerseEntry(date: Date(), verse: verseOfTheDay())
    }

    func getSnapshot(in context: Context, completion: @escaping (VerseEntry) -> Void) {
        completion(VerseEntry(date: Date(), verse: verseOfTheDay()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<VerseEntry>) -> Void) {
        let now = Date()
        let entry = VerseEntry(date: now, verse: verseOfTheDay(now))
        // Reload shortly after local midnight so the new day's verse lands.
        let nextMidnight = Calendar.current.startOfDay(for: now).addingTimeInterval(86_400 + 120)
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }
}

// MARK: - Widget view
struct VerseEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: VerseEntry

    private var v: GitaVerse { entry.verse }

    var body: some View {
        content
            .widgetBackground()
    }

    @ViewBuilder
    private var content: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                Circle().stroke(gold.opacity(0.5), lineWidth: 1)
                VStack(spacing: 1) {
                    Text("🪷").font(.system(size: 11))
                    Text(shortRef)
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundColor(gold)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                }
            }
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 3) {
                    Text("🪷").font(.system(size: 9))
                    Text(v.ref.replacingOccurrences(of: "Chapter ", with: "Ch. "))
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(gold)
                }
                Text(v.english)
                    .font(.custom("Georgia", size: 12).italic())
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
            }
        case .systemSmall:
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 4) {
                    Text("🪷")
                        .font(.system(size: 10))
                    Text(v.ref.replacingOccurrences(of: "Chapter ", with: "Ch. "))
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(gold)
                    Spacer()
                    Text("🪷")
                        .font(.system(size: 9))
                        .opacity(0.5)
                }
                Spacer(minLength: 2)
                // Soft ornament line above the verse
                Rectangle()
                    .fill(gold.opacity(0.35))
                    .frame(width: 26, height: 1)
                    .padding(.bottom, 4)
                Text(v.english)
                    .font(.custom("Georgia", size: 13).italic())
                    .foregroundColor(cream)
                    .lineLimit(5)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 2)
                HStack(spacing: 4) {
                    Rectangle().fill(gold.opacity(0.4)).frame(width: 12, height: 0.7)
                    Text("Krishna Path Daily")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundColor(cream.opacity(0.55))
                }
            }
        default: // systemMedium
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 4) {
                        Text("🪷")
                            .font(.system(size: 11))
                        Text(v.ref.replacingOccurrences(of: "Chapter ", with: "Ch. "))
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(gold)
                    }
                    Rectangle()
                        .fill(gold.opacity(0.35))
                        .frame(width: 30, height: 1)
                        .padding(.top, 2)
                    Text(v.english)
                        .font(.custom("Georgia", size: 14).italic())
                        .foregroundColor(cream)
                        .lineLimit(4)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Divider()
                    .overlay(gold.opacity(0.35))
                Text(v.hindi)
                    .font(.system(size: 11))
                    .foregroundColor(cream.opacity(0.85))
                    .lineLimit(6)
                    .multilineTextAlignment(.leading)
                    .frame(width: 118, alignment: .leading)
            }
        }
    }

    private let gold = Color(red: 224/255, green: 184/255, blue: 110/255)
    private let cream = Color(red: 0.94, green: 0.91, blue: 0.85)

    // "Chapter 2 · Verse 47" -> "2.47" for tiny Lock Screen layout
    private var shortRef: String {
        let nums = v.ref.compactMap { $0.isNumber ? $0 : nil }
        guard nums.count >= 2 else { return v.ref }
        let parts = v.ref.split(whereSeparator: { !$0.isNumber })
        return parts.map(String.init).joined(separator: ".")
    }
}

extension View {
    // iOS 17 requires .containerBackground; iOS 16 uses the plain background.
    @ViewBuilder
    func widgetBackground() -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            containerBackground(for: .widget) {
                LinearGradient(colors: [Color(red: 13/255, green: 20/255, blue: 38/255),
                                        Color(red: 22/255, green: 30/255, blue: 52/255)],
                               startPoint: .top, endPoint: .bottom)
            }
        } else {
            background(
                LinearGradient(colors: [Color(red: 13/255, green: 20/255, blue: 38/255),
                                        Color(red: 22/255, green: 30/255, blue: 52/255)],
                               startPoint: .top, endPoint: .bottom)
            )
        }
    }
}

// MARK: - Widget declaration
struct DailyVerseWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "DailyVerseWidget", provider: VerseProvider()) { entry in
            VerseEntryView(entry: entry)
        }
        .configurationDisplayName("Verse of the Day")
        .description("A new shloka every day — always in sync with the app.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

@main
struct KrishnaPathWidgets: WidgetBundle {
    var body: some Widget {
        DailyVerseWidget()
    }
}
