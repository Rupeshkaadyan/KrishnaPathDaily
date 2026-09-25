import SwiftUI

// MARK: - My Progress screen (streak, stats, weekly chart — all real data)
//
// The shape of this screen is deliberate. Published research on this category is
// blunt that streak mechanics backfire on a wellness app — Headspace found users
// who missed a single day often quit outright rather than restart — while a plain
// account of what has actually been built keeps people coming back.
//
// So the screen leads with accumulation: time genuinely sat with, days genuinely
// turned up. The streak is still here, because it is real, but it is one tile
// among several rather than the headline. Nothing on this page is estimated, and
// nothing is shown as zero when the honest answer is "not measured yet".
struct ProgressView2: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared

    private var isHi: Bool { lang.current == .hindi }

    // MARK: The lifetime narrative

    /// "4h 12m", or empty when nothing has been measured yet.
    private var timeInvested: String {
        let minutes = store.profile.practiceMinutesLifetime
        guard minutes > 0 else { return "" }
        let hours = minutes / 60, rest = minutes % 60
        return hours > 0 ? "\(hours)h \(rest)m" : "\(rest)m"
    }

    /// Two sentences at most. Written as something said to a person, not a
    /// dashboard, and phrased entirely in terms of what exists — never what is
    /// owed or broken.
    private var narrativeBody: String {
        let p = store.profile
        let days = p.practiceDays.count
        if timeInvested.isEmpty && days == 0 && p.meditations == 0 && p.reflections == 0 {
            return isHi
                ? "यह पृष्ठ आपके अभ्यास की कहानी कहेगा। पहला दिन आज भी हो सकता है।"
                : "This page will tell the story of your practice. The first day can be today."
        }
        var sentences: [String] = []
        if !timeInvested.isEmpty {
            sentences.append(isHi
                ? "आपने \(timeInvested) अपने मन के साथ बिताए हैं।"
                : "You have spent \(timeInvested) sitting with your own mind.")
        }
        if days > 0 {
            sentences.append(isHi
                ? "आप \(days) दिन प्रकट हुए हैं।"
                : "You have shown up on \(days) \(days == 1 ? "day" : "days").")
        }
        return sentences.joined(separator: " ")
    }

    /// The supporting counts, only the ones that are actually non-zero.
    private var narrativeFootnote: String {
        let p = store.profile
        var bits: [String] = []
        if p.meditations > 0 {
            bits.append(isHi ? "\(p.meditations) सत्र"
                             : "\(p.meditations) \(p.meditations == 1 ? "session" : "sessions")")
        }
        if p.malaRoundsLifetime > 0 {
            bits.append(isHi ? "\(p.malaRoundsLifetime) माला चक्कर" : "\(p.malaRoundsLifetime) mala rounds")
        }
        if p.reflections > 0 {
            bits.append(isHi ? "\(p.reflections) प्रतिबिंब"
                             : "\(p.reflections) \(p.reflections == 1 ? "reflection" : "reflections")")
        }
        if !store.savedVerses.isEmpty {
            bits.append(isHi ? "\(store.savedVerses.count) सहेजे श्लोक" : "\(store.savedVerses.count) saved verses")
        }
        return bits.joined(separator: " · ")
    }

    private var narrative: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(isHi ? "आपका अभ्यास" : "Your Practice")
                .font(.custom("Georgia", size: 17).bold())
                .foregroundColor(.adaptiveText)

            Text(narrativeBody)
                .font(.custom("Georgia", size: 15))
                .lineSpacing(5)
                .foregroundColor(.adaptiveText)
                .fixedSize(horizontal: false, vertical: true)

            if !narrativeFootnote.isEmpty {
                Text(narrativeFootnote)
                    .font(.system(size: 11.5))
                    .foregroundColor(.adaptiveSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .padding(.horizontal, 18)
        .accessibilityElement(children: .combine)
    }

    private var weekData: [(day: String, count: Int)] {
        // Journal entries per day for the last 7 days.
        let cal = Calendar.current
        let fmt = DateFormatter()
        fmt.dateFormat = "E"
        var result: [(String, Int)] = []
        for offset in stride(from: 6, through: 0, by: -1) {
            let day = cal.date(byAdding: .day, value: -offset, to: Date())!
            let count = store.journal.filter { cal.isDate($0.date, inSameDayAs: day) }.count
            result.append((fmt.string(from: day), count))
        }
        return result
    }

    private var maxCount: Int { max(1, weekData.map(\.count).max() ?? 1) }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // The narrative leads; the tiles support it.
                narrative
                    .padding(.top, 12)

                // Stat tiles. Time invested replaces "Journal Entries" as the third
                // tile: reflections already appear in the narrative footnote, and how
                // long you have sat with yourself is the more meaningful number.
                HStack(spacing: 12) {
                    statTile(value: "\(store.profile.streakDays)", label: isHi ? "दिन की श्रृंखला" : "Day Streak", icon: "flame.fill", tint: Color(red: 0.85, green: 0.45, blue: 0.20))
                    statTile(value: "\(store.profile.practiceDays.count)", label: isHi ? "अभ्यास के दिन" : "Days Practised", icon: "calendar", tint: .adaptiveGold)
                    statTile(value: timeInvested.isEmpty ? "—" : timeInvested, label: isHi ? "समय" : "Time", icon: "clock.fill", tint: Color(red: 0.35, green: 0.55, blue: 0.40))
                }
                .padding(.horizontal, 18)

                // Practice heatmap — five weeks of showing up, in minutes.
                // Deliberately streak-FREE: rest days render as rest, not gaps.
                PracticeHeatmapCard()
                    .padding(.horizontal, 18)

                // Weekly journal chart
                VStack(alignment: .leading, spacing: 14) {
                    Text(isHi ? "यह सप्ताह" : "This Week")
                        .font(.custom("Georgia", size: 17).bold())
                        .foregroundColor(.adaptiveText)
                    Text(isHi ? "प्रति दिन जर्नल प्रविष्टियाँ" : "Journal entries per day")
                        .font(.system(size: 12))
                        .foregroundColor(.adaptiveSecondary)

                    HStack(alignment: .bottom, spacing: 10) {
                        ForEach(weekData, id: \.day) { d in
                            VStack(spacing: 6) {
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .fill(d.count > 0 ? AnyShapeStyle(Color.adaptiveGold) : AnyShapeStyle(Color.adaptiveHairline))
                                    .frame(height: CGFloat(12 + (CGFloat(d.count) / CGFloat(maxCount)) * 76))
                                Text(d.day)
                                    .font(.system(size: 10, weight: d.count > 0 ? .semibold : .regular))
                                    .foregroundColor(d.count > 0 ? .adaptiveText : .adaptiveSecondary)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 120)
                }
                .padding(18)
                .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.adaptiveCard))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                .padding(.horizontal, 18)

                // Journey milestones
                VStack(alignment: .leading, spacing: 14) {
                    Text(isHi ? "आपकी यात्रा" : "Your Journey")
                        .font(.custom("Georgia", size: 17).bold())
                        .foregroundColor(.adaptiveText)

                    milestone(done: store.profile.streakDays >= 1,
                              title: "First Step", sub: "Open the app and begin")
                    milestone(done: store.profile.reflections >= 1,
                              title: "First Reflection", sub: "Write your first journal entry")
                    milestone(done: store.profile.streakDays >= 3,
                              title: "Three Days Strong", sub: "3-day streak")
                    milestone(done: store.savedVerses.count >= 1,
                              title: "Verse Keeper", sub: "Save a verse to your collection")
                    milestone(done: store.profile.streakDays >= 7,
                              title: "A Full Week", sub: "7-day streak")
                }
                .padding(18)
                .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.adaptiveCard))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                .padding(.horizontal, 18)
                .padding(.bottom, 110)
            }
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle(isHi ? "मेरी प्रगति" : "My Progress")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func statTile(value: String, label: String, icon: String, tint: Color) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle().fill(tint.opacity(0.15)).frame(width: 42, height: 42)
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(tint)
            }
            Text(value)
                .font(.custom("Georgia", size: 22).bold())
                .foregroundColor(.adaptiveText)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.adaptiveSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }

    private func milestone(done: Bool, title: String, sub: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(done ? AnyShapeStyle(Color.adaptiveGold) : AnyShapeStyle(Color.adaptiveHairline))
                    .frame(width: 30, height: 30)
                Image(systemName: done ? "checkmark" : "circle.dotted")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(done ? Color(red: 30/255, green: 24/255, blue: 14/255) : .adaptiveSecondary)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.adaptiveText)
                Text(sub)
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
            }
            Spacer()
        }
    }
}

// MARK: - Practice heatmap
// Five weeks of showing up, coloured by minutes practised. Deliberately
// streak-FREE: a rest day renders as rest (a quiet tile), never as a gap or a
// failure — the research that reshaped this screen found streak mechanics make
// people quit after one missed day.

/// Pure model — unit-tested. A day grid is easy to get subtly wrong (off-by-one
/// on "today", week boundaries, trimming), so the math lives here.
/// (`PracticeDay` is already taken by the shared day-key helper this grid
/// deliberately reuses for its store keys.)
struct HeatmapDay: Equatable {
    var date: Date
    var minutes: Int
    var isFuture: Bool
}

enum PracticeGrid {
    /// The 35 days ending today, oldest first, one entry per day.
    /// `minutesFor` receives `yyyy-MM-dd` keys exactly as the store stores them.
    static func fiveWeeks(today: Date, calendar: Calendar = .current,
                          minutesFor: (String) -> Int) -> [HeatmapDay] {
        let startOfDay = calendar.startOfDay(for: today)
        return (0..<35).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: startOfDay) else { return nil }
            // The shared day-key helper — the same keys the store writes.
            let key = PracticeDay.key(day)
            let isFuture = day > startOfDay
            return HeatmapDay(date: day,
                              minutes: isFuture ? 0 : minutesFor(key),
                              isFuture: isFuture)
        }
    }

    /// 0…1 intensity for a day's minutes, tuned for reading, not comparison.
    static func intensity(minutes: Int) -> Double {
        guard minutes > 0 else { return 0 }
        return min(1, 0.35 + Double(minutes) / 40.0)
    }
}

extension Array {
    /// Splits into consecutive chunks of `size` (last one may be shorter).
    /// Local stand-in for Swift Algorithms' `chunked(into:)` — one dependency
    /// for six lines wasn't worth it.
    func weeksOf(_ size: Int) -> [[Element]] {
        guard size > 0 else { return [self] }
        return stride(from: 0, to: count, by: size).map { Array(self[$0..<Swift.min($0 + size, count)]) }
    }
}

struct PracticeHeatmapCard: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    @State private var selected: HeatmapDay?

    private var isHi: Bool { lang.current == .hindi }

    private var days: [HeatmapDay] {
        PracticeGrid.fiveWeeks(today: Date()) { key in
            store.profile.practiceMinutesByDay[key] ?? 0
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(loc(.heatmapTitle))
                .font(.custom("Georgia", size: 17).bold())
                .foregroundColor(.adaptiveText)
            Text(loc(.heatmapSub))
                .font(.system(size: 12))
                .foregroundColor(.adaptiveSecondary)

            let weeks = days.weeksOf(7)
            VStack(spacing: 5) {
                ForEach(weeks.indices, id: \.self) { week in
                    HStack(spacing: 5) {
                        ForEach(weeks[week].indices, id: \.self) { idx in
                            let day = weeks[week][idx]
                            dayCell(day)
                        }
                    }
                }
            }

            // Legend + selected-day detail
            HStack {
                if let selected {
                    Text(detailText(selected))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.adaptiveText)
                } else {
                    HStack(spacing: 4) {
                        ForEach([0, 4, 10, 25, 60], id: \.self) { m in
                            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                                .fill(cellFill(minutes: m))
                                .frame(width: 12, height: 12)
                        }
                        Text(loc(.heatmapLess))
                            .font(.system(size: 10))
                            .foregroundColor(.adaptiveSecondary)
                        Text(loc(.heatmapMore))
                            .font(.system(size: 10))
                            .foregroundColor(.adaptiveSecondary)
                            .padding(.leading, -2)
                    }
                }
                Spacer()
            }
            .frame(minHeight: 18)
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }

    private func dayCell(_ day: HeatmapDay) -> some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(cellFill(minutes: day.minutes))
            .aspectRatio(1, contentMode: .fit)
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(selected?.date == day.date ? Color.adaptiveGold : .clear, lineWidth: 1.5)
            )
            // Deliberately an early return, not `day.isFuture ? nil : withAnimation(…)`.
            // A ternary that yields nil on one branch needs Void to unify with
            // Void?, which the Xcode 27 toolchain accepted and Xcode 26.6 rejected
            // outright: "'nil' cannot be used in context expecting type 'Void'" —
            // that difference failed the first CI run. This form is valid on both.
            .onTapGesture {
                guard !day.isFuture else { return }
                withAnimation(.easeOut(duration: 0.2)) { selected = day }
            }
            .accessibilityLabel(accessibilityText(day))
    }

    private func cellFill(minutes: Int) -> Color {
        guard minutes > 0 else { return Color.adaptiveHairline.opacity(0.5) }
        return Color.adaptiveGold.opacity(0.25 + 0.65 * PracticeGrid.intensity(minutes: minutes))
    }

    private func detailText(_ day: HeatmapDay) -> String {
        let cal = Calendar.current
        let df = DateFormatter()
        df.locale = Locale.current
        df.dateFormat = isHi ? "d MMM" : "MMM d"
        let label = df.string(from: day.date)
        if day.minutes > 0 {
            return isHi ? "\(label): \(day.minutes) मिनट अभ्यास" : "\(label): \(day.minutes) min of practice"
        }
        return cal.isDateInToday(day.date)
            ? loc(.heatmapTodayNotYet)
            : String(format: isHi ? "%@: आराम का दिन" : "%@: a rest day", label)
    }

    private func accessibilityText(_ day: HeatmapDay) -> String {
        day.isFuture ? "" : detailText(day)
    }
}
