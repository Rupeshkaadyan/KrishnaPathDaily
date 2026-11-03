import Foundation
import AlarmKit
import AppIntents
import SwiftUI

// MARK: - Real AlarmKit scheduling for Wave 6 alarms
//
// The free Morning Gita alarm is owned by `GitaAlarmManager` (Notifications.swift)
// and this file never schedules it. What lives here is the Pro layer: additional
// alarms, each a real AlarmKit alarm with its own identifier, so they ring with
// the app closed exactly like the free one.
//
// A scheduled alarm is only claimed once AlarmKit accepted it — `schedule`
// returns the platform state and throws upward, so a failed add is reported
// instead of silently looking enabled.

@available(iOS 26.0, *)
enum GitaAlarmScheduler {
    /// AlarmKit metadata for every alarm this app schedules.
    struct Metadata: AlarmMetadata {}

    /// Schedules (or replaces) the AlarmKit alarm behind `alarm`.
    @MainActor
    static func schedule(_ alarm: WakeAlarm, id: UUID) async throws {
        let indian = LanguageManager.shared.current == .hindi
        let title = alarm.title.isEmpty
            ? (indian ? "प्रभात गीता" : "Morning Gita")
            : alarm.title
        let openTitle = indian ? "आज का श्लोक खोलें" : "Open today's verse"
        let stopTitle = indian ? "बंद करें" : "Stop"

        let openButton = AlarmButton(text: LocalizedStringResource(stringLiteral: openTitle),
                                     textColor: .white, systemImageName: "book.fill")
        let alert: AlarmPresentation.Alert
        if #available(iOS 26.1, *) {
            alert = AlarmPresentation.Alert(
                title: LocalizedStringResource(stringLiteral: title),
                secondaryButton: openButton,
                secondaryButtonBehavior: .custom
            )
        } else {
            // iOS 26.0 requires an explicit stop button; 26.1 removed it.
            alert = AlarmPresentation.Alert(
                title: LocalizedStringResource(stringLiteral: title),
                stopButton: AlarmButton(text: LocalizedStringResource(stringLiteral: stopTitle),
                                        textColor: .white, systemImageName: "stop.circle"),
                secondaryButton: openButton,
                secondaryButtonBehavior: .custom
            )
        }

        let attributes = AlarmAttributes<Metadata>(
            presentation: AlarmPresentation(alert: alert),
            tintColor: Color(red: 0.73, green: 0.52, blue: 0.16)
        )

        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: alarm.wakeTime)
        let minute = calendar.component(.minute, from: alarm.wakeTime)
        let weekdayByIndex: [Int: Locale.Weekday] = [
            1: .sunday, 2: .monday, 3: .tuesday, 4: .wednesday,
            5: .thursday, 6: .friday, 7: .saturday
        ]
        // Empty `daysActive` means every day, matching the free alarm's contract.
        let days: [Locale.Weekday] = alarm.daysActive.isEmpty
            ? (1...7).compactMap { weekdayByIndex[$0] }
            : alarm.daysActive.sorted().compactMap { weekdayByIndex[$0] }
        let configuration: AlarmManager.AlarmConfiguration<Metadata> = .alarm(
            schedule: .relative(Alarm.Schedule.Relative(
                time: Alarm.Schedule.Relative.Time(hour: hour, minute: minute),
                repeats: .weekly(days)
            )),
            attributes: attributes,
            secondaryIntent: OpenGitaVerseIntent()
        )
        _ = try await AlarmManager.shared.schedule(id: id, configuration: configuration)
    }

    /// Cancels an additional alarm. Absent alarms are not an error.
    static func cancel(id: UUID) {
        try? AlarmManager.shared.cancel(id: id)
    }

    /// Whether AlarmKit currently holds this alarm.
    static func isScheduled(id: UUID) -> Bool {
        (try? AlarmManager.shared.alarms.contains { $0.id == id }) ?? false
    }
}
