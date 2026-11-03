import SwiftUI

// MARK: - Sixty seconds, when something is heavy
//
// The mood picker answers "how do you feel?" with a verse to read. This answers
// "I can't right now" with something to *do*: one verse from that feeling's own
// pool, three slow breaths, and the verse's own small step. Sixty seconds, then
// back to the day — and it counts as practice, because it is.
enum ResetPractice {
    /// The six feelings that actually stop a day. Peaceful / Grateful / Excited
    /// live in the mood picker; they are not what this door is for.
    static let heavyMoods = ["Angry", "Worried", "Overwhelmed", "Sad", "Tired", "Lost"]

    /// Rotates through that mood's authored pool by day, so the same feeling does
    /// not always get the same verse — and returns nil only for a mood the app has
    /// no pool for, never a made-up verse.
    static func verse(mood: String, on date: Date = Date()) -> GitaVerse? {
        guard let pool = gitaVersesByMood[mood], !pool.isEmpty else { return nil }
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        return pool[day % pool.count]
    }
}

struct ResetPracticeView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    @State private var mood: String?
    @State private var verse: GitaVerse?
    @State private var breathPhase: Int = 0   // 0 in, 1 out; 2 = finished
    @State private var breathScale: CGFloat = 0.72
    @State private var breathTask: Task<Void, Never>?

    private var moods: [MoodItem] {
        ResetPractice.heavyMoods.compactMap { key in MoodItem.all.first { $0.id == key } }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if verse == nil { picker } else { practice }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 40)
            }
            .background(Color.adaptiveBackground.ignoresSafeArea())
            .navigationTitle(isHi ? "साठ सेकंड" : "Sixty seconds")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(isHi ? "बंद" : "Close") { dismiss() }
                        .foregroundColor(.adaptiveGold)
                }
            }
        }
        .onDisappear { breathTask?.cancel() }
    }

    // MARK: Pick

    private var picker: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(isHi ? "अभी क्या भारी है?" : "What's heavy right now?")
                .font(.custom("Georgia", size: 24).bold())
                .foregroundColor(.adaptiveText)
                .accessibilityIdentifier("reset-question")
            Text(isHi ? "कोई सलाह नहीं, कोई फॉर्म नहीं — एक श्लोक, तीन साँसें, एक कदम।"
                      : "No advice, no form — one verse, three breaths, one step.")
                .font(.system(size: 13))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(moods) { item in
                    Button {
                        Haptics.tap()
                        begin(with: item)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: item.iconName)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(item.tint)
                            Text(isHi ? item.titleHi : item.titleEn)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.adaptiveText)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.adaptiveCard))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                    }
                    .buttonStyle(SmoothPressStyle())
                    .accessibilityIdentifier("reset-mood-\(item.id)")
                }
            }
        }
    }

    // MARK: Practice

    private var practice: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let verse {
                VStack(alignment: .leading, spacing: 10) {
                    Text(verse.ref)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.adaptiveGold)
                    Text(verse.sanskrit)
                        .font(.custom("Georgia", size: 17))
                        .foregroundColor(.adaptiveText)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(isHi ? verse.hindi : verse.english)
                        .font(.system(size: 14))
                        .foregroundColor(.adaptiveText.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("reset-verse")
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
            }

            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.adaptiveGold.opacity(0.12))
                        .frame(width: 120, height: 120)
                        .scaleEffect(breathScale)
                    Text(breathLabel)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.adaptiveGold)
                        .accessibilityIdentifier("reset-breath")
                }
                .frame(height: 130)
                Text(isHi ? "तीन धीमी साँसें। बस इतना।" : "Three slow breaths. That's all.")
                    .font(.system(size: 12))
                    .foregroundColor(.adaptiveSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)

            if let verse {
                let step = isHi ? verse.actionHi : verse.action
                if !step.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(isHi ? "एक कदम" : "One step")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.adaptiveGold)
                        Text(step)
                            .font(.system(size: 13))
                            .foregroundColor(.adaptiveText)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("reset-step")
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                }
            }

            Button {
                Haptics.success()
                store.notePractice()
                ToastCenter.shared.show(isHi ? "साठ सेकंड तुम्हारे।" : "Sixty seconds, done.")
                dismiss()
            } label: {
                Text(isHi ? "पूरा हुआ" : "Done")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(Capsule().fill(Color.adaptiveGold))
            }
            .buttonStyle(SmoothPressStyle())
            .accessibilityIdentifier("reset-done")
        }
    }

    private var breathLabel: String {
        switch breathPhase {
        case 0: return isHi ? "साँस लें" : "Breathe in"
        case 1: return isHi ? "छोड़ें" : "Breathe out"
        default: return isHi ? "ठहरो" : "Stay here"
        }
    }

    private func begin(with item: MoodItem) {
        guard let v = ResetPractice.verse(mood: item.id) else { return }
        mood = item.id
        withAnimation(.easeOut(duration: 0.3)) { verse = v }
        startBreathing()
    }

    /// Three in-and-out cycles, then the ring settles. No countdown pressure and
    /// no gating: the finish button is available the whole time.
    private func startBreathing() {
        breathTask?.cancel()
        breathTask = Task { @MainActor in
            for cycle in 0..<3 {
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 4)) {
                    breathPhase = 0
                    breathScale = 1.0
                }
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 5)) {
                    breathPhase = 1
                    breathScale = 0.72
                }
                try? await Task.sleep(nanoseconds: 5_000_000_000)
                if cycle == 2 {
                    guard !Task.isCancelled else { return }
                    breathPhase = 2
                }
            }
        }
    }
}
