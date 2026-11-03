import XCTest
@testable import KrishnaPathDaily

@MainActor
final class Wave6AlarmTests: XCTestCase {

    override func tearDown() {
        PaywallStore.shared.isPro = false
    }

    private func freshStore() -> AppStore {
        UserDefaults.standard.removeObject(forKey: "kpd.alarmConfig")
        return AppStore()
    }

    /// A fresh store owns exactly one alarm — the free default.
    func testFreshStoreHasOneFreeAlarm() {
        let store = freshStore()
        XCTAssertEqual(store.alarmConfig.allAlarms.count, 1)
        XCTAssertEqual(store.alarmConfig.additional.count, 0)
        XCTAssertEqual(store.primaryAlarm.title, "Morning Gita")
        XCTAssertFalse(store.hasEnabledPrimaryAlarm,
                       "a fresh alarm defaults to today 06:00 — not yet scheduled until the user enables it")
    }

    /// Mirroring the platform manager never fabricates a scheduled alarm.
    func testSyncFromPlatformLeavesUnsetAlarmUnset() {
        let store = freshStore()
        store.syncPrimaryAlarmFromPlatform()
        XCTAssertEqual(store.hasEnabledPrimaryAlarm, GitaAlarmManager.shared.scheduled)
    }

    /// The free tier can be enabled and reports its fire date honestly.
    func testEnableFreeAlarm() throws {
        let store = freshStore()
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        var alarm = store.primaryAlarm
        alarm.wakeTime = tomorrow
        store.updatePrimaryAlarm(alarm)
        XCTAssertTrue(store.hasEnabledPrimaryAlarm)
        let fire = store.nextPrimaryAlarmFire
        let calendar = Calendar.current
        let fired = try XCTUnwrap(fire)
        // Wake alarms fire on the minute (only hour/minute are meaningful);
        // the seconds of the picker value are not part of the contract.
        XCTAssertEqual(calendar.component(.day, from: fired), calendar.component(.day, from: tomorrow))
        XCTAssertEqual(calendar.component(.hour, from: fired), calendar.component(.hour, from: tomorrow))
        XCTAssertEqual(calendar.component(.minute, from: fired), calendar.component(.minute, from: tomorrow))
        XCTAssertEqual(calendar.component(.second, from: fired), 0)
    }

    /// An alarm with no wake time is not added: nothing should claim to ring
    /// at a time the user never picked.
    func testAdditionalAlarmRequiresAWakeTime() {
        let store = freshStore()
        PaywallStore.shared.isPro = true
        XCTAssertNil(store.addAdditionalAlarm(WakeAlarm(title: "Evening")))
        XCTAssertTrue(store.alarmConfig.additional.isEmpty)
    }

    /// Additional alarms are refused for non-Pro users at the data path.
    func testAdditionalAlarmRefusedForNonPro() throws {
        try XCTSkipIf(PaywallStore.shared.isPro, "this test requires a non-Pro host")
        let store = freshStore()
        let added = store.addAdditionalAlarm(WakeAlarm(title: "Extra"))
        XCTAssertNil(added, "non-Pro users must not gain additional alarms")
        XCTAssertEqual(store.alarmConfig.additional.count, 0)
    }

    /// With Pro, a second alarm is accepted and removable.
    func testAdditionalAlarmWithPro() {
        let store = freshStore()
        PaywallStore.shared.isPro = true
        let id = store.addAdditionalAlarm(WakeAlarm(title: "Evening", wakeTime: WakeAlarm.defaultWakeTime))
        XCTAssertNotNil(id)
        XCTAssertEqual(store.alarmConfig.additional.count, 1)
        if let id {
            store.removeAdditionalAlarm(id: id)
        }
        XCTAssertEqual(store.alarmConfig.additional.count, 0)
    }

    /// Weekday firing rules: empty set = every day; listed set = only those.
    func testWeekdayRules() {
        var alarm = WakeAlarm(title: "Test")
        XCTAssertTrue(alarm.fires(on: 2), "empty set fires every weekday")
        alarm.daysActive = [2, 4]
        XCTAssertTrue(alarm.fires(on: 2))
        XCTAssertTrue(alarm.fires(on: 4))
        XCTAssertFalse(alarm.fires(on: 3))
        XCTAssertFalse(alarm.fires(on: 1))
    }

    /// nextFireDate is always at/after now and within a week for daily alarms.
    func testNextFireDateBounds() {
        let cal = Calendar.current
        let alarm = WakeAlarm(title: "Test", wakeTime: cal.date(bySettingHour: 6, minute: 0, second: 0, of: Date()) ?? Date())
        let next = alarm.nextFireDate
        XCTAssertGreaterThanOrEqual(next, Date())
        XCTAssertLessThanOrEqual(next, Date().addingTimeInterval(60 * 60 * 24 * 7 + 1))
    }

    /// Config persistence round-trips through UserDefaults.
    func testAlarmConfigPersists() {
        let store = freshStore()
        var alarm = WakeAlarm(title: "Persist Check", wakeTime: Date().addingTimeInterval(3600))
        alarm.daysActive = [2]
        store.alarmConfig = AlarmConfiguration(primary: alarm, additional: [WakeAlarm()])
        let data = UserDefaults.standard.data(forKey: "kpd.alarmConfig")
        XCTAssertNotNil(data)
        let decoded = try? JSONDecoder().decode(AlarmConfiguration.self, from: data!)
        XCTAssertNotNil(decoded)
        XCTAssertEqual(decoded?.primary.title, "Persist Check")
        XCTAssertEqual(decoded?.primary.daysActive, [2])
        XCTAssertEqual(decoded?.additional.count, 1)
    }

    /// The platform decision is one of the documented honest states — and on
    /// the iOS 26 deployment target the app must consider its capability real
    /// only if AlarmKit imports (the entitlement is the manual device step).
    func testPlatformStateIsHonest() {
        #if canImport(AlarmKit)
        XCTAssertEqual(AppStore.alarmPlatformState(isDenied: false), .alarmKit)
        XCTAssertEqual(AppStore.alarmPlatformState(isDenied: true), .notificationFallback)
        #else
        XCTAssertEqual(AppStore.alarmPlatformState(isDenied: false), .notificationFallback)
        XCTAssertEqual(AppStore.alarmPlatformState(isDenied: true), .notificationFallback)
        #endif
        // Whatever this device answered, the live value must be one of the two
        // documented states — never something invented.
        XCTAssertTrue([AlarmPlatformState.alarmKit, .notificationFallback].contains(AppStore.alarmPlatformState))
    }
}
