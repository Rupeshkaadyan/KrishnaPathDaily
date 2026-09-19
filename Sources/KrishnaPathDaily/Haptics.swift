import CoreHaptics
import UIKit

// MARK: - Haptics
//
// One haptic language for the whole app.
//
// Touch feedback used to be ~30 inline `UIImpactFeedbackGenerator` calls scattered
// across views, which meant `.light` for everything: a mala bead, a card tap, a
// streak celebration and a mood selection all felt identical. That flatness is
// most of why the app felt less considered than it is.
//
// Core Haptics is used where the device supports it, so moments can have shape —
// a bead that clicks, a bell that rings, a milestone that builds. Devices without
// a Taptic Engine (and the simulator) fall back to the system generators through
// the same API, so call sites never branch.

@MainActor
final class Haptics {
    static let shared = Haptics()

    /// The vocabulary. Named for the moment, not the intensity.
    enum Feel {
        case tap            // any card or button
        case soft           // delicate, low-commitment touch
        case medium         // a firmer acknowledgement
        case selection      // moving between options
        case bead           // one bead of the mala — should feel mechanical
        case success        // saved, completed, confirmed
        case warning        // gently "not that"
        case bell           // a struck bell — rings rather than clicks
        case celebration    // streak milestone: a small build, not a bang
    }

    private var engine: CHHapticEngine?
    private var supportsHaptics: Bool {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }
    private var engineStarted = false

    private var enabled: Bool { AppStore.shared.profile.hapticsEnabled }

    private init() {
        guard supportsHaptics else { return }
        makeEngine()
    }

    private func makeEngine() {
        do {
            let e = try CHHapticEngine()
            // The engine is shut down by the system on background/suspend; restart
            // on the next play rather than losing feedback until relaunch.
            e.stoppedHandler = { [weak self] _ in
                Task { @MainActor in self?.engineStarted = false }
            }
            e.resetHandler = { [weak self] in
                Task { @MainActor in
                    guard let self else { return }
                    try? self.engine?.start()
                    self.engineStarted = true
                }
            }
            e.playsHapticsOnly = true
            try e.start()
            engine = e
            engineStarted = true
        } catch {
            // Fall back silently — `play` uses the system generators.
            engine = nil
            engineStarted = false
        }
    }

    func play(_ feel: Feel) {
        guard enabled else { return }

        if !engineStarted, supportsHaptics, engine == nil { makeEngine() }
        if !engineStarted, engine != nil { try? engine?.start(); engineStarted = true }

        if let engine, let pattern = Self.pattern(for: feel) {
            do {
                let player = try engine.makePlayer(with: pattern)
                try player.start(atTime: CHHapticTimeImmediate)
                return
            } catch {
                // Fall through to the system generators below.
            }
        }
        Self.fallback(feel)
    }

    /// Stop the engine when the app goes quiet, and let it restart on demand.
    /// Leaving a haptic engine running in the background is a battery cost with
    /// no benefit.
    func pause() {
        engine?.stop()
        engineStarted = false
    }

    // MARK: Patterns

    private static func pattern(for feel: Feel) -> CHHapticPattern? {
        func transient(_ time: TimeInterval, _ intensity: Float,
                       _ sharpness: Float) -> CHHapticEvent {
            CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    .init(parameterID: .hapticIntensity, value: intensity),
                    .init(parameterID: .hapticSharpness, value: sharpness),
                ],
                relativeTime: time)
        }

        func continuous(_ time: TimeInterval, _ duration: TimeInterval,
                        _ intensity: Float, _ sharpness: Float) -> CHHapticEvent {
            CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    .init(parameterID: .hapticIntensity, value: intensity),
                    .init(parameterID: .hapticSharpness, value: sharpness),
                ],
                relativeTime: time,
                duration: duration)
        }

        let events: [CHHapticEvent]
        switch feel {
        case .tap:
            events = [transient(0, 0.45, 0.55)]
        case .soft:
            events = [transient(0, 0.28, 0.25)]
        case .medium:
            events = [transient(0, 0.65, 0.5)]
        case .selection:
            events = [transient(0, 0.40, 0.75)]
        case .bead:
            // Short and sharp: a wooden bead against a string, not a buzz.
            events = [transient(0, 0.42, 0.9)]
        case .success:
            events = [transient(0, 0.45, 0.4), transient(0.11, 0.60, 0.55)]
        case .warning:
            events = [transient(0, 0.50, 0.35), transient(0.14, 0.38, 0.30)]
        case .bell:
            // A ring: a sharp strike that decays, rather than a single knock.
            events = [
                transient(0, 0.80, 0.85),
                continuous(0.01, 0.55, 0.32, 0.30),
            ]
        case .celebration:
            // Builds. A milestone should feel like arrival, not a slap.
            var built: [CHHapticEvent] = []
            for i in 0..<5 {
                let t = Double(i) * 0.085
                let intensity = Float(0.34 + Double(i) * 0.14)
                built.append(transient(t, intensity, 0.45 + Float(i) * 0.06))
            }
            built.append(continuous(0.30, 0.45, 0.30, 0.25))
            events = built
        }

        return try? CHHapticPattern(events: events, parameters: [])
    }

    // MARK: Fallback

    private static func fallback(_ feel: Feel) {
        switch feel {
        case .tap:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .soft:
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        case .medium:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()
        case .bead:
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        case .success, .celebration:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .warning:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .bell:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        }
    }
}

// MARK: - Convenience
extension Haptics {
    static func tap() { shared.play(.tap) }
    static func soft() { shared.play(.soft) }
    static func medium() { shared.play(.medium) }
    static func selection() { shared.play(.selection) }
    static func bead() { shared.play(.bead) }
    static func success() { shared.play(.success) }
    static func warning() { shared.play(.warning) }
    static func bell() { shared.play(.bell) }
    static func celebrate() { shared.play(.celebration) }
}
