import Foundation
import AppIntents

// MARK: - Wave 6 App Intents
//
// Siri/Shortcuts surface for the new daily loop. Reuses the DeepLink pattern;
// the challenge screen lands in Phase D and the route resolves to Home in the
// meantime — never a dead end, because the More menu carries the working entry.
//
// AlarmKit's stop-intent stays out of this target's surface until Phase C, and
// is written against AlarmKit only under `#if canImport(AlarmKit)` there.

/// Opens today's Gita challenge.
struct OpenDailyChallengeIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Daily Gita Challenge"
    static let description: IntentDescription = "Open today's Bhagavad Gita challenge."
    static let openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        DeepLink.shared.pendingRoute = .challenge
        return .result()
    }
}
