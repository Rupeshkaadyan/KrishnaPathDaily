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

    private init() {
        let d = UserDefaults.standard
        // Default: daily verse on, others on too (all can be toggled off)
        for r in Self.reminders {
            enabled[r.id] = d.object(forKey: "notif.\(r.id)") as? Bool ?? true
        }
        Task { await refreshAuthorization() }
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
    }
}

// MARK: - Notifications screen
struct NotificationsView: View {
    @StateObject private var manager = NotificationCenterManager.shared
    @State private var askingPermission = false

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                if !manager.authorized {
                    // Permission nudge card — the gentle onboarding moment.
                    VStack(spacing: 10) {
                        Image(systemName: "bell.badge.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.adaptiveGold)
                        Text("Allow notifications")
                            .font(.custom("Georgia", size: 17).bold())
                            .foregroundColor(.adaptiveText)
                        Text("A gentle daily reminder keeps your practice alive. No spam, ever.")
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
                            Text("Allow")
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
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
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

                Text("Reminders repeat daily. Adjust the times in iOS Settings if you wish.")
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
                    .padding(.bottom, 24)
            }
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle("Notifications")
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
