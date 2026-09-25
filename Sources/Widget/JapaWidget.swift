import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Interactive Japa widget
//
// One widget, two honest modes:
//
//   • App Group ON  — the button counts a bead right in the widget, in the
//                     shared store, with haptic-grade feedback via the system
//                     dialog. The round ring fills live.
//   • App Group OFF — there is no shared store, so there is no count the
//                     widget can prove. The tap opens the app's real mala
//                     instead, where counting already works. The widget shows
//                     an invitation, never a zero that might be a lie.
//
// The counting contract for the enablement wave (when the group is turned on
// per APPGROUP.md): the widget's counter in `JapaCounterStore` is the widget's
// display source, and adopting it app-side is part of that same wave — the
// two surfaces must switch together, not drift.

struct CountBeadIntent: AppIntent {
    static let title: LocalizedStringResource = "Count a Bead"
    static let description: IntentDescription = "Count one bead of the mala."

    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard JapaCounterStore.count() else {
            // No shared store: hand the tap to the app's mala, where the real
            // counter lives. Never pretend a bead was counted.
            return .result(opensIntent: OpenURLIntent(URL(string: "kpd://mala")!),
                           dialog: "Opening your mala")
        }
        let beads = JapaCounterStore.beadsToday() ?? 1
        if beads % 108 == 0 {
            return .result(dialog: "108 — round complete 🪷")
        }
        if beads % 27 == 0 {
            // Quarter-mark, same rhythm the in-app mala celebrates.
            return .result(dialog: "\(beads) — a quarter turns")
        }
        return .result(dialog: "\(beads)")
    }
}

struct JapaEntry: TimelineEntry {
    let date: Date
    /// Nil when there is no shared store (App Group off).
    let beadsToday: Int?
}

struct JapaProvider: TimelineProvider {
    static let daysAhead = 7

    func placeholder(in context: Context) -> JapaEntry { entry() }

    func getSnapshot(in context: Context, completion: @escaping (JapaEntry) -> Void) {
        completion(entry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<JapaEntry>) -> Void) {
        // A week of pre-built entries so midnight resets the ring without a
        // refresh budget. Taps reload the timeline explicitly.
        let entries = DailySequence.days(count: Self.daysAhead).map { entry(at: $0) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func entry(at date: Date = Date()) -> JapaEntry {
        JapaEntry(date: date, beadsToday: JapaCounterStore.beadsToday(on: date))
    }
}

// MARK: - Views

private struct BeadRing: View {
    let beads: Int
    let color: Color

    private var fraction: Double { min(1, Double(beads % 108 == 0 && beads > 0 ? 108 : beads % 108) / 108) }

    var body: some View {
        ZStack {
            Circle().stroke(color.opacity(0.18), lineWidth: 5)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(beads % 108 == 0 && beads > 0 ? 108 : beads % 108)")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(color)
                .minimumScaleFactor(0.6)
        }
    }
}

struct JapaWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme
    @Environment(\.widgetRenderingMode) private var renderingMode
    let entry: JapaEntry

    private var fullColor: Bool { renderingMode == .fullColor }
    private var theme: WidgetTheme {
        fullColor ? WidgetTheme.theme(scheme) : WidgetTheme.monochrome(scheme)
    }
    private var accent: Color { fullColor ? theme.gold : .primary }

    var body: some View {
        Group {
            if family == .accessoryCircular {
                accessoryRing
            } else if entry.beadsToday != nil {
                countingState
            } else {
                invitationState
            }
        }
        .widgetBackground(theme, fullColor: fullColor)
        .widgetURL(URL(string: "kpd://mala"))
    }

    // MARK: App Group on — the live counter

    private var countingState: some View {
        VStack(spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: "circle.circle.fill")
                    .font(.system(size: 10))
                    .foregroundColor(accent)
                Text(loc(.japaWidgetHeader))
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.1)
                    .foregroundColor(.secondary)
                Spacer(minLength: 0)
            }
            // The ring IS the button — one tap, one bead, right here.
            Button(intent: CountBeadIntent()) {
                BeadRing(beads: entry.beadsToday ?? 0, color: accent)
                    .frame(width: 64, height: 64)
            }
            .buttonStyle(.plain)
            Spacer(minLength: 0)
            Text(loc(.japaWidgetTapToCount))
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(2)
    }

    // MARK: App Group off — the invitation

    private var invitationState: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: "circle.circle.fill")
                    .font(.system(size: 10))
                    .foregroundColor(accent)
                Text(loc(.japaWidgetHeader))
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.1)
                    .foregroundColor(.secondary)
                Spacer(minLength: 0)
            }
            Rectangle().fill(accent.opacity(0.4)).frame(height: 0.8)
            Text(loc(.japaWidgetInvite))
                .font(.custom("Georgia", size: 13).italic())
                .lineLimit(family == .systemSmall ? 3 : 2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(loc(.japaWidgetOpenMala))
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.secondary)
        }
    }

    // MARK: Lock Screen

    private var accessoryRing: some View {
        ZStack {
            if let beads = entry.beadsToday, beads > 0 {
                Gauge(value: Double(beads % 108 == 0 ? 108 : beads % 108), in: 0...108) {
                    Image(systemName: "circle.circle.fill")
                } currentValueLabel: {
                    Text("\(min(beads % 108 == 0 ? 108 : beads % 108, 108))")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                }
                .gaugeStyle(.accessoryCircular)
            } else {
                Image(systemName: "circle.circle")
                    .font(.system(size: 20, weight: .medium))
            }
        }
    }
}

// MARK: - Declaration

struct JapaWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "JapaWidget", provider: JapaProvider()) { entry in
            JapaWidgetView(entry: entry)
        }
        .configurationDisplayName(loc(.japaWidgetName))
        .description(loc(.japaWidgetDescription))
        .supportedFamilies([.systemSmall, .accessoryCircular])
    }
}
