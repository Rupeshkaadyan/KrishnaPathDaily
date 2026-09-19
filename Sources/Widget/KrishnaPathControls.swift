import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Control Center controls (iOS 18)
//
// The two things worth reaching from Control Center without unlocking anything or
// hunting for the app: starting a breath, and today's verse.
//
// These live in the widget extension, so they cannot call into the app directly.
// Instead each control opens the app through the `kpd://` URL scheme the app
// already routes (`DeepLink.Route`) — one navigation path for widget taps, Siri
// and links, rather than a second mechanism that could drift out of sync.

@available(iOS 18.0, *)
struct StartBreathingControlIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Breathing"
    static let description: IntentDescription =
        "Open Krishna Breathing for a calm, guided session."

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(URL(string: "kpd://breathe")!))
    }
}

@available(iOS 18.0, *)
struct TodayVerseControlIntent: AppIntent {
    static let title: LocalizedStringResource = "Today's Verse"
    static let description: IntentDescription = "Open today's shloka."

    func perform() async throws -> some IntentResult & OpensIntent {
        .result(opensIntent: OpenURLIntent(URL(string: "kpd://verse")!))
    }
}

@available(iOS 18.0, *)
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

@available(iOS 18.0, *)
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
