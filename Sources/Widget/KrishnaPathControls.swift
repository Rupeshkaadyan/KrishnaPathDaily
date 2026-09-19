import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Control Center controls
//
// The things worth reaching from Control Center without unlocking anything or
// hunting for the app: starting a breath, today's verse, and today's small step.
//
// The `@available(iOS 18.0, *)` guards these once needed are gone — the app's
// deployment target is iOS 26, so every control API here is unconditionally
// available and an availability check would only be noise.
//
// These live in the widget extension, so they cannot call into the app directly.
// Instead each control opens the app through the `kpd://` URL scheme the app
// already routes (`DeepLink.Route`) — one navigation path for widget taps, Siri
// and links, rather than a second mechanism that could drift out of sync.

struct StartBreathingControlIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Breathing"
    static let description: IntentDescription =
        "Open Krishna Breathing for a calm, guided session."

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(URL(string: "kpd://breathe")!))
    }
}

struct TodayVerseControlIntent: AppIntent {
    static let title: LocalizedStringResource = "Today's Verse"
    static let description: IntentDescription = "Open today's shloka."

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(URL(string: "kpd://verse")!))
    }
}

struct KrishnaBreathingControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "KrishnaBreathingControl") {
            ControlWidgetButton(action: StartBreathingControlIntent()) {
                Label("Breathe", systemImage: "wind")
            }
        }
        .displayName("Breathe")
        .description("Start a calm breathing session in Krishna Path Daily.")
    }
}

struct DailyVerseControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "DailyVerseControl") {
            ControlWidgetButton(action: TodayVerseControlIntent()) {
                Label("Verse", systemImage: "book.fill")
            }
        }
        .displayName("Today's Verse")
        .description("Open today's shloka from the Bhagavad Gita.")
    }
}

struct TodayStepControlIntent: AppIntent {
    static let title: LocalizedStringResource = "Today's Small Step"
    static let description: IntentDescription = "Open today's one small real-world act."

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(URL(string: "kpd://karma")!))
    }
}

struct TodayStepControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "TodayStepControl") {
            ControlWidgetButton(action: TodayStepControlIntent()) {
                Label("Small Step", systemImage: "hands.sparkles.fill")
            }
        }
        .displayName("Today's Small Step")
        .description("Open today's one small act — the practice that lives outside the phone.")
    }
}
