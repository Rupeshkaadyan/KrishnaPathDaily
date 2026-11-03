import Foundation

// MARK: - Sunrise alarm behaviour (AppStore extension)
//
// Storage lives in AppStore's own `alarmConfig` property; this extension holds
// only the operations: update/disable the free alarm, add/remove Pro alarms,
// and the platform decision. The scheduling body is a documented no-op until
// Phase C wires AlarmKit — the data path and tests below are safe either way,
// and no UI claims "on" when nothing rings yet.

extension AppStore {
    // MARK: persistence (wired from the property's didSet in AppStore.swift)

    func persistAlarmConfig() {
        if let data = try? JSONEncoder().encode(alarmConfig) {
            UserDefaults.standard.set(data, forKey: "kpd.alarmConfig")
        }
    }

    // MARK: reads

    /// The free daily alarm.
    var primaryAlarm: WakeAlarm { alarmConfig.primary }

    /// True when the free alarm is actually scheduled (enabled). A disabled
    /// alarm's wake time is set to `.distantPast` — see `WakeAlarm.isSet`.
    var hasEnabledPrimaryAlarm: Bool { alarmConfig.primary.isSet }

    /// When the free alarm next fires, if it is scheduled.
    var nextPrimaryAlarmFire: Date? { hasEnabledPrimaryAlarm ? alarmConfig.primary.nextFireDate : nil }

    // MARK: writes

    /// Create/update the free daily alarm. Always allowed — this is the core
    /// free experience, never paywalled.
    @discardableResult
    func updatePrimaryAlarm(_ alarm: WakeAlarm) -> AlarmPlatformState {
        alarmConfig.primary = alarm
        return scheduleAlarm(alarm)
    }

    /// Turn the free alarm off. The alarm object stays (the free tier's slot);
    /// remaining Pro alarms keep their schedule.
    func disablePrimaryAlarm() {
        var alarm = alarmConfig.primary
        alarm.wakeTime = .distantPast
        alarmConfig.primary = alarm
        rescheduleEverything()
    }

    /// Add an alarm beyond the free one. Pro-only — enforced here in addition
    /// to the view layer, so a UI bug can never grant Pro features. Returns
    /// the alarm id on success; nil for non-Pro users or past the cap of 9.
    @discardableResult
    func addAdditionalAlarm(_ alarm: WakeAlarm) -> UUID? {
        guard PaywallStore.shared.isPro else { return nil }
        guard alarmConfig.additional.count < 9 else { return nil }
        alarmConfig.additional.append(alarm)
        scheduleAlarm(alarm)
        return alarm.id
    }

    /// Remove a Pro alarm and re-schedule whatever remains.
    func removeAdditionalAlarm(id: UUID) {
        guard alarmConfig.additional.contains(where: { $0.id == id }) else { return }
        alarmConfig.additional.removeAll { $0.id == id }
        rescheduleEverything()
    }

    // MARK: scheduling

    /// Phase C replaces the body with real AlarmKit scheduling on the
    /// supported target; until then nothing rings and nothing claims to.
    /// Returns the platform state so the view can disclose what happens at
    /// wake ("system alarm" vs "notification").
    @discardableResult
    private func scheduleAlarm(_ alarm: WakeAlarm) -> AlarmPlatformState {
        // No-op by design in Phase A — see the file header.
        AppStore.alarmPlatformState
    }

    private func rescheduleEverything() {
        for alarm in alarmConfig.allAlarms where alarm.isSet {
            scheduleAlarm(alarm)
        }
    }

    /// This build's honest wake capability. The deployment target is iOS 26,
    /// where AlarmKit exists; when the entitlement is configured and
    /// authorization granted this is a system alarm. (The entitlement +
    /// NSAlarmKitUsageDescription are the manual device step documented in
    /// ALARMKIT.md.)
    static var alarmPlatformState: AlarmPlatformState {
        #if canImport(AlarmKit)
        .alarmKit
        #else
        .notificationFallback
        #endif
    }
}
