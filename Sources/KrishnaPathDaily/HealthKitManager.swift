import Foundation

// MARK: - Apple Health (Mindful Minutes)
//
// A meditation app that doesn't contribute to Apple Health looks like it isn't
// really tracking anything. This writes each finished practice — meditation,
// breathing, japa round, morning diya — to Health as a Mindful Session, so the
// user's practice shows up where the rest of their wellbeing already lives.
//
// Deliberately **write-only**. The app requests permission to *save* mindful
// minutes and never to read anything back. That keeps the app's promise honest —
// "all of this stays on your device" remains literally true, because nothing is
// read out of Health, and weekly totals are computed from the app's own records.
//
// Authorization is requested the first time the user actually completes a
// practice, not at launch: a permission prompt makes sense right after they did
// the thing it relates to, and never before they've seen the app work.
//
// MARK: - Why this sits behind `HEALTHKIT_ENABLED`
//
// HealthKit is the one feature here that cannot work without a matching
// provisioning profile. The `com.apple.developer.healthkit` entitlement has to
// exist on the App ID *and* in the profile, and Xcode's automatic signing cannot
// add it once the Apple Developer account has spent its App ID quota for the week
// ("Your maximum App ID limit has been reached. You may create up to 10 App IDs
// every 7 days.").
//
// That put a hard codesigning wall in front of **every** build — simulator
// included — for a feature nobody would have missed. So it is opt-in:
//
//   * flag off (the default) — `HealthKitManager` is the no-op stub below. Every
//     call site compiles unchanged and silently does nothing. The app builds and
//     signs on any machine, with any team, with no capability configured.
//   * flag on — the real implementation. See `HEALTHKIT.md` at the repo root for
//     the two-line switch and the portal steps that must happen first.
//
// The call sites never need to care which one they got.

#if HEALTHKIT_ENABLED

import HealthKit

@MainActor
final class HealthKitManager {
    static let shared = HealthKitManager()

    private let store = HKHealthStore()
    private var hasRequested = false

    /// HealthKit is unavailable on iPad in some configurations and in most
    /// simulators; every entry point checks this rather than assuming.
    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private var mindfulSessionType: HKCategoryType? {
        HKObjectType.categoryType(forIdentifier: .mindfulSession)
    }

    /// Ask to save mindful minutes. Safe to call repeatedly — the system only
    /// prompts once, and the answer is remembered by HealthKit, not by us.
    @discardableResult
    func requestAuthorization() async -> Bool {
        guard isAvailable, let type = mindfulSessionType else { return false }
        hasRequested = true
        do {
            try await store.requestAuthorization(toShare: [type], read: [])
            return true
        } catch {
            return false
        }
    }

    /// Record a completed practice. Fire-and-forget: a failure here must never
    /// interrupt or slow down the moment the user just finished.
    func logMindfulSession(from start: Date, to end: Date) {
        guard isAvailable,
              let type = mindfulSessionType,
              end > start else { return }

        // Guard against absurd durations (backgrounded sessions, clock changes).
        let minutes = end.timeIntervalSince(start) / 60
        guard minutes >= 0.5, minutes <= 180 else { return }

        // Mindful Session samples carry no category value; the interval is the
        // measurement. `HKCategoryValue.notApplicable` is what HealthKit expects.
        let sample = HKCategorySample(
            type: type,
            value: HKCategoryValue.notApplicable.rawValue,
            start: start,
            end: end)

        // If the user has never granted permission, ask once at this natural
        // moment and write the sample on success.
        if !hasRequested {
            Task { [weak self] in
                guard let self else { return }
                if await self.requestAuthorization() {
                    try? await self.store.save(sample)
                }
            }
            return
        }
        store.save(sample) { _, _ in
            // Deliberately ignored: the practice already counted locally.
        }
    }

    /// Log a practice that has no meaningful duration — a japa round or the
    /// morning diya — as a short mindful session so it still counts.
    func logMoment(at date: Date = Date(), seconds: TimeInterval = 60) {
        logMindfulSession(from: date.addingTimeInterval(-seconds), to: date)
    }
}

#else

/// The flag-off build. Same API, does nothing — so no call site has to know
/// whether Apple Health support was compiled in.
///
/// It is deliberately silent rather than warning: a user whose build simply has
/// Health disabled should see the app work exactly as it always did.
@MainActor
final class HealthKitManager {
    static let shared = HealthKitManager()

    var isAvailable: Bool { false }

    @discardableResult
    func requestAuthorization() async -> Bool { false }

    func logMindfulSession(from start: Date, to end: Date) {}

    func logMoment(at date: Date = Date(), seconds: TimeInterval = 60) {}
}

#endif
