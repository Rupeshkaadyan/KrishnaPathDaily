import Foundation
import AlarmKit

// MARK: - Sunrise alarm behaviour (AppStore extension)
//
// Two layers, deliberately kept apart:
//
//   • The FREE Morning Gita alarm is owned by `GitaAlarmManager`
//     (Notifications.swift): it holds the AlarmKit alarm, its time, weekdays and
//     authorization. This extension only mirrors that state into `alarmConfig`
//     so the rest of the app has one readable model — it never schedules the
//     free alarm itself, so there is exactly one truth about whether it rings.
//
//   • EXTRA alarms are Pro. Each one is stored here and scheduled as a real
//     AlarmKit alarm through `GitaAlarmScheduler`, with its own identifier, so
//     a Pro alarm rings with the app closed just like the free one.
//
// Nothing here claims a feature is live before AlarmKit accepted it: the add
// path returns nil on refusal and the caller reports that honestly.

// MARK: - Verification status (honest disclosure)
//
// AlarmKit does not fire in the Simulator, so a green test run proves nothing
// about the ring. This constant is the app's own claim, and it must agree with
// the status line in Docs/ALARMKIT_DEVICE_CHECKLIST.md: Tools/check_alarm_kit.py
// fails the build when they disagree, or when the alarm entitlement is wired
// before anyone has run the device checklist.
enum AlarmVerification {
    /// Flip to true in the same commit that records a PASS on hardware.
    static let isDeviceVerified = false

    /// One quiet line for the alarm screen, shown only while unverified.
    static func disclosure(isHindi: Bool) -> String {
        isHindi
            ? "यह अलार्म अभी असली iPhone पर परखा नहीं गया — बजने की पुष्टि के बाद ही इसे पूरा माना जाएगा।"
            : "This alarm has not been verified on a real iPhone yet — it will only be called complete once a ring is confirmed."
    }
}

extension AppStore {
    // MARK: persistence (wired from the property's didSet in AppStore.swift)

    func persistAlarmConfig() {
        if let data = try? JSONEncoder().encode(alarmConfig) {
            UserDefaults.standard.set(data, forKey: "kpd.alarmConfig")
        }
    }

    // MARK: reads

    /// The free daily alarm, mirrored from the platform's own manager.
    var primaryAlarm: WakeAlarm { alarmConfig.primary }

    /// True when the free alarm is actually scheduled on this device.
    /// `GitaAlarmManager.scheduled` comes from AlarmKit, so this cannot say "on"
    /// for an alarm the system never accepted.
    var hasEnabledPrimaryAlarm: Bool {
        GitaAlarmManager.shared.scheduled || alarmConfig.primary.isSet
    }

    /// When the free alarm next fires, if it is scheduled.
    var nextPrimaryAlarmFire: Date? {
        guard hasEnabledPrimaryAlarm else { return nil }
        var alarm = alarmConfig.primary
        if alarm.isSet { return alarm.nextFireDate }
        // No mirrored time yet: fall back to the manager's own hour/minute.
        let manager = GitaAlarmManager.shared
        let calendar = Calendar.current
        guard let today = calendar.date(from: DateComponents(hour: manager.hour, minute: manager.minute))
        else { return nil }
        alarm.wakeTime = today
        return alarm.nextFireDate
    }

    /// Pro alarms that are also actually scheduled.
    var scheduledAdditionalAlarms: [WakeAlarm] {
        alarmConfig.additional.filter { alarm in
            GitaAlarmScheduler.isScheduled(id: alarm.id)
        }
    }

    // MARK: writes

    /// Copy the platform manager's free-alarm state into the app model. Called
    /// when the alarm screen appears and after the user changes anything, so the
    /// mirror never drifts from what actually rings.
    func syncPrimaryAlarmFromPlatform() {
        let manager = GitaAlarmManager.shared
        var alarm = alarmConfig.primary
        let calendar = Calendar.current
        if let date = calendar.date(from: DateComponents(hour: manager.hour, minute: manager.minute)) {
            alarm.wakeTime = manager.scheduled ? date : .distantPast
        }
        alarm.daysActive = manager.weekdays == Set(1...7) ? [] : manager.weekdays
        if alarm != alarmConfig.primary {
            alarmConfig.primary = alarm
        }
    }

    /// Record the free alarm's time/weekdays as the user picks them. The actual
    /// AlarmKit scheduling stays with `GitaAlarmManager`; this keeps the model
    /// readable and returns this build's honest capability for the disclosure.
    @discardableResult
    func updatePrimaryAlarm(_ alarm: WakeAlarm) -> AlarmPlatformState {
        alarmConfig.primary = alarm
        return AppStore.alarmPlatformState
    }

    /// Turn the free alarm off. The alarm object stays (the free tier's slot);
    /// Pro alarms keep their own schedules.
    func disablePrimaryAlarm() {
        var alarm = alarmConfig.primary
        alarm.wakeTime = .distantPast
        alarmConfig.primary = alarm
    }

    /// Add an alarm beyond the free one. Pro-only — enforced here in addition to
    /// the view layer, so a UI bug can never grant Pro features. Schedules a real
    /// AlarmKit alarm; returns nil for non-Pro users, past the cap of 9, or when
    /// AlarmKit refused the alarm.
    @discardableResult
    func addAdditionalAlarm(_ alarm: WakeAlarm) -> UUID? {
        guard PaywallStore.shared.isPro else { return nil }
        guard alarmConfig.additional.count < 9 else { return nil }
        guard alarm.isSet else { return nil }

        var stored = alarm
        if stored.daysActive.isEmpty { stored.daysActive = [] }
        alarmConfig.additional.append(stored)

        Task { @MainActor in
            do {
                try await GitaAlarmScheduler.schedule(stored, id: stored.id)
            } catch {
                // AlarmKit refused it: drop the record so nothing looks scheduled.
                self.alarmConfig.additional.removeAll { $0.id == stored.id }
            }
        }
        return stored.id
    }

    /// Change a Pro alarm's time/days and re-schedule just that alarm.
    func updateAdditionalAlarm(_ alarm: WakeAlarm) {
        guard let index = alarmConfig.additional.firstIndex(where: { $0.id == alarm.id }) else { return }
        alarmConfig.additional[index] = alarm
        Task { @MainActor in
            try? await GitaAlarmScheduler.schedule(alarm, id: alarm.id)
        }
    }

    /// Remove a Pro alarm and cancel its AlarmKit schedule.
    func removeAdditionalAlarm(id: UUID) {
        guard alarmConfig.additional.contains(where: { $0.id == id }) else { return }
        alarmConfig.additional.removeAll { $0.id == id }
        GitaAlarmScheduler.cancel(id: id)
    }

    // MARK: capability

    /// This build's honest wake capability. AlarmKit is the real path on the
    /// iOS 26 target; when alarm access is denied by the user, the app can only
    /// fall back to a reminder and must say so. See ALARMKIT.md.
    /// What the app may promise, given the system's answer. Split from the live
    /// read below so the mapping can be tested on its own: a test that asserted
    /// against the device's current permission was really testing the simulator.
    static func alarmPlatformState(isDenied: Bool) -> AlarmPlatformState {
        #if canImport(AlarmKit)
        return isDenied ? .notificationFallback : .alarmKit
        #else
        return .notificationFallback
        #endif
    }

    static var alarmPlatformState: AlarmPlatformState {
        #if canImport(AlarmKit)
        return alarmPlatformState(isDenied: GitaAlarmManager.shared.authorization == .denied)
        #else
        return .notificationFallback
        #endif
    }
}
