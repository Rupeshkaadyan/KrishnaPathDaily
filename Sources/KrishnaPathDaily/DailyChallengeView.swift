import SwiftUI

// MARK: - One question set a day, the same for everyone
//
// The bank is twelve questions, one per documented verse, and the day's three
// are chosen by a seeded generator from the day key — so every device shows the
// same challenge on the same date, and re-opening the screen mid-question shows
// the same option order instead of reshuffling under the reader's finger.
enum ChallengePresentation {
    /// Options in this day's order, plus where the right answer landed.
    static func options(for question: ChallengeQuestion,
                        dayKey: String) -> (options: [String], correctPosition: Int) {
        var generator = ChallengeDayGenerator(seed: ChallengeBank.numericDaySeed("\(dayKey)-\(question.id)"))
        let order = Array(question.options.indices).shuffled(using: &generator)
        let options = order.map { question.options[$0] }
        let correct = order.firstIndex(of: question.correctIndex) ?? question.correctIndex
        return (options, correct)
    }

    /// Pro: the questions today's daily set left out, in a stable order.
    /// Practice is real content from the same bank — never scored, never a
    /// streak change, so it can't be mistaken for the daily challenge.
    static func practiceSet(dayKey: String, excluding daily: [ChallengeQuestion],
                            limit: Int = 5) -> [ChallengeQuestion] {
        let dailyIDs = Set(daily.map(\.id))
        var generator = ChallengeDayGenerator(seed: ChallengeBank.numericDaySeed("\(dayKey)-practice"))
        let pool = ChallengeBank.all.filter { !dailyIDs.contains($0.id) }.shuffled(using: &generator)
        return Array(pool.prefix(max(limit, 0)))
    }
}

struct DailyChallengeView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    @State private var dayKey = PracticeDay.key()
    @State private var questions: [ChallengeQuestion] = []
    @State private var selections: [String: Int] = [:]          // question id -> chosen position
    @State private var finished = false
    @State private var earnedCorrect = 0
    @State private var showingShare = false

    // Practice round (Pro)
    @State private var practiceQuestions: [ChallengeQuestion] = []
    @State private var practiceSelections: [String: Int] = [:]
    @State private var practiceOpen = false

    private var isPro: Bool { PaywallStore.shared.isPro }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    if finished || !store.canTakeTodaysChallenge {
                        summary
                    } else if practiceOpen {
                        practiceRound
                    } else {
                        dailyRound
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 40)
            }
            .background(Color.adaptiveBackground.ignoresSafeArea())
            .navigationTitle(isHi ? "आज की चुनौती" : "Daily challenge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(isHi ? "बंद" : "Close") { dismiss() }
                        .foregroundColor(.adaptiveGold)
                }
            }
        }
        .onAppear(perform: load)
        .sheet(isPresented: $showingShare) {
            ShareCardActivityView(items: [shareText])
        }
    }

    /// Today's score, from the stored result when there is one.
    private var todayScore: Int {
        store.challengeState.results.first { $0.day == dayKey }?.correctCount ?? earnedCorrect
    }

    private var shareText: String {
        ChallengeShare.text(dayKey: dayKey,
                            correct: todayScore,
                            total: questions.isEmpty ? 3 : questions.count,
                            streak: store.challengeState.streak)
    }

    private var shareButton: some View {
        Button {
            Haptics.tap()
            showingShare = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "square.and.arrow.up")
                    .accessibilityLabel(isHi ? "परिणाम साझा करें" : "Share your result")
                    .font(.system(size: 13, weight: .semibold))
                Text(isHi ? "परिणाम साझा करें" : "Share result")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.adaptiveGold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.adaptiveGold.opacity(0.10)))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityIdentifier("challenge-share")
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(isHi ? "चुनौती" : "DAILY GITA CHALLENGE")
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.4)
                .foregroundColor(.adaptiveGold)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(isHi ? "तीन श्लोक, तीन प्रश्न" : "Three verses, three questions")
                    .font(.custom("Georgia", size: 22).bold())
                    .foregroundColor(.adaptiveText)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 6)
                if store.challengeState.streak > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 11, weight: .semibold))
                        Text("\(store.challengeState.streak)")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundColor(.adaptiveGold)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.adaptiveGold.opacity(0.12)))
                    .accessibilityIdentifier("challenge-streak")
                }
            }
            Text(isHi ? "हर दिन एक ही प्रश्न-समूह, सबके लिए एक जैसा।"
                      : "One set a day, the same for everyone. Answers you can check against the verse.")
                .font(.system(size: 13))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Daily round

    private var dailyRound: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(questions.enumerated()), id: \.element.id) { index, question in
                questionCard(
                    question: question,
                    index: index,
                    selection: selections[question.id],
                    identifierPrefix: "challenge",
                    onSelect: { position in answer(question, position: position) })
            }
            finishButton
        }
    }

    private var answeredCount: Int { selections.count }

    private var correctSoFar: Int {
        questions.reduce(0) { total, question in
            guard let chosen = selections[question.id] else { return total }
            return total + (chosen == ChallengePresentation.options(for: question, dayKey: dayKey).correctPosition ? 1 : 0)
        }
    }

    private var finishButton: some View {
        VStack(spacing: 8) {
            Button {
                guard answeredCount == questions.count else { return }
                Haptics.celebrate()
                store.completeToday(correctCount: correctSoFar, answers: questions.map { selections[$0.id] ?? 0 })
                earnedCorrect = correctSoFar
                withAnimation(.easeOut(duration: 0.3)) { finished = true }
            } label: {
                Text(answeredCount == questions.count
                     ? (isHi ? "आज की चुनौती पूरी करें" : "Finish today's challenge")
                     : (isHi ? "\(questions.count - answeredCount) बाकी" : "\(questions.count - answeredCount) left"))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(Capsule().fill(answeredCount == questions.count ? Color.adaptiveGold : Color.adaptiveGold.opacity(0.45)))
            }
            .buttonStyle(SmoothPressStyle())
            .disabled(answeredCount != questions.count)
            .accessibilityIdentifier("challenge-finish")
            Text(isHi ? "उत्तर देने पर सही विकल्प दिख जाएगा।" : "The right option is shown as you answer.")
                .font(.system(size: 11))
                .foregroundColor(.adaptiveSecondary)
        }
        .padding(.top, 4)
    }

    // MARK: Summary

    private var summary: some View {
        let state = store.challengeState
        let todayScore = state.results.first { $0.day == dayKey }?.correctCount ?? earnedCorrect
        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                Text(isHi ? "आज पूरा हुआ" : "Today, complete")
                    .font(.custom("Georgia", size: 20).bold())
                    .foregroundColor(.adaptiveText)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(todayScore)")
                        .font(.custom("Georgia", size: 40).bold())
                        .foregroundColor(.adaptiveGold)
                    Text(isHi ? "/ ३ सही" : "of \(questions.isEmpty ? 3 : questions.count) correct")
                        .font(.system(size: 13))
                        .foregroundColor(.adaptiveSecondary)
                }
                Text(isHi ? "कल नया सेट आएगा।" : "A new set arrives tomorrow — one challenge a day, always free.")
                    .font(.system(size: 13))
                    .foregroundColor(.adaptiveSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
            .accessibilityIdentifier("challenge-summary")

            progressCard(state)
            shareButton
            practiceSection

            Button {
                dismiss()
            } label: {
                Text(isHi ? "ठीक है" : "Done")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.adaptiveText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(Capsule().stroke(Color.adaptiveHairline, lineWidth: 1))
            }
            .buttonStyle(SmoothPressStyle())
            .accessibilityIdentifier("challenge-done")
        }
    }

    private func progressCard(_ state: ChallengeState) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(isHi ? "अब तक" : "So far")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.adaptiveGold)
            HStack(spacing: 22) {
                stat(value: "\(state.streak)", label: isHi ? "दिन की लय" : "day streak")
                stat(value: "\(state.results.count)", label: isHi ? "चुनौतियाँ" : "challenges")
                stat(value: String(format: "%.1f", state.averageCorrect), label: isHi ? "औसत" : "avg correct")
            }
            if let best = state.bestDay {
                Text(isHi ? "सबसे अच्छा दिन: \(best.correctCount) सही" : "Best day: \(best.correctCount) correct")
                    .font(.system(size: 12))
                    .foregroundColor(.adaptiveSecondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }

    private func stat(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.custom("Georgia", size: 20).bold())
                .foregroundColor(.adaptiveText)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.adaptiveSecondary)
        }
    }

    // MARK: Practice (Pro)

    private var practiceSection: some View {
        Button {
            if isPro {
                startPractice()
            } else {
                PaywallStore.shared.requestPaywall(reason: .challengePacks)
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isPro ? "square.stack.3d.up.fill" : "lock.fill")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.adaptiveGold)
                VStack(alignment: .leading, spacing: 3) {
                    Text(isHi ? "अभ्यास पैक" : "Practice pack")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.adaptiveText)
                    Text(isHi ? "आज छूटे प्रश्न — अंक में नहीं गिने जाते।"
                              : "The questions today's set left out. Practice is never scored.")
                        .font(.system(size: 12))
                        .foregroundColor(.adaptiveSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                if !isPro {
                    Text(isHi ? "प्रो" : "Pro")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.adaptiveGold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.adaptiveGold.opacity(0.12)))
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityIdentifier("challenge-practice")
    }

    private var practiceRound: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(isHi ? "अभ्यास · अंक नहीं" : "Practice · not scored")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
                Spacer(minLength: 0)
                Button(isHi ? "वापस" : "Back") {
                    withAnimation(.easeOut(duration: 0.2)) { practiceOpen = false }
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.adaptiveSecondary)
            }
            if practiceQuestions.isEmpty {
                Text(isHi ? "आज के लिए कोई अतिरिक्त प्रश्न नहीं बचा।"
                          : "No extra questions are left in today's pool.")
                    .font(.system(size: 13))
                    .foregroundColor(.adaptiveSecondary)
            } else {
                ForEach(Array(practiceQuestions.enumerated()), id: \.element.id) { index, question in
                    questionCard(
                        question: question,
                        index: index,
                        selection: practiceSelections[question.id],
                        identifierPrefix: "practice",
                        onSelect: { position in
                            guard practiceSelections[question.id] == nil else { return }
                            let correct = ChallengePresentation.options(for: question, dayKey: dayKey).correctPosition
                            practiceSelections[question.id] = position
                            if position == correct { Haptics.success() } else { Haptics.warning() }
                        })
                }
            }
        }
    }

    private func startPractice() {
        practiceQuestions = ChallengePresentation.practiceSet(dayKey: dayKey, excluding: questions)
        withAnimation(.easeOut(duration: 0.25)) { practiceOpen = true }
    }

    // MARK: Question card

    private func questionCard(question: ChallengeQuestion,
                              index: Int,
                              selection: Int?,
                              identifierPrefix: String,
                              onSelect: @escaping (Int) -> Void) -> some View {
        let presented = ChallengePresentation.options(for: question, dayKey: dayKey)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text("\(index + 1)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
                    .frame(width: 18, height: 18)
                    .background(Circle().fill(Color.adaptiveGold.opacity(0.12)))
                Text(question.verseRef)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
                Spacer(minLength: 0)
            }
            Text(question.prompt)
                .font(.custom("Georgia", size: 16))
                .foregroundColor(.adaptiveText)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 8) {
                ForEach(Array(presented.options.enumerated()), id: \.offset) { position, option in
                    optionRow(
                        option: option,
                        position: position,
                        correctPosition: presented.correctPosition,
                        selection: selection,
                        identifier: "\(identifierPrefix)-option-\(question.id)-\(position)",
                        onSelect: { onSelect(position) })
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .accessibilityIdentifier("\(identifierPrefix)-question-\(question.id)")
    }

    private func optionRow(option: String,
                           position: Int,
                           correctPosition: Int,
                           selection: Int?,
                           identifier: String,
                           onSelect: @escaping () -> Void) -> some View {
        let answered = selection != nil
        let isCorrect = position == correctPosition
        let chosen = selection == position
        // Before answering: quiet rows. After: the right answer is always shown,
        // so a wrong tap teaches the verse instead of only scoring it.
        let tint: Color = answered && isCorrect ? Color.green
            : answered && chosen ? Color.red
            : Color.adaptiveHairline
        let fill: Color = answered && isCorrect ? Color.green.opacity(0.10)
            : answered && chosen ? Color.red.opacity(0.10)
            : Color.adaptiveBackground
        return Button {
            guard !answered else { return }
            onSelect()
        } label: {
            HStack(alignment: .top, spacing: 8) {
                Text(option)
                    .font(.system(size: 13))
                    .foregroundColor(.adaptiveText)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if answered && (isCorrect || chosen) {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(tint)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(tint, lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .disabled(answered)
        .accessibilityIdentifier(identifier)
    }

    // MARK: Load + answer

    private func load() {
        guard questions.isEmpty else { return }
        dayKey = PracticeDay.key()
        questions = ChallengeBank.questions()
    }

    private func answer(_ question: ChallengeQuestion, position: Int) {
        guard selections[question.id] == nil else { return }
        let correct = ChallengePresentation.options(for: question, dayKey: dayKey).correctPosition
        selections[question.id] = position
        if position == correct { Haptics.success() } else { Haptics.warning() }
    }
}
