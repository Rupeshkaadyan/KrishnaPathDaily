import SwiftUI

// MARK: - My Progress screen (streak, stats, weekly chart — all real data)
struct ProgressView2: View {
    @ObservedObject private var store = AppStore.shared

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
                // Stat tiles
                HStack(spacing: 12) {
                    statTile(value: "\(store.profile.streakDays)", label: "Day Streak", icon: "flame.fill", tint: Color(red: 0.85, green: 0.45, blue: 0.20))
                    statTile(value: "\(store.profile.reflections)", label: "Journal Entries", icon: "book.closed.fill", tint: .adaptiveGold)
                    statTile(value: "\(store.savedVerses.count)", label: "Saved Verses", icon: "bookmark.fill", tint: Color(red: 0.35, green: 0.55, blue: 0.40))
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)

                // Weekly journal chart
                VStack(alignment: .leading, spacing: 14) {
                    Text("This Week")
                        .font(.custom("Georgia", size: 17).bold())
                        .foregroundColor(.adaptiveText)
                    Text("Journal entries per day")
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
                    Text("Your Journey")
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
        .navigationTitle("My Progress")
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
