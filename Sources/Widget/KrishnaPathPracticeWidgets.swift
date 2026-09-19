import WidgetKit
import SwiftUI

// MARK: - Practice widgets
//
// Two widgets that give a reason to come back, built on the finding that the
// category's real failure mode is streak *anxiety*: people who miss a day tend to
// quit rather than restart. So nothing here can scold, and nothing here invents a
// number.
//
//   • PracticeWidget   — what you have built: the streak, and the time you have
//                        actually invested. Accumulation, not obligation.
//   • TodayStepWidget  — one small real-world act for today, tickable.
//
// Both degrade honestly. Without the App Group there is no way to know a real
// streak, so rather than printing a zero that might be a lie, they show a
// start-here state and today's step — which needs no shared data at all.

struct PracticeEntry: TimelineEntry {
    let date: Date
    /// Nil when the App Group is off, empty, or stale. Never a fabricated zero.
    let snapshot: PracticeSnapshot?
    let step: KarmaTask
    let verse: GitaVerse
}

struct PracticeProvider: TimelineProvider {
    /// Days pre-built per timeline, so midnight rollover never waits on a refresh.
    static let daysAhead = 7

    func placeholder(in context: Context) -> PracticeEntry { entry() }

    func getSnapshot(in context: Context, completion: @escaping (PracticeEntry) -> Void) {
        completion(entry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PracticeEntry>) -> Void) {
        let entries = DailySequence.days(count: Self.daysAhead).map { entry(at: $0) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func entry(at date: Date = Date()) -> PracticeEntry {
        PracticeEntry(date: date,
                      snapshot: PracticeSnapshotStore.read(),
                      step: todaysKarmaTask(date),
                      verse: verseOfTheDay(date))
    }
}

// MARK: - Shared chrome

private struct PracticeChrome {
    let theme: WidgetTheme
    let fullColor: Bool

    var lotus: Color { fullColor ? theme.gold : .primary }
    var text: Color { fullColor ? theme.text : .primary }
    var secondary: Color { fullColor ? theme.secondary : .secondary }
}

/// A streak ring. Fills toward the next week, which is a horizon a person can
/// actually reach rather than an ever-receding goal.
private struct StreakRing: View {
    let streak: Int
    let days: Int
    let color: Color

    private var fraction: Double {
        guard streak > 0 else { return 0 }
        return min(1, Double(streak % 7 == 0 ? 7 : streak % 7) / 7)
    }

    var body: some View {
        ZStack {
            Circle().stroke(color.opacity(0.18), lineWidth: 5)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: -1) {
                Text("\(streak)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text(streak == 1 ? "day" : "days")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundColor(color.opacity(0.75))
            }
        }
        .accessibilityElement()
        .accessibilityLabel("\(streak) day streak, \(days) days of practice in total")
    }
}

// MARK: - Practice widget view

struct PracticeWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme
    @Environment(\.widgetRenderingMode) private var renderingMode
    let entry: PracticeEntry

    private var chrome: PracticeChrome {
        let full = renderingMode == .fullColor
        return PracticeChrome(theme: full ? WidgetTheme.theme(scheme) : WidgetTheme.monochrome(scheme),
                              fullColor: full)
    }

    var body: some View {
        content
            .widgetBackground(chrome.theme, fullColor: chrome.fullColor)
            .widgetURL(URL(string: "kpd://progress"))
    }

    @ViewBuilder
    private var content: some View {
        if let snap = entry.snapshot {
            withData(snap)
        } else {
            withoutData
        }
    }

    // MARK: With real data

    @ViewBuilder
    private func withData(_ snap: PracticeSnapshot) -> some View {
        switch family {
        case .systemSmall:
            VStack(spacing: 6) {
                StreakRing(streak: snap.streakDays, days: snap.practiceDays, color: chrome.lotus)
                    .frame(width: 74, height: 74)
                if !snap.timeInvestedText.isEmpty {
                    Text(snap.timeInvestedText)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(chrome.text)
                }
                Text("Krishna Path")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundColor(chrome.secondary)
            }
            .padding(2)

        case .systemMedium:
            HStack(spacing: 14) {
                StreakRing(streak: snap.streakDays, days: snap.practiceDays, color: chrome.lotus)
                    .frame(width: 84, height: 84)
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 5) {
                        MiniLotus().fill(chrome.lotus).frame(width: 12, height: 11)
                        Text("YOUR PRACTICE")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(1.1)
                            .foregroundColor(chrome.secondary)
                    }
                    if !snap.timeInvestedText.isEmpty {
                        Text("\(snap.timeInvestedText) invested")
                            .font(.custom("Georgia", size: 15))
                            .foregroundColor(chrome.text)
                    }
                    Text("\(snap.practiceDays) \(snap.practiceDays == 1 ? "day" : "days") of practice")
                        .font(.system(size: 11.5))
                        .foregroundColor(chrome.secondary)
                    if snap.japaRoundsLifetime > 0 {
                        Text("\(snap.japaRoundsLifetime) mala rounds")
                            .font(.system(size: 11.5))
                            .foregroundColor(chrome.secondary)
                    }
                    Spacer(minLength: 0)
                    // Deliberately framed as what exists, never as what is owed.
                    Text(snap.todayStepDone ? "Today's step is done ✓" : "Today's step is waiting")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundColor(chrome.lotus)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

        default:
            // Lock Screen and any new family: the streak, stated plainly.
            VStack(alignment: .leading, spacing: 2.5) {
                HStack(spacing: 4) {
                    MiniLotus().fill(chrome.lotus).frame(width: 11, height: 10)
                    Text("\(snap.streakDays) day streak")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(chrome.lotus)
                }
                if !snap.timeInvestedText.isEmpty {
                    Text("\(snap.timeInvestedText) invested")
                        .font(.system(size: 11))
                        .foregroundColor(chrome.text)
                }
                if !snap.todayStepDone {
                    Text(entry.step.text)
                        .font(.system(size: 10.5))
                        .foregroundColor(chrome.secondary)
                        .lineLimit(2)
                }
            }
        }
    }

    // MARK: Without shared data
    //
    // No App Group means no honest streak. This is a beginning, not a zero.

    private var withoutData: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                MiniLotus().fill(chrome.lotus).frame(width: 13, height: 12)
                Text("BEGIN")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.2)
                    .foregroundColor(chrome.secondary)
            }
            Rectangle().fill(chrome.lotus.opacity(0.4)).frame(height: 0.8)
            Text("Every practice starts with one day.")
                .font(.custom("Georgia", size: 13).italic())
                .foregroundColor(chrome.text)
                .lineLimit(family == .systemSmall ? 3 : 2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(entry.step.text)
                .font(.system(size: 10.5))
                .foregroundColor(chrome.secondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Today's step widget view

struct TodayStepWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme
    @Environment(\.widgetRenderingMode) private var renderingMode
    let entry: PracticeEntry

    private var chrome: PracticeChrome {
        let full = renderingMode == .fullColor
        return PracticeChrome(theme: full ? WidgetTheme.theme(scheme) : WidgetTheme.monochrome(scheme),
                              fullColor: full)
    }

    /// Only ever true when the app has actually recorded it — absence of shared
    /// data is not the same as "not done".
    private var doneToday: Bool { entry.snapshot?.todayStepDone == true }

    var body: some View {
        content
            .widgetBackground(chrome.theme, fullColor: chrome.fullColor)
            .widgetURL(URL(string: "kpd://karma"))
    }

    @ViewBuilder
    private var content: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 5) {
                Image(systemName: doneToday ? "checkmark.circle.fill" : "hands.sparkles.fill")
                    .font(.system(size: 11))
                    .foregroundColor(chrome.lotus)
                Text(doneToday ? "DONE TODAY" : "TODAY'S SMALL STEP")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.1)
                    .foregroundColor(chrome.secondary)
                Spacer(minLength: 0)
            }
            Rectangle().fill(chrome.lotus.opacity(0.4)).frame(height: 0.8)
            Text(entry.step.text)
                .font(.custom("Georgia", size: family == .systemSmall ? 14 : 15))
                .lineSpacing(2)
                .foregroundColor(chrome.text)
                .lineLimit(family == .systemSmall ? 4 : 3)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
            if family != .systemSmall {
                Text(entry.step.hindi)
                    .font(.system(size: 12))
                    .foregroundColor(chrome.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Text(doneToday ? "Come back tomorrow." : "One small thing. That is the whole practice.")
                .font(.system(size: 10))
                .foregroundColor(chrome.secondary.opacity(0.85))
                .lineLimit(2)
        }
    }
}

// MARK: - Declarations

struct PracticeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PracticeWidget", provider: PracticeProvider()) { entry in
            PracticeWidgetView(entry: entry)
        }
        .configurationDisplayName("Your Practice")
        .description("The streak you have built and the time you have invested — never a scold for a missed day.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular,
                            .accessoryRectangular, .accessoryInline])
    }
}

struct TodayStepWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "TodayStepWidget", provider: PracticeProvider()) { entry in
            TodayStepWidgetView(entry: entry)
        }
        .configurationDisplayName("Today's Small Step")
        .description("One small real-world act for today, in English and Hindi. Ticks itself off when you do it.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
