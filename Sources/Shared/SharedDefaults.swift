import Foundation

// MARK: - Shared practice snapshot
//
// A widget runs in a different process with a different container, so it cannot
// read the app's own UserDefaults. Anything a widget needs to know about the user
// has to travel through an App Group.
//
// An App Group is a capability, and a capability without a matching provisioning
// profile is exactly what once made this project fail to sign on *every* build —
// see HEALTHKIT.md. So this is opt-in in the same way: with `APP_GROUP_ENABLED`
// undefined, `write` does nothing and `read` returns nil.
//
// The point of that default is that the app can never be blocked by a widget
// feature. Every widget is expected to work with `read()` returning nil — it
// shows its own start-here state instead of a number, and never shows a zero it
// cannot prove.

/// The few numbers a widget can honestly display. Deliberately small: this is a
/// snapshot, not a second copy of the user's data.
struct PracticeSnapshot: Codable, Equatable {
    var streakDays: Int
    var lifetimeMinutes: Int
    var japaRoundsLifetime: Int
    var reflections: Int
    var savedVerses: Int
    /// Distinct days on which anything was practised.
    var practiceDays: Int
    var todayStepDone: Bool
    var updatedAt: Date

    static let zero = PracticeSnapshot(streakDays: 0, lifetimeMinutes: 0,
                                       japaRoundsLifetime: 0, reflections: 0,
                                       savedVerses: 0, practiceDays: 0,
                                       todayStepDone: false, updatedAt: .distantPast)

    /// "4h 12m", or "38m" under an hour. Empty for nothing, so callers can hide
    /// the row rather than print "0h 0m".
    var timeInvestedText: String {
        guard lifetimeMinutes > 0 else { return "" }
        let hours = lifetimeMinutes / 60
        let minutes = lifetimeMinutes % 60
        return hours > 0 ? "\(hours)h \(minutes)m" : "\(minutes)m"
    }
}

enum PracticeSnapshotStore {
    static let appGroupID = "group.com.krishnapathensemble.krishnapathendaily"
    private static let key = "kpd.practiceSnapshot"

    /// True when this build carries an App Group entitlement. Widgets read this
    /// to choose between real numbers and their start-here state.
    static var isEnabled: Bool {
        #if APP_GROUP_ENABLED
        return true
        #else
        return false
        #endif
    }

    static func write(_ snapshot: PracticeSnapshot) {
        #if APP_GROUP_ENABLED
        guard let defaults = UserDefaults(suiteName: appGroupID),
              let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: key)
        #endif
    }

    static func read() -> PracticeSnapshot? {
        #if APP_GROUP_ENABLED
        guard let defaults = UserDefaults(suiteName: appGroupID),
              let data = defaults.data(forKey: key),
              let snapshot = try? JSONDecoder().decode(PracticeSnapshot.self, from: data),
              // A stale snapshot is worse than none: a widget claiming a streak
              // from a fortnight ago is a lie the user can see.
              snapshot.updatedAt > Date().addingTimeInterval(-60 * 60 * 24 * 3)
        else { return nil }
        return snapshot
        #else
        return nil
        #endif
    }
}

// MARK: - Shared japa counter
//
// The interactive Japa widget counts beads in the widget process, so its number
// needs the same shared container the snapshot uses — an App Group. Gated
// identically: with the group off there is no honest count in the widget, so
// `beadsToday` returns nil and the widget shows its open-the-mala state instead
// of a zero it cannot prove.
enum JapaCounterStore {
    private static let byDayKey = "kpd.japaBeadsByDay"
    private static let lifetimeKey = "kpd.japaLifetimeBeads"

    private static var defaults: UserDefaults? {
        #if APP_GROUP_ENABLED
        return UserDefaults(suiteName: PracticeSnapshotStore.appGroupID)
        #else
        return nil
        #endif
    }

    /// Beads counted today, or nil when no shared store exists.
    static func beadsToday(on date: Date = Date()) -> Int? {
        guard let defaults,
              let dict = defaults.dictionary(forKey: byDayKey) as? [String: Int]
        else { return nil }
        return dict[PracticeDay.key(date)]
    }

    /// One bead counted. Returns false when there is no shared store — the
    /// caller then hands the tap to the app instead of pretending.
    @discardableResult
    static func count(on date: Date = Date()) -> Bool {
        guard let defaults else { return false }
        let day = PracticeDay.key(date)
        var dict = (defaults.dictionary(forKey: byDayKey) as? [String: Int]) ?? [:]
        dict[day, default: 0] += 1
        defaults.set(dict, forKey: byDayKey)
        let lifetime = defaults.integer(forKey: lifetimeKey) + 1
        defaults.set(lifetime, forKey: lifetimeKey)
        return true
    }

    /// Lifetime beads, or nil when no shared store exists.
    static func lifetimeBeads() -> Int? {
        guard let defaults else { return nil }
        let beads = defaults.integer(forKey: lifetimeKey)
        return beads > 0 ? beads : nil
    }
}

// MARK: - Day keys
//
// Every part of the app that counts a day — streaks, japa, mood logs, the
// practice tally — must agree on where a day begins and ends, so the format lives
// in one place instead of being rebuilt at each call site.
//
// Deliberately pinned to en_US_POSIX and Gregorian, exactly as AppStore has always
// formatted these keys: every existing streak and mood record was written that way,
// so matching it keeps old data readable. It also avoids the non-Gregorian calendar
// trap, where "yyyy" yields a year offset and would silently create a second,
// parallel set of day keys that never match the first.
enum PracticeDay {
    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func key(_ date: Date = Date()) -> String { formatter.string(from: date) }

    static func isToday(_ dayKey: String) -> Bool { dayKey == key() }
}

// MARK: - Daily sequences
//
// Widgets pre-build a week of timeline entries so that midnight rollover needs no
// refresh budget from WidgetKit. Both widget providers build that week through
// here, which means the sequence the tests exercise is the sequence that ships,
// rather than a second copy of the logic that can drift.
enum DailySequence {
    /// `count` consecutive days, beginning at the start of `date`'s day.
    static func days(from date: Date = Date(), count: Int) -> [Date] {
        guard count > 0 else { return [] }
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)
        return (0..<count).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: start)
        }
    }
}
