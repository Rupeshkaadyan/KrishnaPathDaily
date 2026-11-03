import SwiftUI

// MARK: - The day's session
//
// One screen, two halves: morning (read, sit, act) and evening (one line about
// the day). This is what the path is for — you open the app to *continue*, and
// the only thing it ever asks of you is today.
struct TodayPathView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var path = PathStore.shared
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    @State private var showBreath = false
    @State private var eveningLine = ""
    @FocusState private var eveningFocused: Bool
    /// The day this visit is about, captured when the screen opens.
    ///
    /// `path.currentDay` advances the moment a session is marked, and a screen that
    /// silently jumps to the next day while the user is still looking at it takes
    /// the evening half out from under them. The day stays put here; the next one
    /// is a fresh visit.
    @State private var sessionDay: Int?
    @ScaledMetric(relativeTo: .body) private var dayCircle: CGFloat = 44

    private var day: Int { sessionDay ?? path.currentDay }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if path.isCompleted {
                        finishedCard
                    } else if !path.hasStarted {
                        introCard
                    } else {
                        header
                        verseCard
                        practiceCard
                        eveningCard
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .background(Color.adaptiveBackground.ignoresSafeArea())
            .onAppear { if sessionDay == nil { sessionDay = path.currentDay } }
            // A half-written line is not something a stray downward swipe should
            // throw away: the sheet only closes by drag once the field is empty.
            .interactiveDismissDisabled(!eveningLine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .navigationTitle(isHi ? "आज का अभ्यास" : "Today's practice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isHi ? "बंद" : "Done") { dismiss() }
                        .foregroundColor(.adaptiveGold)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .sheet(isPresented: $showBreath) {
                MeditationView(startMinutes: 3) {
                    withAnimation(.easeOut(duration: 0.3)) { path.markMorningDone(day: day) }
                }
            }
        }
    }

    // MARK: Header — always says which day, never how far behind

    private var header: some View {
        let model = SadhanaPath.day(day)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Text(isHi ? "दिन \(model.day) / 21" : "Day \(model.day) of 21")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.adaptiveGold.opacity(0.13)))
                    .accessibilityIdentifier("today-path-day")
                Spacer()
                if path.showWelcomeBack {
                    Text(isHi ? "फिर से स्वागत है" : "Welcome back")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.adaptiveSecondary)
                }
            }
            Text(isHi ? model.titleHi : model.titleEn)
                .font(.custom("Georgia", size: 26).bold())
                .foregroundColor(.adaptiveText)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("today-path-title")
            Text(isHi ? model.promiseHi : model.promiseEn)
                .font(.system(size: 14))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
            progressLine
        }
    }

    private var progressLine: some View {
        VStack(alignment: .leading, spacing: 5) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.adaptiveHairline)
                    Capsule()
                        .fill(LinearGradient(colors: [Color.adaptiveGold.opacity(0.75), Color.adaptiveGold],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(4, geo.size.width * path.progress))
                }
            }
            .frame(height: 5)
            Text(isHi ? "\(path.finishedDays) दिन पूरे" : "\(path.finishedDays) of 21 days finished")
                .font(.system(size: 11))
                .foregroundColor(.adaptiveSecondary)
        }
    }

    // MARK: Verse

    private var verseCard: some View {
        let verse = SadhanaPath.verse(for: SadhanaPath.day(day))
        return VStack(alignment: .leading, spacing: 12) {
            Text(verse.ref)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.adaptiveGold)
            Text(verse.sanskrit)
                .font(.custom("Georgia", size: 17))
                .foregroundColor(.adaptiveText)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("today-path-sanskrit")
            Text(isHi ? verse.hindi : verse.english)
                .font(.system(size: 14))
                .foregroundColor(.adaptiveText.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
            let why = isHi ? verse.whyHi : verse.why
            if !why.isEmpty {
                Divider().background(Color.adaptiveHairline)
                Text(isHi ? "क्यों मायने रखता है" : "Why this matters")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
                Text(why)
                    .font(.system(size: 13))
                    .foregroundColor(.adaptiveSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }

    // MARK: Practice — the sit, then the step

    private var practiceCard: some View {
        let verse = SadhanaPath.verse(for: SadhanaPath.day(day))
        let action = isHi ? verse.actionHi : verse.action
        let done = path.isMorningDone(day)
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "wind")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
                Text(isHi ? "तीन मिनट की साँस" : "Three quiet minutes")
                    .font(.custom("Georgia", size: 16).bold())
                    .foregroundColor(.adaptiveText)
                Spacer()
                if done {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.adaptiveGold)
                }
            }
            Button {
                Haptics.tap()
                showBreath = true
            } label: {
                Text(done ? (isHi ? "फिर से बैठें" : "Sit again") : (isHi ? "बैठना शुरू करें" : "Begin the three minutes"))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color.adaptiveGold))
            }
            .buttonStyle(SmoothPressStyle())
            .accessibilityIdentifier("today-path-sit")

            if !action.isEmpty {
                Divider().background(Color.adaptiveHairline)
                Text(isHi ? "आज का एक छोटा कदम" : "One small step today")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
                Text(action)
                    .font(.system(size: 13))
                    .foregroundColor(.adaptiveText)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("today-path-step")
                if !done {
                    Button {
                        Haptics.success()
                        withAnimation(.easeOut(duration: 0.3)) { path.markMorningDone(day: day) }
                    } label: {
                        Text(isHi ? "यह मैंने किया" : "I did this today")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.adaptiveGold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Capsule().stroke(Color.adaptiveGold, lineWidth: 1))
                    }
                    .buttonStyle(SmoothPressStyle())
                    .accessibilityIdentifier("today-path-step-done")
                }
            }
            if done {
                Text(isHi ? "आज का अभ्यास पूरा। शाम को एक पंक्ति लिखें।" : "Today's session is done. One line tonight closes the day.")
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }

    // MARK: Evening

    /// The day whose line is still owed tonight, or `nil` when there is nothing to
    /// close.
    ///
    /// Two cases, and the second is the one that used to be lost: the day on screen
    /// once its own morning is done, and otherwise the day finished earlier today
    /// (`eveningTarget`) — so a session sat this morning can still be closed tonight
    /// after the app has moved on to the next day.
    private var eveningDay: Int? {
        if path.isMorningDone(day) { return day }
        return path.eveningTarget
    }

    @ViewBuilder
    private var eveningCard: some View {
        if let target = eveningDay {
            eveningCard(for: target)
        } else {
            lockedEveningCard
        }
    }

    private var lockedEveningCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "moon.stars")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
                Text(isHi ? "शाम की एक पंक्ति" : "One line tonight")
                    .font(.custom("Georgia", size: 16).bold())
                    .foregroundColor(.adaptiveText)
                Spacer()
            }
            Text(isHi ? "पहले आज का अभ्यास पूरा करें।" : "Finish today's session first.")
                .font(.system(size: 12))
                .foregroundColor(.adaptiveSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }

    private func eveningCard(for target: Int) -> some View {
        let done = path.isEveningDone(target)
        let owesAnEarlierDay = target != day
        let title: String = owesAnEarlierDay
            ? (isHi ? "दिन \(target) · शाम की एक पंक्ति" : "Day \(target) · one line tonight")
            : (isHi ? "शाम की एक पंक्ति" : "One line tonight")
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: done ? "moon.stars.fill" : "moon.stars")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
                Text(title)
                    .font(.custom("Georgia", size: 16).bold())
                    .foregroundColor(.adaptiveText)
                Spacer()
                if done {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(.adaptiveGold)
                }
            }
            if done {
                Text(isHi ? "आज की पंक्ति सुरक्षित है।" : "Tonight's line is saved in your journal.")
                    .font(.system(size: 12))
                    .foregroundColor(.adaptiveSecondary)
            } else {
                Text(isHi ? "आज क्या भला हुआ — एक पंक्ति।" : "What was good today — one line.")
                    .font(.system(size: 12))
                    .foregroundColor(.adaptiveSecondary)
                TextField(isHi ? "एक पंक्ति…" : "One line…", text: $eveningLine)
                    .font(.system(size: 14))
                    .foregroundColor(.adaptiveText)
                    .padding(11)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.adaptiveBackground))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                    .focused($eveningFocused)
                    .submitLabel(.done)
                    .onSubmit { saveEvening(for: target) }
                    .accessibilityIdentifier("today-path-evening-field")
                Button {
                    saveEvening(for: target)
                } label: {
                    Text(isHi ? "सहेजें" : "Save the line")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(eveningLine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .adaptiveSecondary : .adaptiveGold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Capsule().stroke(Color.adaptiveHairline, lineWidth: 1))
                }
                .buttonStyle(SmoothPressStyle())
                .disabled(eveningLine.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityIdentifier("today-path-evening-save")
            }
            if done && !owesAnEarlierDay && !path.isCompleted {
                Text(isHi
                     ? "दिन \(target) पूरा। अगले दिन का रास्ता कल खुलता है।"
                     : "Day \(target) is complete. The next day opens tomorrow — or now, if you'd rather.")
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .animation(.easeOut(duration: 0.25), value: done)
    }

    /// One place for the evening write: both the button and the keyboard's Done go
    /// through here, so a line can never be saved for one day and marked for another.
    private func saveEvening(for target: Int) {
        let line = eveningLine.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !line.isEmpty else { return }
        eveningFocused = false
        Haptics.success()
        store.addJournal(JournalEntry(text: line))
        path.markEveningDone(day: target)
        eveningLine = ""
    }

    // MARK: First run and completion

    private var introCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: "sunrise.fill")
                .font(.system(size: 28))
                .foregroundColor(.adaptiveGold)
            Text(isHi ? "इक्कीस दिन, रोज़ एक श्लोक" : "Twenty-one days, one verse a day")
                .font(.custom("Georgia", size: 26).bold())
                .foregroundColor(.adaptiveText)
                .fixedSize(horizontal: false, vertical: true)
            Text(isHi
                 ? "हर दिन: एक श्लोक, तीन मिनट की साँस, और एक छोटा कदम। दिन बीत जाएँ तो कोई हर्ज नहीं — रास्ता तुम्हारा इंतज़ार करता है।"
                 : "Each day: one verse, three quiet minutes, and one small step. Miss a day and nothing breaks — the path simply waits for you.")
                .font(.system(size: 13))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Haptics.success()
                path.start()
            } label: {
                Text(isHi ? "दिन १ शुरू करें" : "Begin day 1")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(Capsule().fill(Color.adaptiveGold))
            }
            .buttonStyle(SmoothPressStyle())
            .accessibilityIdentifier("today-path-start")
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }

    private var finishedCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("🪷").font(.system(size: 30))
            Text(isHi ? "इक्कीस दिन पूरे" : "Twenty-one days, finished")
                .font(.custom("Georgia", size: 26).bold())
                .foregroundColor(.adaptiveText)
            Text(isHi
                 ? "यह पूरा रास्ता तुम्हारे पास है — \(store.journal.count) पंक्तियाँ तुम्हारे अपने शब्दों में। फिर से चलना चाहें तो रास्ता तैयार है।"
                 : "The whole road is behind you — \(store.journal.count) lines in your own words. Walk it again whenever you like.")
                .font(.system(size: 13))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("today-path-complete")
            Button {
                Haptics.success()
                path.restart()
            } label: {
                Text(isHi ? "फिर से शुरू करें" : "Walk it again")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Capsule().stroke(Color.adaptiveGold, lineWidth: 1))
            }
            .buttonStyle(SmoothPressStyle())
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }
}

// MARK: - Home's front door to the path
//
// The one card that changes what the app is: instead of "here is a library", it
// says "here is where you are". Sits next to the mood question, above the jar.
struct PathHomeCard: View {
    @ObservedObject private var path = PathStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }
    var open: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            open()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(Color(red: 0.99, green: 0.87, blue: 0.58).opacity(0.16))
                    Image(systemName: path.isCompleted ? "checkmark.seal.fill" : "sunrise.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color(red: 0.99, green: 0.87, blue: 0.58))
                }
                .frame(width: 46, height: 46)

                VStack(alignment: .leading, spacing: 3) {
                    Text(headline)
                        .font(.custom("Georgia", size: 18).bold())
                        .foregroundColor(Color(red: 0.98, green: 0.90, blue: 0.70))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .accessibilityIdentifier("home-path-title")
                    Text(subline)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.85))
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(red: 0.98, green: 0.88, blue: 0.62))
            }
            .padding(13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 46/255, green: 30/255, blue: 12/255),
                                              Color(red: 26/255, green: 18/255, blue: 10/255)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing)))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(LinearGradient(colors: [Color(red: 0.99, green: 0.87, blue: 0.58),
                                                Color(red: 0.83, green: 0.62, blue: 0.26)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 1.2))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel("\(headline). \(subline)")
    }

    private var headline: String {
        if path.isCompleted {
            return isHi ? "इक्कीस दिन पूरे" : "Twenty-one days finished"
        }
        guard path.hasStarted else {
            return isHi ? "इक्कीस दिन का अभ्यास" : "The 21-day practice"
        }
        let day = path.currentDayModel
        return isHi ? "दिन \(day.day) / 21 · \(day.titleHi)" : "Day \(day.day) of 21 · \(day.titleEn)"
    }

    private var subline: String {
        if path.isCompleted { return isHi ? "फिर से चलने के लिए दबाएँ" : "Tap to walk it again" }
        guard path.hasStarted else {
            return isHi ? "रोज़ एक श्लोक, तीन मिनट, एक कदम। शुरू करें।"
                        : "One verse, three quiet minutes, one step a day. Begin."
        }
        if path.showWelcomeBack {
            return isHi ? "तुम्हारा रास्ता वहीं है जहाँ छोड़ा था।" : "Your path is exactly where you left it."
        }
        return path.isMorningDone
            ? (isHi ? "आज का अभ्यास पूरा — शाम की पंक्ति बाकी।" : "Today's session is done — one line tonight.")
            : (isHi ? path.currentDayModel.promiseHi : path.currentDayModel.promiseEn)
    }
}
