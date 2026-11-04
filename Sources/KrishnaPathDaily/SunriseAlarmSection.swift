import SwiftUI

// MARK: - Extra wake alarms (Pro)
//
// One daily alarm is free and lives above this section, owned by
// `GitaAlarmManager`. Everything here is the Pro layer: more alarms, each a real
// AlarmKit alarm through `GitaAlarmScheduler`.
//
// The two disclosures at the bottom are deliberate. If alarm access is denied,
// the app says the wake-up will arrive as a reminder — never that a system
// alarm will ring.

struct SunriseAlarmSection: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var paywall = PaywallStore.shared
    @ObservedObject private var lang = LanguageManager.shared

    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header

            if paywall.isPro {
                ForEach(store.alarmConfig.additional) { alarm in
                    alarmRow(alarm)
                }
                addButton
            } else {
                lockedRow
            }

            if AppStore.alarmPlatformState == .notificationFallback {
                fallbackNote
            }

            if !AlarmVerification.isDeviceVerified {
                unverifiedNote
            }
        }
        .padding(.top, 4)
        .accessibilityIdentifier("sunrise-extra-alarms")
    }

    // MARK: header

    private var header: some View {
        HStack(spacing: 6) {
            Text(isHi ? "अतिरिक्त अलार्म" : "EXTRA ALARMS")
                .font(.system(size: 9.5, weight: .semibold))
                .tracking(1.6)
                .foregroundColor(.adaptiveGold)
            Spacer(minLength: 0)
            Text(isHi ? "प्रो" : "PRO")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(.adaptiveGold)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Capsule().fill(Color.adaptiveGold.opacity(0.14)))
        }
    }

    // MARK: Pro rows

    private func alarmRow(_ alarm: WakeAlarm) -> some View {
        HStack(spacing: 10) {
            DatePicker(isHi ? "अलार्म समय" : "Alarm time",
                       selection: timeBinding(for: alarm.id),
                       displayedComponents: .hourAndMinute)
                .labelsHidden()
                .tint(Color.adaptiveGold)

            Text(alarm.title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.adaptiveText)
                .lineLimit(1)

            Spacer(minLength: 0)

            Button {
                Haptics.tap()
                store.removeAdditionalAlarm(id: alarm.id)
            } label: {
                Image(systemName: "minus.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.adaptiveSecondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isHi ? "अलार्म हटाएँ" : "Remove alarm")
        }
        .padding(.vertical, 2)
    }

    private var addButton: some View {
        Button {
            Haptics.tap()
            let base = store.alarmConfig.additional.last
                ?? WakeAlarm(wakeTime: Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date())
            var next = WakeAlarm(title: isHi ? "अलार्म \(store.alarmConfig.additional.count + 2)"
                                             : "Alarm \(store.alarmConfig.additional.count + 2)",
                                 wakeTime: base.wakeTime)
            next.daysActive = base.daysActive
            store.addAdditionalAlarm(next)
        } label: {
            HStack(spacing: 7) {
                Image(systemName: "plus.circle.fill").font(.system(size: 12, weight: .semibold))
                Text(isHi ? "अलार्म जोड़ें" : "Add an alarm")
                    .font(.system(size: 12, weight: .semibold))
                Spacer(minLength: 0)
                Text("\(store.alarmConfig.additional.count)/9")
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
            }
            .foregroundColor(.adaptiveGold)
        }
        .buttonStyle(.plain)
        .disabled(store.alarmConfig.additional.count >= 9)
        .opacity(store.alarmConfig.additional.count >= 9 ? 0.5 : 1)
        .accessibilityIdentifier("sunrise-add-alarm")
    }

    // MARK: non-Pro

    private var lockedRow: some View {
        Button {
            paywall.requestPaywall(reason: .alarmAdvanced)
        } label: {
            HStack(spacing: 7) {
                Image(systemName: "lock.fill").font(.system(size: 9, weight: .semibold))
                Text(isHi ? "एक अलार्म मुफ़्त · और जोड़ें प्रो में"
                          : "One alarm is free — add more with Pro")
                    .font(.system(size: 11.5, weight: .medium))
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 9, weight: .semibold))
            }
            .foregroundColor(.adaptiveGold.opacity(0.92))
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(Color.adaptiveGold.opacity(0.08))
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("sunrise-alarm-pro")
    }

    // MARK: honest capability note

    private var fallbackNote: some View {
        Text(isHi
             ? "अलार्म की अनुमति बंद है, इसलिए जगाने वाला संकेत केवल सूचना के रूप में आएगा — बजने वाला सिस्टम अलार्म नहीं।"
             : "Alarm access is off, so wake-ups arrive as a reminder — not a ringing system alarm.")
            .font(.system(size: 10.5))
            .foregroundColor(.adaptiveSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("sunrise-alarm-fallback")
    }

    /// Says out loud that the ring is unproven on hardware. AlarmKit cannot be
    /// exercised in the Simulator, so this is not modesty — it is the truth
    /// about this build.
    private var unverifiedNote: some View {
        Text(AlarmVerification.disclosure(isHindi: isHi))
            .font(.caption2)
            .foregroundColor(.adaptiveSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("sunrise-alarm-unverified")
    }

    // MARK: binding

    private func timeBinding(for id: UUID) -> Binding<Date> {
        Binding(
            get: {
                store.alarmConfig.additional.first(where: { $0.id == id })?.wakeTime ?? Date()
            },
            set: { newValue in
                guard var alarm = store.alarmConfig.additional.first(where: { $0.id == id }) else { return }
                alarm.wakeTime = newValue
                store.updateAdditionalAlarm(alarm)
            }
        )
    }
}
