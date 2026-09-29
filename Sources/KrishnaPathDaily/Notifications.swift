import SwiftUI
import UserNotifications

// MARK: - Notification center manager (real scheduling via UNUserNotificationCenter)
@MainActor
final class NotificationCenterManager: ObservableObject {
    static let shared = NotificationCenterManager()

    // Each toggle: id, title, subtitle, default hour
    struct Reminder: Identifiable {
        let id: String
        let title: String
        let body: String
        let defaultHour: Int
        let defaultMinute: Int
    }

    static let reminders: [Reminder] = [
        Reminder(id: "dailyVerse",  title: "Daily Verse",       body: "", defaultHour: 8,  defaultMinute: 0),
        Reminder(id: "meditation",  title: "Meditation Reminder", body: "A few quiet breaths with Krishna will steady your day.",   defaultHour: 20, defaultMinute: 0),
        Reminder(id: "journal",     title: "Journal Reminder",    body: "How was your heart today? Write it down before sleep.",    defaultHour: 21, defaultMinute: 0),
        Reminder(id: "sankalpa",    title: "Sankalpa Check-in",   body: "One small honest step today — did you take it?",           defaultHour: 18, defaultMinute: 30)
    ]

    @Published var enabled: [String: Bool] = [:]
    @Published var authorized = false

    // MARK: Gently returning — for the person who stopped
    //
    // Research on this category is consistent on two points: a day-one lapse nudge
    // is wasted (someone one day behind does not need telling), and a two-week gap
    // is exactly when a bridge matters. So these are scheduled *forward* from the
    // most recent practice rather than fired on a fixed daily schedule.
    //
    // The consequence is that they can only ever arrive after a genuine absence: a
    // user who practised today pushes all three further out, and they may never
    // fire at all. That is the intended behaviour, not a limitation.
    //
    // The copy never mentions the streak, a number missed, or anything owed. A
    // lapsed user who feels scolded does not come back; one who feels welcomed does.
    static let reentryGaps = [7, 14, 30]
    static let reentryKey = "kpd.reentry"

    @Published var reentryEnabled = true

    // MARK: The evening nudge — "today is still open"
    //
    // The re-entry messages wait for a real absence; this one works the other end
    // of the habit: the day that is quietly slipping by with no practice in it
    // yet. It fires in the evening while the day can still be saved, and is
    // cancelled the moment anything is practised — so a user who showed up is
    // never told they didn't. Honesty by construction, not by copywriting.
    static let eveningNudgeKey = "kpd.eveningNudge"
    static let eveningNudgeIdentifier = "kpd.eveningNudge"

    @Published var eveningNudgeEnabled = true

    private init() {
        let d = UserDefaults.standard
        // Default: daily verse on, others on too (all can be toggled off)
        for r in Self.reminders {
            enabled[r.id] = d.object(forKey: "notif.\(r.id)") as? Bool ?? true
        }
        reentryEnabled = d.object(forKey: Self.reentryKey) as? Bool ?? true
        eveningNudgeEnabled = d.object(forKey: Self.eveningNudgeKey) as? Bool ?? true
        Task { await refreshAuthorization() }
    }

    func setReentryEnabled(_ on: Bool) {
        reentryEnabled = on
        UserDefaults.standard.set(on, forKey: Self.reentryKey)
        Task { await rescheduleAll() }
    }

    func setEveningNudgeEnabled(_ on: Bool) {
        eveningNudgeEnabled = on
        UserDefaults.standard.set(on, forKey: Self.eveningNudgeKey)
        Task { await rescheduleAll() }
    }

    func refreshAuthorization() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorized = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
    }

    func requestAccess() async -> Bool {
        // UI-automation pre-grant: the runner can't tap springboard alerts.
        // Real users always get the genuine system prompt.
        if UserDefaults.standard.bool(forKey: "kpd.pregrantNotifications") {
            authorized = true
            await rescheduleAll()
            return true
        }
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            authorized = granted
            if granted { await rescheduleAll() }
            return granted
        } catch { return false }
    }

    func setEnabled(_ id: String, _ on: Bool) {
        enabled[id] = on
        UserDefaults.standard.set(on, forKey: "notif.\(id)")
        Task { await rescheduleAll() }
    }

    /// (Re)schedules every enabled reminder daily at its hour.
    func rescheduleAll() async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard authorized else { return }

        for r in Self.reminders where enabled[r.id] == true {
            let content = UNMutableNotificationContent()
            content.title = r.title
            // Daily Verse notification carries the actual shloka on the lock screen
            if r.id == "dailyVerse" {
                let v = verseOfTheDay(Date().addingTimeInterval(60))
                content.body = "\"\(v.english)\"\n— Gita \(v.ref) 🪷"
            } else {
                content.body = r.body
            }
            content.sound = .default

            var comps = DateComponents()
            comps.hour = r.defaultHour
            comps.minute = r.defaultMinute
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let req = UNNotificationRequest(identifier: "kpd.\(r.id)", content: content, trigger: trigger)
            try? await center.add(req)
        }

        // Deliberately last: the loop above clears every pending request, so the
        // re-entry schedule has to be laid down after it, not before.
        await scheduleReentry(from: Date())
        await scheduleEveningNudge()
    }

    /// Reschedules the three return messages relative to `now`. Called after every
    /// recorded practice, so practising pushes them all further away.
    func reentryAfterPractice(now: Date = Date()) {
        Task { await scheduleReentry(from: now) }
    }

    private func scheduleReentry(from now: Date) async {
        let center = UNUserNotificationCenter.current()
        let calendar = Calendar.current
        let hi = LanguageManager.shared.current == .hindi

        let copy: [(gap: Int, title: String, body: String)] = [
            (7,
             hi ? "एक शांत क्षण अब भी यहीं है" : "A quiet moment is still here",
             hi ? "जीवन व्यस्त हो जाता है। जब तैयार हो, लौट आओ।"
                : "Life gets busy. Come back whenever you are ready."),
            (14,
             hi ? "तुम्हारा अभ्यास कहीं नहीं गया" : "Your practice didn't go anywhere",
             hi ? "दो मिनट काफ़ी हैं। बस शुरू करो।"
                : "Two minutes is enough. Just begin."),
            (30,
             hi ? "छोटे कदम से फिर शुरू करो" : "Start again with one small step",
             hi ? "कुछ खोया नहीं। एक छोटा कदम फिर रास्ता बना देता है।"
                : "Nothing is lost. One small step rebuilds the path.")
        ]

        for item in copy {
            let identifier = "kpd.reentry.\(item.gap)"
            // Always clear first, so a reschedule can never leave a stale duplicate
            // sitting in the queue alongside the new one.
            center.removePendingNotificationRequests(withIdentifiers: [identifier])
            guard authorized, reentryEnabled else { continue }
            guard let fireDay = calendar.date(byAdding: .day, value: item.gap, to: now) else { continue }

            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default

            var comps = calendar.dateComponents([.year, .month, .day], from: fireDay)
            comps.hour = 10
            comps.minute = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: identifier,
                                                        content: content,
                                                        trigger: trigger))
        }
    }

    /// Tonight's single nudge, if the day is still open. "Still open" is decided
    /// by `continueSuggestion` — the same gate as Home's continue card, so the
    /// notification can never promise something the app contradicts. Scheduled
    /// afresh on every rescheduleAll (launch, permission grant, any toggle) and
    /// removed by `cancelEveningNudge()` the moment practice happens.
    func scheduleEveningNudge(now: Date = Date()) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [Self.eveningNudgeIdentifier])
        guard authorized, eveningNudgeEnabled,
              AppStore.shared.continueSuggestion(now: now) != nil else { return }

        let hi = LanguageManager.shared.current == .hindi
        let calendar = Calendar.current
        var fire = calendar.date(bySettingHour: 20, minute: 30, second: 0, of: now) ?? now
        if fire < now { fire = calendar.date(byAdding: .day, value: 1, to: fire) ?? fire }

        let content = UNMutableNotificationContent()
        content.title = hi ? "आज का पल अभी बाक़ी है" : "Today's moment is still open"
        content.body = hi ? "दो शांत मिनट — बस इतना। दिन यहीं बदल जाता है।"
                          : "Two quiet minutes — that's all. It changes the day."
        content.sound = .default

        var comps = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        comps.second = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        try? await center.add(UNNotificationRequest(identifier: Self.eveningNudgeIdentifier,
                                                    content: content,
                                                    trigger: trigger))
    }

    /// Practice happened today — the nudge's premise is gone, so is the nudge.
    func cancelEveningNudge() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [Self.eveningNudgeIdentifier])
    }
}

// MARK: - Notifications screen
struct NotificationsView: View {
    @StateObject private var manager = NotificationCenterManager.shared
    @ObservedObject private var lang = LanguageManager.shared
    @State private var askingPermission = false

    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if !manager.authorized {
                    // Permission nudge card — the gentle onboarding moment.
                    VStack(spacing: 10) {
                        Image(systemName: "bell.badge.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.adaptiveGold)
                        Text(isHi ? "सूचनाएँ की अनुमति" : "Allow notifications")
                            .font(.custom("Georgia", size: 17).bold())
                            .foregroundColor(.adaptiveText)
                        Text(isHi ? "एक कोमल दैनिक स्मरण आपकी साधना को जीवंत रखता है। स्पैम कभी नहीं।" : "A gentle daily reminder keeps your practice alive. No spam, ever.")
                            .font(.system(size: 13))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.adaptiveSecondary)
                        Button {
                            askingPermission = true
                            Task {
                                _ = await manager.requestAccess()
                                askingPermission = false
                            }
                        } label: {
                            Text(isHi ? "अनुमति दें" : "Allow")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                                .frame(maxWidth: .infinity)
                                .frame(height: 46)
                                .background(Capsule().fill(Color.adaptiveGold))
                        }
                        .buttonStyle(SmoothPressStyle())
                        .padding(.top, 4)
                        .disabled(askingPermission)
                    }
                    .padding(20)
                    .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.adaptiveCard))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                }

                VStack(spacing: 0) {
                    ForEach(Array(NotificationCenterManager.reminders.enumerated()), id: \.element.id) { idx, r in
                        HStack(spacing: 14) {
                            Image(systemName: iconFor(r.id))
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.adaptiveGold)
                                .frame(width: 34, height: 34)
                                .background(Circle().fill(Color.adaptiveGold.opacity(0.13)))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(r.title)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(.adaptiveText)
                                Text(timeLabel(r))
                                    .font(.system(size: 12))
                                    .foregroundColor(.adaptiveSecondary)
                            }
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { manager.enabled[r.id] ?? false },
                                set: { on in
                                    Haptics.tap()
                                    manager.setEnabled(r.id, on)
                                }))
                                .labelsHidden()
                                .tint(Color.adaptiveGold)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 13)
                        .background(Color.adaptiveCard)
                        .overlay(alignment: .bottom) {
                            if idx < NotificationCenterManager.reminders.count - 1 {
                                Rectangle().fill(Color.adaptiveHairline).frame(height: 0.7).padding(.leading, 64)
                            }
                        }
                    }
                }
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal, 18)
                .padding(.top, 6)

                // Gently returning. Its own card, because it behaves differently from
                // the daily reminders above: it is scheduled forward from the last
                // practice, so it can only arrive after a real absence.
                VStack(spacing: 0) {
                    HStack(spacing: 14) {
                        Image(systemName: "arrow.uturn.backward.circle.fill")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.adaptiveGold)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Color.adaptiveGold.opacity(0.13)))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(isHi ? "कोमल वापसी" : "Gently returning")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.adaptiveText)
                            Text(isHi ? "ड्यों के बाद एक बार — कोई डाँट नहीं"
                                      : "Once if you drift away — never a scold")
                                .font(.system(size: 12))
                                .foregroundColor(.adaptiveSecondary)
                        }
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: { manager.reentryEnabled },
                            set: { on in
                                Haptics.tap()
                                manager.setReentryEnabled(on)
                            }))
                            .labelsHidden()
                            .tint(Color.adaptiveGold)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 13)
                }
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                .padding(.horizontal, 18)

                // The evening nudge. Its own card like "Gently returning": it is
                // cancelled the moment anything is practised, so it can never
                // arrive on a day the user already showed up.
                VStack(spacing: 0) {
                    HStack(spacing: 14) {
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.adaptiveGold)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Color.adaptiveGold.opacity(0.13)))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(isHi ? "शाम का स्मरण" : "Evening reminder")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.adaptiveText)
                            Text(isHi ? "अभ्यास हो जाए तो अपने आप रद्द"
                                      : "Cancels itself once you've practised")
                                .font(.system(size: 12))
                                .foregroundColor(.adaptiveSecondary)
                        }
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: { manager.eveningNudgeEnabled },
                            set: { on in
                                Haptics.tap()
                                manager.setEveningNudgeEnabled(on)
                            }))
                            .labelsHidden()
                            .tint(Color.adaptiveGold)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 13)
                }
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                .padding(.horizontal, 18)

                Text(isHi ? "स्मरण रोज़ दोहराए जाते हैं। चाहें तो समय iOS सेटिंग्स में बदलें।" : "Reminders repeat daily. Adjust the times in iOS Settings if you wish.")
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
                    .padding(.bottom, 24)
            }
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle(isHi ? "सूचनाएँ" : "Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .task { await manager.refreshAuthorization(); await manager.rescheduleAll() }
    }

    private func iconFor(_ id: String) -> String {
        switch id {
        case "dailyVerse": return "book.fill"
        case "meditation": return "wind"
        case "journal":    return "book.closed.fill"
        default:           return "checkmark.seal.fill"
        }
    }

    private func timeLabel(_ r: NotificationCenterManager.Reminder) -> String {
        var comps = DateComponents(); comps.hour = r.defaultHour; comps.minute = r.defaultMinute
        let df = DateFormatter()
        df.dateStyle = .none
        df.timeStyle = .short
        if let t = Calendar.current.date(from: comps) { return "Daily at \(df.string(from: t))" }
        return "Daily"
    }
}
