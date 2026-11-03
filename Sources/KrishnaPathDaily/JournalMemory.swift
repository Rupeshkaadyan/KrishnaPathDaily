import SwiftUI

// MARK: - Your own words, coming back
//
// Writing in a journal is only worth the effort if it is ever read again. A month
// later the app hands you back a line you wrote — no commentary, no advice, just
// your own sentence from a harder week. This is the cheapest thing an app can do
// that actually feels like care, and it costs no content at all.
enum JournalMemory {
    /// A line from at least four weeks back, nearest to a month; otherwise one
    /// from at least a week back; otherwise nothing. Deterministic for a given
    /// set of entries and date, so it is testable without a clock.
    static func pick(from entries: [JournalEntry], now: Date = Date(), calendar: Calendar = .current) -> JournalEntry? {
        let written = entries.filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        guard !written.isEmpty else { return nil }

        let startOfNow = calendar.startOfDay(for: now)
        let scored: [(entry: JournalEntry, age: Int)] = written.compactMap { entry in
            let day = calendar.startOfDay(for: entry.date)
            guard day <= startOfNow else { return nil }   // never resurface a future entry
            let age = calendar.dateComponents([.day], from: day, to: startOfNow).day ?? 0
            return (entry, age)
        }

        if let month = scored.filter({ $0.age >= 28 }).min(by: { abs($0.age - 30) < abs($1.age - 30) }) {
            return month.entry
        }
        if let week = scored.filter({ $0.age >= 7 }).min(by: { abs($0.age - 7) < abs($1.age - 7) }) {
            return week.entry
        }
        return nil
    }

    static func label(for ageInDays: Int, isHindi: Bool) -> String {
        if ageInDays >= 330 { return isHindi ? "लगभग एक साल पहले तुमने लिखा" : "About a year ago you wrote" }
        if ageInDays >= 28 {
            let months = max(1, ageInDays / 30)
            return isHindi ? "\(months) महीने पहले तुमने लिखा" : "\(months) month\(months == 1 ? "" : "s") ago you wrote"
        }
        let weeks = max(1, ageInDays / 7)
        return isHindi ? "\(weeks) हफ़्ते पहले तुमने लिखा" : "\(weeks) week\(weeks == 1 ? "" : "s") ago you wrote"
    }
}

struct JournalMemoryCard: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }
    @State private var showing = false

    private var entry: JournalEntry? { JournalMemory.pick(from: store.journal) }

    private var age: Int {
        guard let entry else { return 0 }
        return Calendar.current.dateComponents([.day],
                                              from: Calendar.current.startOfDay(for: entry.date),
                                              to: Calendar.current.startOfDay(for: Date())).day ?? 0
    }

    var body: some View {
        if let entry {
            Button {
                Haptics.soft()
                showing = true
            } label: {
                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 7) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: 11))
                            .foregroundColor(.adaptiveGold)
                        Text(JournalMemory.label(for: age, isHindi: isHi))
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.adaptiveGold)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.adaptiveGold.opacity(0.7))
                    }
                    Text("“\(entry.text.trimmingCharacters(in: .whitespacesAndNewlines))”")
                        .font(.custom("Georgia", size: 14).italic())
                        .foregroundColor(.adaptiveText)
                        .lineLimit(3)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("home-memory-text")
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.adaptiveCard))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.adaptiveGold.opacity(0.28), lineWidth: 1))
            }
            .buttonStyle(SmoothPressStyle())
            .accessibilityIdentifier("home-memory")
            .sheet(isPresented: $showing) {
                memorySheet(entry)
            }
        }
    }

    private func memorySheet(_ entry: JournalEntry) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(entry.date.formatted(date: .long, time: .omitted))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.adaptiveGold)
                    if let mood = entry.mood, !mood.isEmpty {
                        Text(isHi ? "उस दिन: \(mood)" : "That day: \(mood)")
                            .font(.system(size: 12))
                            .foregroundColor(.adaptiveSecondary)
                    }
                    Text(entry.text)
                        .font(.custom("Georgia", size: 17))
                        .foregroundColor(.adaptiveText)
                        .fixedSize(horizontal: false, vertical: true)
                    if !entry.gratitude.isEmpty {
                        Text(isHi ? "कृतज्ञता: \(entry.gratitude)" : "Grateful: \(entry.gratitude)")
                            .font(.system(size: 13))
                            .foregroundColor(.adaptiveSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color.adaptiveBackground.ignoresSafeArea())
            .navigationTitle(isHi ? "तुम्हारी पंक्ति" : "Your line")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isHi ? "बंद" : "Close") { showing = false }
                        .foregroundColor(.adaptiveGold)
                }
            }
        }
    }
}
