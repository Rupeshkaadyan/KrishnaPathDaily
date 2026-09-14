#if canImport(ActivityKit)
import ActivityKit
import Foundation

// MARK: - Meditation Live Activity (Lock Screen breathing session)
// Shared between the app (starts/updates the activity) and the widget
// extension (renders the Lock Screen + Dynamic Island UI).

struct MeditationActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        /// Session end — the Lock Screen countdown derives itself from this (auto-ticking).
        var endDate: Date
        /// Current breathing phase, already localized by the app.
        var phase: String
        var phaseHindi: String
        var isPaused: Bool
    }

    var totalMinutes: Int
    var soundName: String
}
#endif
