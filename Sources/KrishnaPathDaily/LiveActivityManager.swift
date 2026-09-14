#if canImport(ActivityKit)
import ActivityKit
import Foundation
#endif
import SwiftUI

// MARK: - Meditation Live Activity bridge
// Shows the breathing phase + auto-ticking countdown on the Lock Screen.

@MainActor
final class LiveActivityManager: ObservableObject {
    static let shared = LiveActivityManager()

    private var activityID: String?

    func startSession(minutes: Int, soundName: String) {
        #if canImport(ActivityKit)
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        endSession() // never stack two
        let attrs = MeditationActivityAttributes(totalMinutes: minutes, soundName: soundName)
        let state = MeditationActivityAttributes.ContentState(
            endDate: Date().addingTimeInterval(TimeInterval(minutes * 60)),
            phase: phaseText(inhale: true), phaseHindi: "साँस लो", isPaused: false)
        do {
            let activity = try Activity.request(attributes: attrs, contentState: state, pushType: nil)
            activityID = activity.id
        } catch { /* Live Activity is a bonus — never block the session */ }
        #endif
    }

    func update(phase: BreathPhase, paused: Bool) {
        #if canImport(ActivityKit)
        guard let id = activityID else { return }
        let (en, hi): (String, String) = {
            switch phase {
            case .inhale: return ("Breathe in", "साँस लो")
            case .hold:   return ("Hold", "रोको")
            case .exhale: return ("Let go", "छोड़ दो")
            }
        }()
        Task {
            for activity in Activity<MeditationActivityAttributes>.activities where activity.id == id {
                let state = MeditationActivityAttributes.ContentState(
                    endDate: activity.contentState.endDate, phase: en, phaseHindi: hi, isPaused: paused)
                await activity.update(using: state)
            }
        }
        #endif
    }

    func endSession() {
        #if canImport(ActivityKit)
        guard let id = activityID else { return }
        activityID = nil
        Task {
            for activity in Activity<MeditationActivityAttributes>.activities where activity.id == id {
                await activity.end(dismissalPolicy: .immediate)
            }
        }
        #endif
    }

    private func phaseText(inhale: Bool) -> String { inhale ? "Breathe in" : "Let go" }
}
