import SwiftUI

// Visible circular back button used on wallpaper + custom-nav screens
struct NavigationBackButton: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var lang = LanguageManager.shared
    var body: some View {
        Button { dismiss() } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.adaptiveText)
                .frame(width: 42, height: 42)
                .background(Circle().fill(Color.adaptiveCard.opacity(0.85)))
                .overlay(Circle().stroke(Color.adaptiveHairline, lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel(lang.current == .hindi ? "वापस" : "Back")
    }
}

// MARK: - Daily Verse (verse-of-the-day screen from Home)
struct DailyVerseView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    var startVerse: GitaVerse? = nil // open on a specific verse (from Search)
    // Share / wallpaper state — the verse itself travels with the presentation
    // (item-based sheets can never capture stale or empty text).
    @State private var shareVerse: GitaVerse?
    @State private var wallpaperVerse: GitaVerse?
    // Current verse — starts at today's (or the search-selected verse), swipe cycles
    @State private var verse: GitaVerse
    @State private var swipeDirection: Edge = .trailing
    @State private var showWhy = false
    // Dynamic Type: verse text scales with the user's reading preference
    @ScaledMetric(relativeTo: .title) private var sanskritSize: CGFloat = 20
    @ScaledMetric(relativeTo: .body) private var primarySize: CGFloat = 17
    @ScaledMetric(relativeTo: .subheadline) private var secondarySize: CGFloat = 14
    @ScaledMetric(relativeTo: .footnote) private var commentarySize: CGFloat = 14

    init(startVerse: GitaVerse? = nil) {
        self.startVerse = startVerse
        _verse = State(initialValue: startVerse ?? DailyVerse.todays())
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Image("VerseBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(scheme == .dark ? 0.30 : 0.10).ignoresSafeArea())

                VStack(spacing: 0) {
                    // Top bar: clear circular back button + day chip
                    HStack {
                        NavigationBackButton()
                        Spacer()
                        Text(Date(), style: .date)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.85))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .glassCapsule()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    Spacer()

                    verseCard(verse)
                        .padding(.horizontal, min(geo.size.width * 0.06, 30))
                        .padding(.bottom, 24)

                    // Swipe hint
                    Text(lang.current == .hindi ? "← स्वाइप करें →" : "← Swipe for more →")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.bottom, 10)
                }
            }
            .contentShape(Rectangle())
            .gesture(swipeGesture)
            .animation(.easeInOut(duration: 0.25), value: verse)
        }
        // Sheets live on the stable container — NOT on the .id()-stamped card —
        // so a presented sheet always captures the CURRENT share-card state.
        // (Hanging them off the card made the wallpaper sheet present with
        // empty text after its identity changed.)
        .sheet(item: $shareVerse) { v in
            VerseShareSheet(sanskrit: v.sanskrit, hindi: v.hindi, english: v.english, ref: v.ref)
        }
        .sheet(item: $wallpaperVerse) { v in
            WallpaperMakerSheet(sanskrit: v.sanskrit, english: v.english, ref: v.ref)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 40, coordinateSpace: .global)
            .onEnded { v in
                let horizontal = abs(v.translation.width)
                if horizontal > abs(v.translation.height) && horizontal > 40 {
                    Haptics.tap()
                    swipeDirection = v.translation.width < 0 ? .trailing : .leading
                    verse = GitaVerses.verse(after: verse, offset: v.translation.width < 0 ? 1 : -1)
                }
            }
    }

    // Visible circular back button (hoisted to file scope for reuse)

    func verseCard(_ verse: GitaVerse) -> some View {
        // Language-aware type scale: primary translation leads when it matches app language
        let isHi = lang.current == .hindi
        return VStack(spacing: 0) {
            Text(verse.ref)
                .font(.system(size: 12, weight: .semibold))
                .tracking(1.5)
                .foregroundColor(.adaptiveGold)
                .padding(.bottom, 18)

            Text(verse.sanskrit)
                .font(.system(size: isHi ? sanskritSize + 1 : sanskritSize))
                .multilineTextAlignment(.center)
                .lineSpacing(10)
                .foregroundColor(.adaptiveText)
                .padding(.horizontal, 4)
                .padding(.bottom, 16)

            // Gold lotus ornament divider
            HStack(spacing: 8) {
                Rectangle().fill(Color.adaptiveGold.opacity(0.5)).frame(width: 44, height: 1)
                Image("IconLotus").resizable().scaledToFit().frame(width: 13, height: 13).foregroundColor(.adaptiveGold.opacity(0.9))
                Rectangle().fill(Color.adaptiveGold.opacity(0.5)).frame(width: 44, height: 1)
            }
            .padding(.bottom, 16)

            Text(isHi ? verse.hindi : verse.english)
                .font(isHi ? .system(size: primarySize) : .custom("Georgia", size: primarySize).italic())
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .foregroundColor(.adaptiveText.opacity(0.95))
                .padding(.horizontal, 4)
                .padding(.bottom, 10)

            Text(isHi ? verse.english : verse.hindi)
                .font(isHi ? .custom("Georgia", size: secondarySize).italic() : .system(size: secondarySize))
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .foregroundColor(.adaptiveSecondary)
                .padding(.horizontal, 4)
                .padding(.bottom, 14)

            // Word by word — the same section the library uses, so the verse the
            // app shows first is no longer the one place without a gloss.
            WordByWordSection(verseRef: verse.ref)
                .padding(.horizontal, 4)
                .padding(.bottom, 14)

            // "Why this matters" — expandable commentary + practical action
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { showWhy.toggle() }
                Haptics.tap()
            } label: {
                HStack(spacing: 6) {
                    Text(isHi ? "इसका महत्त्व" : "Why this matters")
                        .font(.system(size: 13, weight: .semibold))
                    Image(systemName: showWhy ? "chevron.up" : "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundColor(.adaptiveGold)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Capsule().stroke(Color.adaptiveGold.opacity(0.45), lineWidth: 1))
            }
            .buttonStyle(SmoothPressStyle())
            .accessibilityLabel(showWhy ? "Hide commentary" : "Show commentary")
            .padding(.bottom, 6)

            if showWhy {
                VStack(alignment: .leading, spacing: 10) {
                    Text(isHi ? verse.whyHi : verse.why)
                        .font(.system(size: commentarySize))
                        .lineSpacing(5)
                        .foregroundColor(.adaptiveText.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.adaptiveGold)
                            .padding(.top, 2)
                        Text(isHi ? verse.actionHi : verse.action)
                            .font(.system(size: 13, weight: .medium))
                            .lineSpacing(4)
                            .foregroundColor(.adaptiveGold)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.adaptiveGold.opacity(0.08)))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.adaptiveGold.opacity(0.2), lineWidth: 1))
                .padding(.horizontal, 2)
                .padding(.bottom, 12)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }

            HStack(spacing: 12) {
                Button {
                    store.toggleSaved(verse.ref)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: store.isSaved(verse.ref) ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 13, weight: .medium))
                        Text(store.isSaved(verse.ref) ? loc(.done) : loc(.save))
                            .font(.system(size: 13, weight: .medium))
                    }
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 11)
                    .background(Capsule().fill(Color.adaptiveGold))
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(store.isSaved(verse.ref) ? "Saved" : "Save verse")

                Button {
                    wallpaperVerse = verse
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 13, weight: .medium)).foregroundColor(.adaptiveText)
                        Text(lang.current == .hindi ? "\u{0935}\u{0949}\u{0932}\u{092a}\u{0947}\u{092a}\u{0930}" : "Wallpaper")
                            .font(.system(size: 13, weight: .medium)).foregroundColor(.adaptiveText)
                    }
                    .padding(.horizontal, 20).padding(.vertical, 11)
                    .background(Capsule().stroke(Color.adaptiveGold.opacity(0.6), lineWidth: 1))
                }
                .accessibilityLabel(isHi ? "श्लोक से वॉलपेपर बनाएँ" : "Make wallpaper from verse")

                Button {
                    shareVerse = verse
                } label: {
                    HStack(spacing: 5) {
                        Image("IconShare").resizable().scaledToFit().frame(width: 15, height: 15).foregroundColor(.adaptiveText)
                        Text(lang.current == .hindi ? "साझा करें" : "Share")
                            .font(.system(size: 13, weight: .medium)).foregroundColor(.adaptiveText)
                    }
                    .padding(.horizontal, 20).padding(.vertical, 11)
                    .background(Capsule().stroke(Color.adaptiveGold.opacity(0.6), lineWidth: 1))
                }
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 26)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Color.adaptiveCard.opacity(0.97)))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous)
            .stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1))
        .shadow(color: .black.opacity(0.18), radius: 18, y: 8)
        .id(verse.ref) // lets the swipe animation treat each verse as a fresh view
    }
}

// Full-screen cover variant (used from Home tile)
struct DailyVerseCover: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }
    var body: some View {
        NavigationStack { DailyVerseView() }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { dismiss() } label: { Image("IconBack").resizable().scaledToFit().frame(width: 18, height: 18).foregroundColor(.adaptiveGold) }
                    .accessibilityLabel(isHi ? "श्लोक बंद करें" : "Close verse")
            }
        }
    }
}

// Daily reflection prompt shown in the Journal
private struct JournalReflectionPrompt: View {
    var isHi: Bool = false
    var onUse: (String) -> Void = { _ in }

    private static let prompts = [
        "What drained you today — and what refilled you?",
        "If today had a title, what would it be?",
        "Where did you choose patience today — even for a moment?",
        "What would you tell yesterday's you?",
        "What are you carrying that isn't yours?",
        "Which small thing went better than expected?",
        "Where did you feel Krishna's presence today — even faintly?",
        "What did you avoid today, and what would facing it look like?"
    ]

    var body: some View {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        let prompt = Self.prompts[day % Self.prompts.count]
        return Button {
            onUse(prompt)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "questionmark.bubble.fill")
                        .font(.system(size: 13))
                        .foregroundColor(.adaptiveGold)
                        .padding(.top, 2)
                    Text(prompt)
                        .font(.custom("Georgia", size: 13).italic())
                        .foregroundColor(.adaptiveSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                HStack(spacing: 5) {
                    Image(systemName: "arrow.down.left")
                        .font(.system(size: 10, weight: .semibold))
                    Text(isHi ? "इस प्रश्न पर लिखें" : "Write about this")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundColor(.adaptiveGold)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.adaptiveGold.opacity(0.07)))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.adaptiveGold.opacity(0.18), lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel(isHi ? "चिंतन संकेत: \(prompt)" : "Reflection prompt: \(prompt)")
        .accessibilityHint("Double-tap to start writing about this")
    }
}

// MARK: - Meditation (Krishna Breathing)
struct MeditationView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var audio = AudioEngine.shared
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }
    @ObservedObject private var liveActivity = LiveActivityManager.shared
    @State private var minutes = 5
    @State private var running = false
    @State private var paused = false
    @State private var remaining = 0
    @State private var sessionTotal = 0
    @State private var scale: CGFloat = 1.0
    @State private var showComplete = false
    @State private var selectedSound: AmbientSound? = AmbientSound.all.first { $0.id == "flute" }
    @State private var timer: Timer?
    @State private var breathPhase: BreathPhase = .inhale

    // Flexible durations: 3/5/10/15 free — 20/30 Pro
    private let durations = [3, 5, 10, 15, 20, 30]

    // Embedded start (Today's Practice / Sadhana Path): open meditation with a
    // pre-set duration and completion hook. Nil keeps the normal behavior.
    private let embeddedStartMinutes: Int?
    private let embeddedOnComplete: (() -> Void)?

    init(startMinutes: Int? = nil, onComplete: (() -> Void)? = nil) {
        embeddedStartMinutes = startMinutes
        embeddedOnComplete = onComplete
    }
    @ObservedObject private var paywallGate = PaywallStore.shared
    private var progress: Double {
        guard sessionTotal > 0 else { return 0 }
        return 1.0 - Double(remaining) / Double(sessionTotal)
    }

    var body: some View {
        ZStack {
            Image("meditation_night")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .overlay(Color.black.opacity(0.30).ignoresSafeArea())

            VStack(spacing: 22) {
                Spacer()

                // Breathing circle with progress ring
                ZStack {
                    Circle()
                        .stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 5)
                        .frame(width: 232, height: 232)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color.adaptiveGold, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .frame(width: 232, height: 232)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: progress)
                    Circle().fill(Color.adaptiveGold.opacity(0.10))
                        .frame(width: 196, height: 196)
                    BreathLotus(isRunning: running && !paused, phase: $breathPhase)
                }
                .onChange(of: breathPhase) { _, phase in
                    liveActivity.update(phase: phase, paused: paused)
                }

                Text(running || paused ? timeString(remaining) : "Krishna Breathing")
                    .font(.custom("Georgia", size: 28))
                    .foregroundColor(.white)
                    .monospacedDigit()
                Text(sessionSubtitle)
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.75))
                    .multilineTextAlignment(.center)

                if !running && !paused {
                    // Duration chips: 3–30 min
                    HStack(spacing: 8) {
                        ForEach(durations, id: \.self) { m in
                            Button {
                                if m > 15 && !paywallGate.isPro {
                                    Haptics.tap()
                                    paywallGate.requestPaywall(reason: .longMeditation)
                                    return
                                }
                                minutes = m
                                Haptics.tap()
                            } label: {
                                HStack(spacing: 2) {
                                    Text("\(m)")
                                    if m > 15 && !paywallGate.isPro {
                                        Image(systemName: "lock.fill").font(.system(size: 8, weight: .bold))
                                    }
                                }
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(minutes == m ? Color(red: 30/255, green: 24/255, blue: 14/255) : .white)
                                .frame(width: 42, height: 34)
                            }
                            .background(Capsule().fill(minutes == m ? Color.adaptiveGold : Color.white.opacity(0.14)))
                            .buttonStyle(SmoothPressStyle())
                            .accessibilityLabel(minutesLabel(m))
                        }
                    }

                    // Soundscape picker (optional)
                    VStack(spacing: 8) {
                        Text(lang.current == .hindi ? "पृष्ठभूमि ध्वनि (वैकल्पिक)" : "Soundscape (optional)")
                            .font(.system(size: 11, weight: .medium))
                            .tracking(1)
                            .foregroundColor(.white.opacity(0.65))
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                soundChip(nil, label: lang.current == .hindi ? "कोई नहीं" : "None")
                                ForEach(AmbientSound.all) { s in
                                    soundChip(s, label: s.title(for: lang.current))
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                }

                // Play / Pause / Resume / Restart controls
                HStack(spacing: 26) {
                    if running || paused {
                        // Restart
                        Button { restart() } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 50, height: 50)
                                .background(Circle().fill(Color.white.opacity(0.14)))
                        }
                        .buttonStyle(SmoothPressStyle())
                        .accessibilityLabel(lang.current == .hindi ? "फिर से शुरू करें" : "Restart session")
                    }

                    // Main button: Start → Pause → Resume
                    Button {
                        if running && !paused { pause() } else { start() }
                    } label: {
                        // Both glyphs are now optically centred on identical canvases,
                        // so play and pause sit dead-centre in the gold circle.
                        Image(running && !paused ? "IconPause" : "IconPlay")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 22, height: 22)
                            .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                            .frame(width: 72, height: 72)
                            .background(Circle().fill(Color.adaptiveGold))
                            .shadow(color: Color.adaptiveGold.opacity(0.4), radius: 12, y: 4)
                    }
                    .buttonStyle(SmoothPressStyle())
                    .accessibilityLabel(!running
                        ? (lang.current == .hindi ? "ध्यान शुरू करें" : "Start meditation")
                        : (paused
                            ? (lang.current == .hindi ? "ध्यान जारी रखें" : "Resume meditation")
                            : (lang.current == .hindi ? "रोकें" : "Pause meditation")))

                    if running || paused {
                        // End session
                        Button { endSession() } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 50, height: 50)
                                .background(Circle().fill(Color.white.opacity(0.14)))
                        }
                        .buttonStyle(SmoothPressStyle())
                        .accessibilityLabel(lang.current == .hindi ? "सत्र समाप्त करें" : "End session")
                    }
                }
                Spacer()
            }

            // Completion overlay
            if showComplete {
                completionOverlay
            }
        }
        .onAppear {
            if let m = embeddedStartMinutes { minutes = m }
            configureTimer()
        }
        .onDisappear {
            timer?.invalidate()
            if audio.current != nil && running { audio.pause() }
            // Leaving the meditation screen pauses the Lock Screen activity too —
            // it must never show a stale "running" session.
            if running && !paused { liveActivity.endSession() }
        }
    }

    private var sessionSubtitle: String {
        if showComplete {
            return lang.current == .hindi ? "सत्र पूर्ण — शांति तुम्हारे साथ है।" : "Session complete — peace goes with you."
        }
        if running && !paused {
            return lang.current == .hindi ? "साँस लो… और छोड़ दो।" : "Breathe in… and let go."
        }
        if paused {
            return lang.current == .hindi ? "रुका हुआ — जब तैयार हो, जारी रखो।" : "Paused — continue whenever you're ready."
        }
        return lang.current == .hindi ? "मन शांत करो। उनकी उपस्थिति महसूस करो।" : "Calm your mind. Feel His presence."
    }

    /// A11y label for a duration chip, e.g. "10 minutes" or "20 minutes — Pro".
    private func minutesLabel(_ m: Int) -> String {
        var text = "\(m) \(isHi ? "मिनट" : "minutes")"
        if m > 15 && !paywallGate.isPro { text += isHi ? " — प्रो" : " — Pro" }
        return text
    }

    private func soundChip(_ s: AmbientSound?, label: String) -> some View {
        let isSelected = s?.id == selectedSound?.id
        return Button {
            Haptics.tap()
            selectedSound = s
        } label: {
            HStack(spacing: 5) {
                if let s {
                    if s.isPro && !PaywallStore.shared.isPro {
                        Image(systemName: "lock.fill").font(.system(size: 9, weight: .bold))
                    }
                }
                Text(label).font(.system(size: 12, weight: .medium))
            }
            .foregroundColor(isSelected ? Color(red: 30/255, green: 24/255, blue: 14/255) : .white)
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(Capsule().fill(isSelected ? Color.adaptiveGold : Color.white.opacity(0.12)))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel(isHi ? "\(label) ध्वनि" : "\(label) soundscape")
    }

    private var completionOverlay: some View {
        VStack(spacing: 14) {
            Image("IconLotus")
                .resizable().scaledToFit()
                .frame(width: 44, height: 44)
                .foregroundColor(.adaptiveGold)
            Text(lang.current == .hindi ? "सत्र पूर्ण 🪷" : "Session complete 🪷")
                .font(.custom("Georgia", size: 24))
                .foregroundColor(.white)
            Text(lang.current == .hindi
                 ? "\(sessionTotal / 60) मिनट शांति। कृष्ण की ओर एक कदम और।"
                 : "\(sessionTotal / 60) minutes of stillness. One more step with Krishna.")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
            Button {
                withAnimation { showComplete = false }
            } label: {
                Text(lang.current == .hindi ? "धन्यवाद" : "Thank you")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .padding(.horizontal, 26)
                    .padding(.vertical, 11)
                    .background(Capsule().fill(Color.adaptiveGold))
            }
            .buttonStyle(SmoothPressStyle())
        }
        .padding(28)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Color(red: 12/255, green: 20/255, blue: 34/255).opacity(0.94)))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color.adaptiveGold.opacity(0.4), lineWidth: 1))
        .padding(30)
    }

    private func configureTimer() {
        timer?.invalidate()
        // Timer fires on the main runloop (scheduled from MainActor context),
        // so assumeIsolated is honest here — no data race, just a syntax-level hop.
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            MainActor.assumeIsolated {
                guard running, !paused else { return }
                remaining -= 1
                if remaining <= 0 { complete() }
            }
        }
    }

    private func start() {
        // Pro gate for locked soundscapes
        if let s = selectedSound, s.isPro && !PaywallStore.shared.isPro {
            PaywallStore.shared.requestPaywall(reason: .proSound)
            return
        }
        sessionTotal = minutes * 60
        remaining = sessionTotal
        running = true
        paused = false
        scale = 1.12
        configureTimer()
        if let s = selectedSound { audio.play(s) }
        liveActivity.startSession(minutes: minutes,
                                  soundName: selectedSound?.title(for: lang.current) ?? (lang.current == .hindi ? "शांत" : "Silent"))
    }

    /// TRUE pause: keeps remaining time, pauses soundscape + breathing
    private func pause() {
        paused = true
        scale = 1.0
        if audio.current != nil { audio.pause() }
        liveActivity.update(phase: breathPhase, paused: true)
    }

    private func restart() {
        remaining = sessionTotal
        paused = false
        scale = 1.12
        if let s = selectedSound, audio.current?.id != s.id { audio.play(s) }
        else if selectedSound != nil { audio.resume() }
        liveActivity.update(phase: breathPhase, paused: false)
    }

    private func endSession() {
        running = false
        paused = false
        scale = 1.0
        audio.stop()
        timer?.invalidate()
        liveActivity.endSession()
    }

    private func complete() {
        running = false
        paused = false
        scale = 1.0
        audio.stop()
        liveActivity.endSession()
        // `sessionTotal` is the session's own length in minutes, so the lifetime
        // total is measured rather than estimated.
        AppStore.shared.logMeditation(minutes: sessionTotal)
        AppStore.shared.recordLastRitual(.breathe)
        // Contribute the completed sit to Apple Health as Mindful Minutes, so the
        // practice counts where the rest of the user's wellbeing lives.
        if sessionTotal > 0 {
            HealthKitManager.shared.logMindfulSession(
                from: Date().addingTimeInterval(-Double(sessionTotal)),
                to: Date())
        }
        SoundEffects.sessionComplete()
        Haptics.success()
        AudioEngine.playCompletionChime()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) { showComplete = true }
        embeddedOnComplete?()
    }

    private func timeString(_ s: Int) -> String {
        String(format: "%d:%02d", s / 60, s % 60)
    }
}

// MARK: - Journal
struct JournalView: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    @State private var text = ""
    @State private var gratitude = ""
    @State private var mood: String?
    @State private var usedPrompt: String?
    @State private var showLookBack = false

    @FocusState private var textEditorFocused: Bool

    private var isHi: Bool { lang.current == .hindi }
    private var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !gratitude.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// Warm, time-aware opening line — the page greets you before you type.
    private var journalGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if isHi {
            if hour < 12 { return "सुप्रभात। लिखने के लिए यह शांत समय अच्छा है।" }
            if hour < 17 { return "यह पन्ना तुम्हारा है — कोई और इसे नहीं पढ़ेगा।" }
            return "दिन ढल रहा है। जो मन में है, उसे उतार दो।"
        }
        if hour < 12 { return "Good morning. This is a quiet place to begin." }
        if hour < 17 { return "This page is only yours — nobody else can read it." }
        return "The day is closing. Put down what you're carrying."
    }

    /// Gentle rhythm, never pressure: how many days you wrote this week.
    private var writingRhythm: String? {
        let cal = Calendar.current
        let days = Set(store.journal.map { cal.startOfDay(for: $0.date) })
        let weekStart = cal.date(byAdding: .day, value: -6, to: cal.startOfDay(for: Date())) ?? Date()
        let thisWeek = days.filter { $0 >= weekStart }.count
        guard thisWeek > 0 else { return nil }
        if isHi { return "इस सप्ताह \(thisWeek) दिन लिखा — कुछ लिखा होना ही काफ़ी है।" }
        return "\(thisWeek) day\(thisWeek == 1 ? "" : "s") written this week — that is already enough."
    }

    /// A past entry from at least a week ago — the "look back" that makes this
    /// journal feel like a lifelong notebook instead of a text box.
    private var lookBackEntry: JournalEntry? {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let older = store.journal.filter { $0.date < cutoff && !$0.text.isEmpty }
        return older.max(by: { $0.date < $1.date })
    }

    // MARK: Journal pieces
    // Each piece is its own small view: it keeps the page readable, keeps the
    // SwiftUI type-checker fast, and makes the flow easy to reorder later.

    private var journalEditor: some View {
        TextEditor(text: $text)
            .focused($textEditorFocused)
            .frame(minHeight: 140)
            .padding(10)
            .scrollContentBackground(.hidden)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.adaptiveCard))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1))
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(isHi ? "हो गया" : "Done") { textEditorFocused = false }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.adaptiveGold)
                }
            }
    }

    private var journalMoodRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(isHi ? "आज मैं महसूस कर रहा/रही हूँ" : "Today I feel")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.adaptiveText)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MoodItem.all) { m in
                        journalMoodChip(m)
                    }
                }
            }
        }
    }

    private func journalMoodChip(_ m: MoodItem) -> some View {
        let picked = mood == m.titleEn
        return Button {
            mood = picked ? nil : m.titleEn
            textEditorFocused = false
            Haptics.tap()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: m.iconName)
                    .font(.system(size: 11, weight: .medium))
                Text(isHi ? m.titleHi : m.titleEn)
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundColor(picked ? Color(red: 30/255, green: 24/255, blue: 14/255) : .adaptiveText)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().fill(picked ? Color.adaptiveGold : Color.adaptiveCard))
            .overlay(Capsule().stroke(Color.adaptiveGold.opacity(0.3), lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel(isHi ? "\(m.titleHi) महसूस हुआ" : "Felt \(m.titleEn)")
        .accessibilityAddTraits(picked ? [.isSelected] : [])
    }

    private var journalGratitudeField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(isHi ? "जिसके लिए आभारी हूँ" : "What I'm grateful for")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.adaptiveText)
            TextField(isHi ? "कुछ जोड़ें…" : "Add something…", text: $gratitude)
                .font(.system(size: 14))
                .submitLabel(.done)
                .onSubmit { textEditorFocused = false }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.adaptiveCard))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.adaptiveGold.opacity(0.2), lineWidth: 1))
        }
    }

    private var saveEntryButton: some View {
        Button(action: saveEntry) {
            HStack(spacing: 7) {
                Text(isHi ? "एंट्री सहेजें" : "Save Entry")
                    .font(.system(size: 15, weight: .semibold))
                Image(systemName: "checkmark")
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Capsule().fill(Color.adaptiveGold.opacity(canSave ? 1 : 0.45)))
        }
        .buttonStyle(SmoothPressStyle())
        .disabled(!canSave)
        .accessibilityHint(canSave ? "" : "Write something first")
        .padding(.top, 4)
    }

    // Look back — your own words from a week or more ago.
    @ViewBuilder
    private var lookBackSection: some View {
        if let older = lookBackEntry {
            VStack(alignment: .leading, spacing: 10) {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) { showLookBack.toggle() }
                } label: {
                    lookBackRow(older)
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(isHi ? "पुरानी एंट्री देखें" : "Look back at an older entry")

                if showLookBack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(older.text)
                            .font(.custom("Georgia", size: 14))
                            .lineSpacing(3)
                            .foregroundColor(.adaptiveText)
                        Text(isHi ? "— तुम, उस दिन" : "— you, back then")
                            .font(.system(size: 11))
                            .foregroundColor(.adaptiveSecondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 16).fill(Color.adaptiveGold.opacity(0.07)))
                    .transition(.opacity)
                }
            }
        }
    }

    private func lookBackRow(_ older: JournalEntry) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 13))
                .foregroundColor(.adaptiveGold)
            VStack(alignment: .leading, spacing: 2) {
                Text(isHi ? "पीछे मुड़कर देखो" : "Look back")
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(.adaptiveText)
                Text(lookBackLabel(older.date))
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
            }
            Spacer(minLength: 0)
            Image(systemName: showLookBack ? "chevron.up" : "chevron.down")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.adaptiveSecondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.adaptiveGold.opacity(0.2), lineWidth: 1))
    }

    /// Plant the day's question in the page and put the cursor there.
    private func usePrompt(_ prompt: String) {
        withAnimation(.easeOut(duration: 0.2)) { usedPrompt = prompt }
        let spacer = text.isEmpty ? "" : "\n\n"
        text += spacer + prompt + "\n"
        textEditorFocused = true
        Haptics.tap()
    }

    private func saveEntry() {
        store.addJournal(JournalEntry(text: text, gratitude: gratitude, mood: mood))
        // The mood you name here also counts as a check-in, so the weekly and
        // monthly reflections see the whole picture.
        if let mood { store.logMoodPick(mood) }
        SoundEffects.journalSaved()
        text = ""
        gratitude = ""
        mood = nil
        usedPrompt = nil
        showLookBack = false
        Haptics.success()
        textEditorFocused = false
        ToastCenter.shared.show(isHi ? "तुम्हारे शब्द सुरक्षित हैं 🪷" : "Your words are kept 🪷", seconds: 2.5)
    }

    /// First-run invitation. Extracted so the journal body stays small enough
    /// for the Swift type-checker to chew through quickly.
    private var journalEmptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "feather")
                .font(.system(size: 30))
                .foregroundColor(.adaptiveGold.opacity(0.8))
            Text(isHi ? "तुम्हारे शब्द यहाँ सुरक्षित हैं — केवल इसी डिवाइस पर।"
                      : "Your words are safe here — private, only on your device.")
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
                .foregroundColor(.adaptiveSecondary)
            Button {
                textEditorFocused = true
            } label: {
                Text(isHi ? "पहली पंक्ति लिखो ✍️" : "Write your first line ✍️")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.adaptiveGold))
            }
            .buttonStyle(SmoothPressStyle())
            .accessibilityLabel(isHi ? "पहली पंक्ति लिखें" : "Write your first line")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.adaptiveGold.opacity(0.2), lineWidth: 1))
    }

    /// Kept as a small function: the inline version of this string was heavy
    /// enough to slow the Swift type-checker down badly.
    private func lookBackLabel(_ date: Date) -> String {
        let formatted = date.formatted(date: .abbreviated, time: .omitted)
        return isHi ? "\(formatted) को लिखा" : "You wrote this on \(formatted)"
    }

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(Date.now.formatted(date: .complete, time: .omitted))
                            .font(.system(size: 12))
                            .foregroundColor(.adaptiveSecondary)

                        Text(lang.current == .hindi ? "आज मन में क्या है?" : "What's on your mind today?")
                            .font(.custom("Georgia", size: 20))
                            .foregroundColor(.adaptiveText)
                        Text(journalGreeting)
                            .font(.system(size: 12.5))
                            .lineSpacing(2)
                            .foregroundColor(.adaptiveSecondary)
                            .fixedSize(horizontal: false, vertical: true)

                        if let rhythm = writingRhythm {
                            HStack(spacing: 6) {
                                Image(systemName: "leaf.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(.adaptiveGold)
                                Text(rhythm)
                                    .font(.system(size: 11.5))
                                    .foregroundColor(.adaptiveSecondary)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color.adaptiveGold.opacity(0.10)))
                            .accessibilityElement(children: .combine)
                        }

                        lookBackSection

                        if store.journal.isEmpty { journalEmptyState }

                        // Reflection prompt — one per day, for when words don't come.
                        // Tapping it plants the question in the page.
                        JournalReflectionPrompt(isHi: isHi, onUse: { prompt in
                            usePrompt(prompt)
                        })

                        journalEditor
                        journalMoodRow
                        journalGratitudeField
                        saveEntryButton

                    if !store.journal.isEmpty {
                        Text(isHi ? "पिछली बातें" : "Past Reflections")
                            .font(.custom("Georgia", size: 18))
                            .foregroundColor(.adaptiveText)
                            .padding(.top, 8)
                        ForEach(store.journal) { e in
                            JournalEntryCard(entry: e, store: store)
                        }
                    }
                }
                .padding(20)
                .onTapGesture {
                    textEditorFocused = false
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .navigationTitle(isHi ? "मेरा जर्नल" : "My Journal")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    exportJournal()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.adaptiveGold)
                }
                .accessibilityLabel(isHi ? "जर्नल निर्यात करें" : "Export journal")
                .disabled(store.journal.isEmpty)
            }
        }
        .sheet(isPresented: $showingExport) {
            if let url = journalExportURL {
                ShareCardActivityView(items: [url])
            }
        }
    }

    /// Share all journal entries as a text file (safety + trust — your words are yours).
    private func exportJournal() {
        let fmt = DateFormatter()
        fmt.dateStyle = .long
        var out = "Krishna Path Daily — My Journal\n\(fmt.string(from: Date()))\n\n"
        for e in store.journal {
            out += "--- \(fmt.string(from: e.date)) ---\n"
            if let m = e.mood { out += "Felt: \(m)\n" }
            if !e.gratitude.isEmpty { out += "Grateful for: \(e.gratitude)\n" }
            if !e.text.isEmpty { out += "\(e.text)\n" }
            out += "\n"
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("KrishnaPathJournal.txt")
        try? out.write(to: url, atomically: true, encoding: .utf8)
        journalExportURL = url
        showingExport = true
    }

    @State private var showingExport = false
    @State private var journalExportURL: URL?
}

// MARK: - Journal Entry Card
struct JournalEntryCard: View {
    let entry: JournalEntry
    let store: AppStore
    @ObservedObject private var lang = LanguageManager.shared

    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
                if let m = entry.mood {
                    Text(isHi ? "· भाव \(m)" : "· felt \(m)").font(.system(size: 11)).foregroundColor(.adaptiveGold)
                }
            }
            if !entry.text.isEmpty { Text(entry.text).font(.system(size: 14)).foregroundColor(.adaptiveText) }
            if !entry.gratitude.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill").font(.system(size: 10)).foregroundColor(.adaptiveGold)
                    Text(isHi ? "कृतज्ञ: \(entry.gratitude)" : "Grateful: \(entry.gratitude)").font(.system(size: 12).italic()).foregroundColor(.adaptiveSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.adaptiveGold.opacity(0.15), lineWidth: 1))
        .contextMenu {
            Button(role: .destructive) {
                deleteWithUndo()
            } label: {
                Label(isHi ? "प्रविष्टि हटाएँ" : "Delete entry", systemImage: "trash")
            }
        }
        .accessibilityAction(named: isHi ? "प्रविष्टि हटाएँ" : "Delete entry") {
            deleteWithUndo()
        }
    }

    /// Confirm-free delete with a 5-second Undo toast — forgiving by design.
    private func deleteWithUndo() {
        guard let idx = store.journal.firstIndex(where: { $0.id == entry.id }) else { return }
        let removed = store.journal[idx]
        store.journal.remove(at: idx)
        ToastCenter.shared.show(
            "Entry deleted",
            undo: ("Undo", { store.journal.insert(removed, at: min(idx, store.journal.count)) })
        )
    }
}

// MARK: - Profile tab = full Settings screen (profile header + all preferences)
struct ProfileView: View {
    @Binding var tab: Int

    var body: some View {
        NavigationStack {
            SettingsScreen(showsBackButton: false)
        }
    }
}

private struct SidebarDrawerView: View {
    var body: some View { EmptyView() }
}

enum NavDest: Hashable, Identifiable {
    case dailyVerse, learn, reflections, settings, sounds, guide, notifications, progress, bookmarks
    var id: Self { self }
}
// MARK: - Bookmarks (saved verses)
struct BookmarksView: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    @State private var showingNewCollection = false
    @State private var newCollectionName = ""

    private var isHi: Bool { lang.current == .hindi }
    var body: some View {
        Group {
            if store.savedVerses.isEmpty && store.profile.collections.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "bookmark.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.adaptiveGold.opacity(0.8))
                    Text(isHi ? "किसी भी श्लोक पर ♥ दबाकर उसे यहाँ रखें।" : "Tap ♥ on any verse to keep it here.")
                        .font(.system(size: 14))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.adaptiveSecondary)
                    NavigationLink {
                        GitaLibraryView()
                    } label: {
                        Text(isHi ? "गीता ब्राउज़ करें" : "Browse the Gita")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(Color.adaptiveGold))
                    }
                    .buttonStyle(SmoothPressStyle())
                    .accessibilityLabel(isHi ? "गीता ब्राउज़ करें" : "Browse the Gita")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(30)
            } else {
                List {
                    // Collections
                    if !store.profile.collections.isEmpty {
                        Section(isHi ? "कोलेक्शन" : "Collections") {
                            ForEach(store.profile.collections.keys.sorted(), id: \.self) { name in
                                NavigationLink {
                                    CollectionDetailView(name: name)
                                } label: {
                                    HStack {
                                        Image(systemName: "books.vertical.fill")
                                            .foregroundColor(.adaptiveGold)
                                        Text(name).foregroundColor(.adaptiveText)
                                        Spacer()
                                        Text("\(store.profile.collections[name]?.count ?? 0)")
                                            .font(.system(size: 12))
                                            .foregroundColor(.adaptiveSecondary)
                                    }
                                }
                            }
                            .onDelete { idx in
                                let names = store.profile.collections.keys.sorted()
                                for i in idx { store.profile.collections.removeValue(forKey: names[i]) }
                            }
                        }
                    }

                    // Saved verses
                    Section(isHi ? "सहेजे गए श्लोक" : "Saved Verses") {
                        ForEach(store.savedVerses) { v in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(isHi ? "भगवद् गीता \(v.id)" : "Bhagavad Gita \(v.id)").font(.system(size: 14, weight: .medium)).foregroundColor(.adaptiveText)
                                if let text = v.text {
                                    Text(text)
                                        .font(.custom("Georgia", size: 12).italic())
                                        .foregroundColor(.adaptiveSecondary)
                                        .lineLimit(2)
                                }
                                Text("Saved \(v.date.formatted(date: .abbreviated, time: .omitted))")
                                    .font(.system(size: 11)).foregroundColor(.adaptiveSecondary)
                            }
                            .contextMenu {
                                Menu {
                                    ForEach(store.profile.collections.keys.sorted(), id: \.self) { name in
                                        Button { store.addToCollection(name, verse: v.id) } label: {
                                            Label(name, systemImage: "folder.badge.plus")
                                        }
                                    }
                                } label: {
                                    Label(isHi ? "कोलेक्शन में जोड़ें" : "Add to collection", systemImage: "folder.badge.plus")
                                }
                            }
                        }
                        .onDelete { idx in
                            for i in idx { store.savedVerses.remove(at: i) }
                        }
                    }
                }
            }
        }
        .background(Color.adaptiveBackground)
        .navigationTitle(isHi ? "बुकमार्क" : "Bookmarks")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingNewCollection = true
                } label: {
                    Image(systemName: "folder.badge.plus")
                }
                .accessibilityLabel(isHi ? "नया कोलेक्शन" : "New collection")
            }
        }
        .alert(isHi ? "नया कोलेक्शन" : "New Collection", isPresented: $showingNewCollection) {
            TextField(isHi ? "नाम" : "Name", text: $newCollectionName)
            Button(isHi ? "बनाएँ" : "Create") {
                let name = newCollectionName.trimmingCharacters(in: .whitespaces)
                if !name.isEmpty { store.profile.collections[name] = store.profile.collections[name] ?? [] }
                newCollectionName = ""
            }
            Button(loc(.cancel), role: .cancel) { newCollectionName = "" }
        } message: {
            Text(isHi ? "सहेजे गए श्लोक इकट्ठा करें — सोने से पहले, सुबह, साहस…" : "Group saved verses — Bedtime, Morning, Courage…")
        }
    }
}

// One collection: its verses with text, removable
struct CollectionDetailView: View {
    let name: String
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared

    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        Group {
            let refs = store.verses(inCollection: name)
            if refs.isEmpty {
                Text(isHi ? "यहाँ जोड़ने के लिए किसी सहेजे श्लोक को देर तक दबाएँ।" : "Long-press a saved verse to add it here.")
                    .foregroundColor(.adaptiveSecondary)
            } else {
                List {
                    ForEach(refs, id: \.self) { ref in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(isHi ? "भगवद् गीता \(ref)" : "Bhagavad Gita \(ref)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.adaptiveText)
                            if let saved = store.savedVerses.first(where: { $0.id == ref }), let text = saved.text {
                                Text(text)
                                    .font(.custom("Georgia", size: 12).italic())
                                    .foregroundColor(.adaptiveSecondary)
                            }
                        }
                    }
                    .onDelete { idx in
                        for i in idx { store.removeFromCollection(name, verse: refs[i]) }
                    }
                }
            }
        }
        .background(Color.adaptiveBackground)
        .navigationTitle(name)
    }
}

// MARK: - Settings (also the full Profile tab — hides back button there)
struct SettingsScreen: View {
    var showsBackButton: Bool = true
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var manager = NotificationCenterManager.shared
    @ObservedObject private var lang = LanguageManager.shared
    @ObservedObject private var paywall = PaywallStore.shared

    private var isHi: Bool { lang.current == .hindi }
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 18) {

                    // Profile header card
                    HStack(spacing: 14) {
                        Image("LogoMark")
                            .resizable().scaledToFill()
                            .frame(width: 54, height: 54)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.adaptiveGold.opacity(0.5), lineWidth: 1))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(store.profile.name)
                                .font(.custom("Georgia", size: 19).bold())
                                .foregroundColor(.adaptiveText)
                                #if DEBUG
                                // Developer: long-press your name to toggle Pro for
                                // local testing (no StoreKit needed). Debug builds only.
                                .onLongPressGesture(minimumDuration: 1.2) {
                                    PaywallStore.shared.debugTogglePro()
                                    ToastCenter.shared.show(
                                        PaywallStore.shared.isPro
                                            ? "Pro unlocked (dev) 🛠"
                                            : "Pro locked (dev)",
                                        seconds: 2)
                                }
                                #endif
                            Text(isHi ? "🔥 \(store.profile.streakDays)-दिन की लय · \(store.profile.reflections) चिंतन" : "🔥 \(store.profile.streakDays)-day streak · \(store.profile.reflections) reflections")
                                .font(.system(size: 12))
                                .foregroundColor(.adaptiveSecondary)
                        }
                        Spacer()
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))

                    #if DEBUG
                    // Dev only: pretend a calendar day passed — exercises the
                    // daily-return loop (Home's continue card) without waiting
                    // for midnight. Debug builds only; never ships.
                    settingsGroup(title: "DEV (DEBUG)") {
                        Button {
                            store.debugShiftDay()
                            ToastCenter.shared.show(isHi ? "एक दिन बीत गया (डेव) 🛠" : "A day passed (dev) 🛠", seconds: 2)
                        } label: {
                            settingsRow(icon: "arrow.forward.circle.fill",
                                        title: isHi ? "एक दिन बीत गया (डेव)" : "Pretend a day passed (dev)",
                                        value: PracticeDay.key())
                        }
                        .buttonStyle(SmoothPressStyle())
                        .accessibilityLabel(isHi ? "एक दिन बीत गया (डेव)" : "Pretend a day passed (dev)")
                    }
                    #endif

                    // Weekly reflection report — moods, meditations, journal this week
                    WeeklyReportCard()
                    MonthlyInsightCard()

                    // Mood journey — 7-day check-in pattern
                    MoodJourneyCard()

                    // Gita journey — 18-chapter golden path
                    GitaJourneyCard()

                    // Krishna Path Pro
                    VStack(alignment: .leading, spacing: 12) {
                        Text(isHi ? "कृष्ण पाथ प्रो" : "KRISHNA PATH PRO")
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(1.5)
                            .foregroundColor(.adaptiveSecondary)
                            .padding(.leading, 4)
                        Button {
                            paywall.requestPaywall(reason: .proSound)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveGold)
                                    .frame(width: 24)
                                Text(paywall.isPro ? loc(.proOwned) : loc(.upgrade))
                                    .font(.system(size: 14, weight: paywall.isPro ? .regular : .semibold))
                                    .foregroundColor(.adaptiveText)
                                Spacer()
                                if !paywall.isPro {
                                    Text(isHi ? "प्रो" : "Pro")
                                        .font(.system(size: 10, weight: .bold))
                                        .tracking(1)
                                        .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Capsule().fill(Color.adaptiveGold))
                                }
                            }
                        }
                        .buttonStyle(SmoothPressStyle())
                    }

                    // Appearance
                    VStack(alignment: .leading, spacing: 12) {
                        Text(loc(.appearance))
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(1.5)
                            .foregroundColor(.adaptiveSecondary)
                            .padding(.leading, 4)

                        HStack(spacing: 10) {
                            ForEach(ThemeMode.allCases) { m in
                                Button {
                                    Haptics.tap()
                                    withAnimation(.easeInOut(duration: 0.3)) { theme.mode = m }
                                } label: {
                                    VStack(spacing: 7) {
                                        Image(systemName: m == .system ? "circle.lefthalf.filled" : m == .light ? "sun.max.fill" : "moon.fill")
                                            .font(.system(size: 19))
                                            .foregroundColor(theme.mode == m ? Color(red: 30/255, green: 24/255, blue: 14/255) : .adaptiveText)
                                        Text(m.rawValue)
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(theme.mode == m ? Color(red: 30/255, green: 24/255, blue: 14/255) : .adaptiveText)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 13)
                                    .background(RoundedRectangle(cornerRadius: 15, style: .continuous)
                                        .fill(theme.mode == m ? Color.adaptiveGold : Color.adaptiveCard))
                                    .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous)
                                        .stroke(theme.mode == m ? Color.adaptiveGold : Color.adaptiveHairline, lineWidth: 1))
                                }
                                .buttonStyle(SmoothPressStyle())
                                .accessibilityLabel(isHi ? "\(m.rawValue) थीम" : "Theme \(m.rawValue)")
                            }
                        }
                    }

                    // Preferences
                    settingsGroup(title: loc(.preferences)) {
                        NavigationLink { NotificationsView() } label: {
                            settingsRow(icon: "bell.fill", title: loc(.notifications), value: "\(manager.enabled.values.filter { $0 }.count) \(loc(.on))")
                        }
                        Divider().background(Color.adaptiveHairline)
                        NavigationLink { AmbientSoundsView() } label: {
                            settingsRow(icon: "speaker.wave.2.fill", title: loc(.sounds), value: "8 \(loc(.loops))")
                        }
                        Divider().background(Color.adaptiveHairline)
                        NavigationLink { BookmarksView() } label: {
                            settingsRow(icon: "bookmark.fill", title: loc(.savedVerses), value: "\(store.savedVerses.count)")
                        }
                        Divider().background(Color.adaptiveHairline)
                        // Language — switches core UI strings app-wide
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 12) {
                                Image(systemName: "globe")
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveGold)
                                    .frame(width: 24)
                                Text(loc(.language))
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveText)
                            }
                            Picker("", selection: $lang.current) {
                                ForEach(AppLanguage.allCases) { l in
                                    Text(l.rawValue).tag(l)
                                }
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                            .tint(Color.adaptiveGold)
                        }
                        Divider().background(Color.adaptiveHairline)
                        // Text size — makes verses & readings comfortable for every eye
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 12) {
                                Image(systemName: "textformat.size")
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveGold)
                                    .frame(width: 24)
                                Text(lang.current == .hindi ? "टेक्स्ट आकार" : "Text Size")
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveText)
                            }
                            Picker("", selection: Binding(
                                get: { store.profile.textScale },
                                set: { newValue in
                                    Haptics.tap()
                                    store.profile.textScale = newValue
                                    store.persist()
                                })) {
                                Text(lang.current == .hindi ? "स्वतः" : "Auto").tag(0.0)
                                Text("A").tag(0.9)
                                Text("A").tag(1.0)
                                Text("A").tag(1.15)
                                Text("A").tag(1.3)
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                            .tint(Color.adaptiveGold)
                        }
                        Divider().background(Color.adaptiveHairline)
                        // Sound effects — soft UI sounds on tap/save/complete
                        Toggle(isOn: Binding(
                            get: { store.profile.soundEffectsEnabled },
                            set: { on in
                                Haptics.tap()
                                store.profile.soundEffectsEnabled = on
                                if on { DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { SoundEffects.tap() } }
                            })) {
                            HStack(spacing: 12) {
                                Image(systemName: "speaker.wave.1.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveGold)
                                    .frame(width: 24)
                                Text(lang.current == .hindi ? "ध्वनि प्रभाव" : "Sound Effects")
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveText)
                            }
                        }
                        .tint(Color.adaptiveGold)
                        // Effects level. Every sound ships at one mastered level, so
                        // this is a plain trim rather than a per-sound mix — the
                        // user's only real decision is how present the app is.
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 12) {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveGold)
                                    .frame(width: 24)
                                Text(lang.current == .hindi ? "ध्वनि स्तर" : "Effects Volume")
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveText)
                                Spacer()
                                Text("\(Int((store.profile.soundEffectVolume * 100).rounded()))%")
                                    .font(.system(size: 12))
                                    .foregroundColor(.adaptiveSecondary)
                            }
                            Slider(value: Binding(
                                get: { store.profile.soundEffectVolume },
                                set: { store.profile.soundEffectVolume = $0 }), in: 0...1)
                                .tint(Color.adaptiveGold)
                                .disabled(!store.profile.soundEffectsEnabled)
                                .opacity(store.profile.soundEffectsEnabled ? 1 : 0.4)
                                .accessibilityLabel(lang.current == .hindi ? "ध्वनि स्तर" : "Effects volume")
                        }
                        Divider().background(Color.adaptiveHairline)
                        // Touch feedback — Core Haptics where available.
                        Toggle(isOn: Binding(
                            get: { store.profile.hapticsEnabled },
                            set: { on in
                                if on {
                                    store.profile.hapticsEnabled = true
                                    Haptics.soft()
                                } else {
                                    Haptics.shared.pause()
                                    store.profile.hapticsEnabled = false
                                }
                            })) {
                            HStack(spacing: 12) {
                                Image(systemName: "hand.tap.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveGold)
                                    .frame(width: 24)
                                Text(lang.current == .hindi ? "स्पर्श प्रतिक्रिया" : "Touch Feedback")
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveText)
                            }
                        }
                        .tint(Color.adaptiveGold)
                        Divider().background(Color.adaptiveHairline)
                        Toggle(isOn: Binding(
                            get: { store.profile.journalLockEnabled },
                            set: { on in
                                if on {
                                    store.profile.journalLockEnabled = on
                                    store.persist()
                                    // Confirm the lock works the moment it's enabled.
                                    JournalLockManager.shared.isUnlocked = false
                                    JournalLockManager.shared.authenticate()
                                } else {
                                    // Turning protection OFF must verify identity too —
                                    // otherwise anyone holding the unlocked phone could
                                    // silently strip it. Toggle only flips after success.
                                    JournalLockManager.shared.verifyBeforeDisabling { @MainActor in
                                        store.profile.journalLockEnabled = false
                                        store.persist()
                                    }
                                }
                            })) {
                            settingsRow(icon: "faceid",
                                        title: lang.current == .hindi ? "डायरी लॉक (Face ID)" : "Journal Lock (Face ID)",
                                        value: lang.current == .hindi ? "सुरक्षा" : "Security")
                        }
                        .tint(Color.adaptiveGold)
                        Divider().background(Color.adaptiveHairline)
                        NavigationLink { PrivacyPolicyView() } label: {
                            settingsRow(icon: "lock.fill", title: loc(.privacy), value: loc(.onDevice))
                        }
                        Divider().background(Color.adaptiveHairline)
                        NavigationLink { HelpFAQView() } label: {
                            settingsRow(icon: "question.circle.fill",
                                        title: lang.current == .hindi ? "सहायता और सामान्य प्रश्न" : "Help & FAQ",
                                        value: lang.current == .hindi ? "8 उत्तर" : "8 answers")
                        }
                        .accessibilityIdentifier("open_help_faq")
                    }

                    // App icon — Day / Night variants
                    settingsGroup(title: lang.current == .hindi ? "ऐप आइकन" : "App Icon") {
                        HStack(spacing: 12) {
                            iconOption(name: "Day", iconSet: "AppIconDay", selected: currentIconName != "AppIconNight")
                            iconOption(name: "Night", iconSet: "AppIconNight", selected: currentIconName == "AppIconNight")
                        }
                    }

                    // About — single compact footer, no oversized version block
                    VStack(spacing: 6) {
                        Text("🪷")
                            .font(.system(size: 16))
                        Text("Krishna Path Daily · \(loc(.version)) \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")")
                            .font(.system(size: 11))
                            .foregroundColor(.adaptiveSecondary)
                        Text(isHi ? "प्राचीन ज्ञान · आधुनिक जीवन · एक शांत आप" : "Ancient Wisdom · Modern Living · A Calmer You")
                            .font(.system(size: 10))
                            .foregroundColor(.adaptiveSecondary.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 6)
                }
                .padding(20)
            }
        }
        .navigationTitle(loc(.settings))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            if showsBackButton {
                ToolbarItem(placement: .navigationBarLeading) { NavigationBackButton() }
            }
        }
    }

    private var currentIconName: String? {
        UIApplication.shared.alternateIconName // nil = primary icon
    }

    private func iconOption(name: String, iconSet: String, selected: Bool) -> some View {
        Button {
            guard UIApplication.shared.alternateIconName != (iconSet == "AppIconNight" ? "AppIconNight" : nil) else { return }
            let target: String? = iconSet == "AppIconNight" ? "AppIconNight" : nil
            UIApplication.shared.setAlternateIconName(target) { error in
                if let error { print("Icon change failed: \(error.localizedDescription)") }
            }
            Haptics.medium()
        } label: {
            VStack(spacing: 8) {
                Image(iconSet == "AppIconNight" ? "LogoMark" : "LogoMark")
                    .resizable().scaledToFill()
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(selected ? Color.adaptiveGold : Color.adaptiveHairline, lineWidth: selected ? 2 : 1))
                Text(name)
                    .font(.system(size: 12, weight: selected ? .semibold : .regular))
                    .foregroundColor(selected ? .adaptiveGold : .adaptiveText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(selected ? Color.adaptiveGold.opacity(0.08) : Color.clear))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel("\(name) app icon\(selected ? ", selected" : "")")
    }

    private func settingsGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.5)
                .foregroundColor(.adaptiveSecondary)
                .padding(.leading, 4)
            VStack(spacing: 14) {
                content()
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        }
    }

    private func settingsRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.adaptiveGold)
                .frame(width: 24)
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.adaptiveText)
            Spacer()
            Text(value)
                .font(.system(size: 12))
                .foregroundColor(.adaptiveSecondary)
        }
        // Full-width, 44pt-minimum touch target (Apple HIG). Without this the
        // row is ~17pt tall and taps in its padding miss the NavigationLink.
        .frame(maxWidth: .infinity, minHeight: 32)
        .contentShape(Rectangle())
    }
}

// MARK: - Verse Search (find by keyword or feeling)
struct VerseSearchView: View {
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }
    @State private var query = ""
    @State private var selected: GitaVerse?
    @FocusState private var searchFocused: Bool

    // Feeling shortcuts — one tap fills the query
    private let feelings: [(String, String)] = [
        ("duty", "duty"), ("fear", "fear"), ("peace", "peace"),
        ("anger", "anger"), ("mind", "mind"), ("soul", "soul"),
        ("कर्तव्य", "कर्तव्य"), ("शांति", "शांति"), ("मन", "मन")
    ]

    private var results: [GitaVerse] { GitaVerses.search(query) }

    var body: some View {
        VStack(spacing: 0) {
            // Search field
            HStack(spacing: 8) {
                Image("IconSearch").resizable().scaledToFit().frame(width: 15, height: 15).foregroundColor(.adaptiveSecondary)
                TextField(lang.current == .hindi ? "श्लोक खोजें…" : "Search verses…", text: $query)
                    .font(.system(size: 15))
                    .foregroundColor(.adaptiveText)
                    .focused($searchFocused)
                    .submitLabel(.search)
                    .accessibilityLabel(isHi ? "श्लोक खोजें" : "Search verses")
                if !query.isEmpty {
                    Button { query = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.adaptiveSecondary)
                    }
                    .accessibilityLabel(isHi ? "खोज साफ़ करें" : "Clear search")
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.adaptiveCard))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
            .padding(.horizontal, 16)
            .padding(.top, 8)

            // Feeling chips (only when no query)
            if query.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(feelings, id: \.1) { f in
                            Button {
                                query = f.1
                            } label: {
                                Text(f.0)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.adaptiveText)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .background(Capsule().fill(Color.adaptiveCard))
                                    .overlay(Capsule().stroke(Color.adaptiveHairline, lineWidth: 1))
                            }
                            .buttonStyle(SmoothPressStyle())
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.top, 10)
            }

            // Results
            ScrollView {
                LazyVStack(spacing: 10) {
                    if !query.isEmpty {
                        if results.isEmpty {
                            VStack(spacing: 8) {
                                Text("🪷")
                                    .font(.system(size: 30))
                                Text(lang.current == .hindi ? "कुछ नहीं मिला — दूसरा शब्द आज़माएँ" : "Nothing found — try another word")
                                    .font(.system(size: 14))
                                    .foregroundColor(.adaptiveSecondary)
                            }
                            .padding(.top, 50)
                        }
                        ForEach(results, id: \.ref) { v in
                            Button { selected = v } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(v.ref)
                                        .font(.system(size: 11, weight: .semibold))
                                        .tracking(1)
                                        .foregroundColor(.adaptiveGold)
                                    Text(lang.current == .hindi ? v.hindi : v.english)
                                        .font(lang.current == .hindi ? .system(size: 14) : .custom("Georgia", size: 14))
                                        .foregroundColor(.adaptiveText)
                                        .lineLimit(2)
                                        .multilineTextAlignment(.leading)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.adaptiveCard))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                            }
                            .buttonStyle(SmoothPressStyle())
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle(lang.current == .hindi ? "खोज" : "Search")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { searchFocused = true }
        .sheet(item: $selected) { v in
            NavigationStack { DailyVerseView(startVerse: v) }
        }
    }
}

// MARK: - More (menu from home button)
struct MoreView: View {
    @ObservedObject private var lang = LanguageManager.shared
    private var hi: Bool { lang.current == .hindi }
    @State private var showJar = false
    @State private var showMoodCover = false
    @State private var showDiya = false
    @State private var showChallenge = false
    @State private var showSituation = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                moreSection(hi ? "साधना" : "PRACTICE", rows: [
                    AnyView(moreButton("Mood Check", icon: "heart.text.square.fill", id: "more_mood") { showMoodCover = true }),
                    AnyView(moreButton(hi ? "विस्डम जार" : "Wisdom Jar", icon: "archivebox.fill", id: "more_wisdom_jar") { showJar = true }),
                    AnyView(moreButton(hi ? "अपना दीया जलाएँ" : "Light Your Diya", icon: "flame.fill", id: "more_diya") { showDiya = true }),
                    AnyView(moreButton(hi ? "दैनिक गीता चुनौती" : "Daily Gita Challenge", icon: "checkmark.seal.fill", id: "more_challenge") { showChallenge = true }),
                    AnyView(moreButton(hi ? "क्या चल रहा है?" : "What I'm Facing", icon: "compass.drawing", id: "more_situation") { showSituation = true }),
                    AnyView(moreRow("Daily Verse", icon: "book.fill", id: "more_daily_verse") { DailyVerseCover() }),
                    AnyView(moreRow(hi ? "प्रकृति की ध्वनियाँ" : "Ambient Sounds", icon: "speaker.wave.2.fill") { AmbientSoundsView() }),
                    AnyView(moreRow(hi ? "कृष्ण मार्गदर्शक" : "Krishna Guide", icon: "sparkles") { KrishnaGuideView() }),
                    AnyView(moreRow(hi ? "सूचनाएँ" : "Notifications", icon: "bell.fill") { NotificationsView() }),
                    AnyView(moreRow(hi ? "मेरी प्रगति" : "My Progress", icon: "chart.bar.fill") { ProgressView2() }),
                ])
                // This menu is now the single directory: everything that used to live
                // only on Home's tile grid has to be reachable from here.
                moreSection(hi ? "अभ्यास" : "PRACTICE LIBRARY", rows: [
                    AnyView(moreRow(hi ? "जप माला" : "Japa Mala · Prayer Counter", icon: "circle.grid.cross") { JapaMalaView() }),
                    AnyView(moreRow(hi ? "गीता पुस्तकालय" : "Gita Library", icon: "books.vertical.fill") { GitaLibraryView() }),
                    AnyView(moreRow(hi ? "अध्याय पाठ" : "Chapter Recitation", icon: "waveform", id: "more_recitation") { RecitationView() }),
                    AnyView(moreRow(hi ? "कृतज्ञता जार" : "Gratitude Jar", icon: "hands.and.sparkles.fill") { GratitudeJarView() }),
                ])
                moreSection(hi ? "सीखें" : "GROW", rows: [
                    AnyView(moreRow(hi ? "सीखें और बढ़ें" : "Learn & Grow", icon: "graduationcap.fill") { LearnView() }),
                    AnyView(moreRow(hi ? "चिंतन" : "Reflections", icon: "quote.bubble.fill") { ReflectionsView() }),
                ])
                moreSection(hi ? "आपके लिए" : "FOR YOU", rows: [
                    AnyView(moreRow(hi ? "श्लोक खोजें" : "Search Verses", icon: "magnifyingglass") { VerseSearchView() }),
                    AnyView(moreRow(hi ? "सेटिंग्स" : "Settings", icon: "gearshape.fill") { SettingsScreen() }),
                    AnyView(moreRow(hi ? "सहायता और सामान्य प्रश्न" : "Help & FAQ", icon: "question.circle.fill") { HelpFAQView() }),
                ])
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 30)
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle(hi ? "और" : "More")
        .fullScreenCover(isPresented: $showJar) { WisdomJarView(isPresented: $showJar) }
        // A full-screen cover, not a push: the picker + verse belong on 100% of
        // the screen (a pushed copy showed the tab bar and clipped the card).
        .fullScreenCover(isPresented: $showMoodCover) { MoodCoverView() }
        // The morning ritual lives here now: opened on purpose, never on launch.
        .fullScreenCover(isPresented: $showDiya) {
            DiyaRitualView { withAnimation(.easeInOut(duration: 0.4)) { showDiya = false } }
        }
        // One challenge a day, free, reachable from the directory as well as the
        // `krishnapath://challenge` deep link.
        .fullScreenCover(isPresented: $showChallenge) { DailyChallengeView() }
        .fullScreenCover(isPresented: $showSituation) { SituationFinderView() }
    }

    // MARK: card menu pieces

    private func moreSection(_ title: String, rows: [AnyView]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .tracking(1.6)
                .foregroundColor(.adaptiveSecondary)
            VStack(spacing: 8) {
                ForEach(rows.indices, id: \.self) { i in rows[i] }
            }
        }
    }

    /// Same look as `moreRow`, but for actions that present instead of pushing
    /// (the Wisdom Jar is a full-screen ritual, not a page in the stack).
    private func moreButton(_ title: String, icon: String, id: String? = nil,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) { moreRowLabel(title, icon: icon) }
            .buttonStyle(SmoothPressStyle())
            .accessibilityIdentifier(id ?? title)
            .accessibilityLabel(title)
    }

    private func moreRowLabel(_ title: String, icon: String) -> some View {
        HStack(spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.adaptiveGold)
                .frame(width: 38, height: 38)
                .background(Circle().fill(Color.adaptiveGold.opacity(0.13)))
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.adaptiveText)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.adaptiveGold.opacity(0.55))
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 9)
        .background(RoundedRectangle(cornerRadius: 17, style: .continuous)
            .fill(Color.adaptiveCard.opacity(0.96)))
        .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous)
            .stroke(Color.adaptiveHairline, lineWidth: 1))
    }

    private func moreRow<Content: View>(_ title: String, icon: String, id: String? = nil,
                                        @ViewBuilder destination: @escaping () -> Content) -> some View {
        NavigationLink { destination() } label: {
            HStack(spacing: 13) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.adaptiveGold)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Color.adaptiveGold.opacity(0.13)))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.adaptiveText)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.adaptiveGold.opacity(0.55))
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 9)
            .background(RoundedRectangle(cornerRadius: 17, style: .continuous)
                .fill(Color.adaptiveCard.opacity(0.96)))
            .overlay(RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(Color.adaptiveHairline, lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityIdentifier(id ?? title)
        .accessibilityLabel(title)
    }
}

// MARK: - Mini-lesson model (story → teaching → reflection)
struct MiniLesson: Identifiable, Equatable {
    let id: String
    let category: String
    let title: String
    let minutes: Int
    let story: String
    let teaching: String
    let reflection: String

    static let all: [MiniLesson] = [
        MiniLesson(id: "gita-101", category: "Gita", title: "What is Bhagavad Gita?", minutes: 5,
            story: "Two armies stand ready on the field of Kurukshetra. Between them, one chariot halts. Arjuna — the greatest warrior of his age — looks across the field and sees his own teachers, cousins, and friends on the other side. His bow slips from his hand. \"I cannot fight this,\" he says. The mightiest hero of the story begins it broken, confused, and asking for help.",
            teaching: "The Gita is not a war manual — it is a conversation between a struggling human and divine wisdom, held at the exact moment of collapse. Krishna does not tell Arjuna \"don't feel.\" He walks him through feeling, duty, self, and surrender, one step at a time. That is why it endures: it begins where every real person begins — stuck.",
            reflection: "What is your 'Kurukshetra' right now — the situation where you feel frozen between what you must do and what you feel?"),
        MiniLesson(id: "detachment", category: "Life", title: "Detachment in Daily Life", minutes: 7,
            story: "A farmer once asked a sage why his crops failed though he worked harder than anyone. The sage said: \"You water them like a servant anxious about payment. Water them like a gardener who loves the work.\" The farmer kept farming — but the terror left his hands. His harvest didn't change that season. His sleep did.",
            teaching: "Detachment is not caring less — it is releasing your grip on outcomes so your hands are free to do the work well. Krishna's formula: full effort, released result. The anxious farmer and the peaceful farmer do identical tasks; only one of them is also at peace.",
            reflection: "Where are you gripping an outcome so tightly that it is spoiling the work — and your sleep?"),
        MiniLesson(id: "fear", category: "Mind", title: "Overcoming Fear", minutes: 6,
            story: "When Arjuna finally asks Krishna to show His true form, he trembles — and asks for grace. Krishna shows him. But notice what Krishna says first: \"Fear not.\" Even the divine, when revealing something immense, begins by steadying the heart of the one watching. Fear is treated as natural, not shameful.",
            teaching: "The Gita never says the fearless feel nothing. It says the divine nature begins with fearlessness (16.1) — a quality you build, rep by rep, like strength. Every small brave act is one repetition. Fear shrinks when walked toward, never when waited out.",
            reflection: "What is the smallest brave step you have been postponing — and what would 'one rep' of it look like today?"),
        MiniLesson(id: "faith", category: "Relations", title: "The Power of Faith", minutes: 5,
            story: "Krishna lists four kinds of people who come to Him: the suffering, the curious, the seeker of wealth, and the wise (7.16). He then calls all four \"good.\" Not one is rejected for having a mixed or desperate motive. Even faith that begins broken is welcomed.",
            teaching: "Faith is not the absence of doubt — it is the willingness to walk with the doubt in your pocket. Krishna treats faith as an engine, not a certificate: whatever brings you honestly toward the good is already holy ground.",
            reflection: "Have you been waiting to feel 'pure enough' to begin? What would beginning with mixed motives look like?"),
        MiniLesson(id: "mindful", category: "Life", title: "Mindful Living", minutes: 4,
            story: "Krishna describes the yogi as a lamp in a windless place — steady, not because the lamp fights the wind, but because the place has been chosen well (6.19). The lamp's stillness is not willpower. It is environment plus practice.",
            teaching: "Mindfulness is less about forcing attention and more about choosing your winds. Phone placement, morning inputs, who you speak to first — these are the 'place' your lamp burns in. Arrange the room, and the flame steadies itself.",
            reflection: "Which 'wind' disturbs your flame most days — and can you remove it by one notch this week?"),
        MiniLesson(id: "dharma", category: "Gita", title: "Dharma & Duty", minutes: 8,
            story: "Arjuna's final objection is subtle: \"Better to die than kill my teachers.\" Krishna answers with the hardest teaching in the Gita: refusing your own duty because it is painful is still refusal. Your dharma is not chosen by comfort; it is assigned by who you are and where you stand.",
            teaching: "Dharma is not \"whatever feels right\" — it is \"what is mine to do.\" Krishna's standard: better your own path done imperfectly than another's done perfectly (18.47). The question is never \"is this easy?\" but \"is this mine?\"",
            reflection: "What duty are you avoiding right now because it is heavy — and is it actually yours to carry?"),
        MiniLesson(id: "peace", category: "Mind", title: "Finding Inner Peace", minutes: 5,
            story: "Near the end, Krishna gives His simplest recipe: give Me your mind, your heart, your offerings — \"and you will come to Me. Do not grieve\" (18.65). The whole path, in one sentence, offered at the end of the loudest chapter of the story.",
            teaching: "Peace, in the Gita, is not an achievement ladder — it is a return road. You do not climb to it; you walk back to it, daily, by remembrance. This is why two quiet minutes work better than a perfect week of self-improvement.",
            reflection: "What is your shortest route back to peace when the day goes wrong — and can you make it a ritual?"),
        MiniLesson(id: "compassion", category: "Relations", title: "Living with Compassion", minutes: 6,
            story: "Krishna's portrait of His dearest devotee begins with: \"Hating none, friendly and compassionate to all\" (12.13). Before discipline, before knowledge, before sacrifice — the first sign on the door is goodwill toward every living being.",
            teaching: "Compassion in the Gita is not a mood — it is a discipline of sight: the practice of seeing yourself in others (6.32). When you look at someone difficult and find the part of you that could become them, conflict loses its fuel.",
            reflection: "Think of the person who irritates you most. What fear of yours do they touch? That's where compassion starts.")
    ]
}

// MARK: - Learn & Grow (card list with filter chips)
struct LearnView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var lang = LanguageManager.shared

    private var isHi: Bool { lang.current == .hindi }

    private let categories = ["All", "Gita", "Life", "Mind", "Relations"]
    @State private var selectedCategory = "All"

    private var filteredItems: [MiniLesson] {
        selectedCategory == "All" ? MiniLesson.all : MiniLesson.all.filter { $0.category == selectedCategory }
    }

    var body: some View {
        ZStack {
                // Adaptive calm background (follows theme)
                Color.adaptiveBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(categories, id: \.self) { cat in
                                Button {
                                    Haptics.tap()
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        selectedCategory = cat
                                    }
                                } label: {
                                    Text(cat)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(selectedCategory == cat ? Color(red: 30/255, green: 24/255, blue: 14/255) : .adaptiveText)
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 8)
                                        .background(Capsule().fill(
                                            selectedCategory == cat ?
                                                AnyShapeStyle(Color.adaptiveGold) :
                                                AnyShapeStyle(Color.adaptiveCard)
                                        ))
                                        .overlay(Capsule().stroke(Color.adaptiveHairline, lineWidth: 1))
                                }
                                .buttonStyle(SmoothPressStyle())
                            }
                        }
                        .padding(16)
                    }

                // Card list
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredItems) { lesson in
                            NavigationLink { LessonDetailView(lesson: lesson) } label: {
                                LearnCard(title: lesson.title, category: lesson.category, minutes: lesson.minutes)
                            }
                            .buttonStyle(SmoothPressStyle())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
        }
        .navigationTitle(isHi ? "सीखें और बढ़ें" : "Learn & Grow")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Lesson detail (story → teaching → reflection)
struct LessonDetailView: View {
    let lesson: MiniLesson
    @ObservedObject private var lang = LanguageManager.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Header
                VStack(alignment: .leading, spacing: 6) {
                    Text(lesson.category.uppercased())
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(2)
                        .foregroundColor(.adaptiveGold)
                    Text(lesson.title)
                        .font(.custom("Georgia", size: 26).bold())
                        .foregroundColor(.adaptiveText)
                    Text("\(lesson.minutes) min · \(lang.current == .hindi ? "छोटा पाठ" : "mini-lesson")")
                        .font(.system(size: 12))
                        .foregroundColor(.adaptiveSecondary)
                }
                .padding(.top, 6)

                lessonSection(number: "1",
                              title: lang.current == .hindi ? "कहानी" : "The Story",
                              text: lesson.story)

                lessonSection(number: "2",
                              title: lang.current == .hindi ? "शिक्षा" : "The Teaching",
                              text: lesson.teaching)

                // Reflection: gold card, feels like a personal question
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Image("IconLotus").resizable().scaledToFit().frame(width: 15, height: 15).foregroundColor(.adaptiveGold)
                        Text(lang.current == .hindi ? "मंथन" : "Reflect")
                            .font(.system(size: 12, weight: .semibold))
                            .tracking(1.5)
                            .foregroundColor(.adaptiveGold)
                    }
                    Text(lesson.reflection)
                        .font(.custom("Georgia", size: 16).italic())
                        .lineSpacing(5)
                        .foregroundColor(.adaptiveText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.adaptiveGold.opacity(0.09)))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1))

                Text(lang.current == .hindi
                     ? "इस पर आज भर दिन सोचो — उत्तर जल्दी नहीं, सच्चा चाहिए।"
                     : "Carry this question with you today. The honest answer matters more than the quick one.")
                    .font(.system(size: 12))
                    .foregroundColor(.adaptiveSecondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar { ToolbarItem(placement: .navigationBarLeading) { NavigationBackButton() } }
    }

    private func lessonSection(number: String, title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(number)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .frame(width: 20, height: 20)
                    .background(Circle().fill(Color.adaptiveGold))
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .tracking(1.5)
                    .foregroundColor(.adaptiveSecondary)
            }
            Text(text)
                .font(.system(size: 15))
                .lineSpacing(6)
                .foregroundColor(.adaptiveText.opacity(0.92))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct LearnCard: View {
    let title: String
    let category: String
    let minutes: Int
    @ObservedObject private var lang = LanguageManager.shared

    private var isHi: Bool { lang.current == .hindi }

    var body: some View {
        HStack(spacing: 14) {
            // Thumbnail placeholder with icon
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.adaptiveGold.opacity(0.13))
                Image(categoryIcon(category))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)
                    .foregroundColor(.adaptiveGold)
            }
            .frame(width: 72, height: 72)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.adaptiveText)
                    .lineLimit(2)
                Text(isHi ? "\(minutes) मिनट पाठ" : "\(minutes) min read")
                    .font(.system(size: 12))
                    .foregroundColor(.adaptiveSecondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.adaptiveSecondary.opacity(0.6))
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color.adaptiveCard)
            .shadow(color: .black.opacity(0.10), radius: 8, y: 4))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(Color.adaptiveHairline, lineWidth: 1))
    }

    private func categoryIcon(_ cat: String) -> String {
        switch cat {
        case "Gita": return "book.fill"
        case "Life": return "heart.fill"
        case "Mind": return "brain.head.profile"
        case "Relations": return "person.2.fill"
        default: return "questionmark.circle.fill"
        }
    }
}

// MARK: - Reflections
//
// This screen used to be "Satsang Community": three posts attributed to invented
// people (Anjali, Rohan, Meera), with no backend, no way to post and no way to
// reply. That is fabricated social proof — it reads as fake to a user and is a
// real App Store risk (guideline 1.1.6).
//
// It is now an honest surface built only from things the user actually wrote:
// their gratitude jar, the verses they kept, and their own journal. Where there
// is nothing yet, it says so plainly and offers the shortest path to begin,
// rather than inventing content to fill the space.
struct ReflectionsView: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared

    private var hi: Bool { lang.current == .hindi }

    private var today: GitaVerse { verseOfTheDay() }

    /// Most recent first, capped so the screen stays a glance, not an archive.
    private var gratitude: [GratitudeEntry] {
        store.profile.gratitudeEntries.sorted { $0.date > $1.date }.prefix(5).map { $0 }
    }
    private var keptVerses: [SavedVerse] {
        store.savedVerses.sorted { $0.date > $1.date }.prefix(5).map { $0 }
    }
    private var journalEntries: [JournalEntry] {
        store.journal
            .filter { !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .sorted { $0.date > $1.date }
            .prefix(3).map { $0 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                todaysPrompt
                gratitudeSection
                keptSection
                journalSection
                footer
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 40)
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle(hi ? "चिंतन" : "Reflections")
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(hi ? "आपके अपने शब्द" : "YOUR OWN WORDS")
                .font(.system(size: 10, weight: .semibold))
                .tracking(2)
                .foregroundColor(.adaptiveGold)
            Text(hi
                 ? "कुछ भी यहाँ किसी और का नहीं है — जो आपने लिखा, वही यहाँ दिखता है।"
                 : "Nothing here belongs to anyone else. It is only what you have written.")
                .font(.system(size: 13))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// The same verse of the day the rest of the app shows, framed as a question
    /// to sit with rather than a card to dismiss.
    private var todaysPrompt: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel(hi ? "आज का चिंतन" : "TODAY'S REFLECTION", icon: "leaf.fill")
            VStack(alignment: .leading, spacing: 10) {
                Text(today.ref)
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1.5)
                    .foregroundColor(.adaptiveGold)
                Text(today.sanskrit)
                    .font(.custom("Georgia", size: 15))
                    .foregroundColor(.adaptiveText)
                    .fixedSize(horizontal: false, vertical: true)
                Text(hi ? today.hindi : today.english)
                    .font(.system(size: 14))
                    .foregroundColor(.adaptiveText)
                    .fixedSize(horizontal: false, vertical: true)
                if let step = hi ? today.actionHi.nonEmpty : today.action.nonEmpty {
                    Divider().overlay(Color.adaptiveHairline)
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "figure.walk")
                            .font(.system(size: 12))
                            .foregroundColor(.adaptiveGold)
                        Text(step)
                            .font(.system(size: 13))
                            .foregroundColor(.adaptiveSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(card)
        }
    }

    @ViewBuilder
    private var gratitudeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel(hi ? "कृतज्ञता" : "GRATITUDE", icon: "hands.and.sparkles.fill")
            if gratitude.isEmpty {
                emptyCard(hi ? "अभी जार खाली है।" : "Your gratitude jar is empty for now.",
                          hint: hi ? "एक पंक्ति लिखें जिसके लिए आज आप कृतज्ञ हैं।"
                                   : "Write one line for something you are grateful for today.") {
                    GratitudeJarView()
                }
            } else {
                ForEach(gratitude) { entry in
                    VStack(alignment: .leading, spacing: 5) {
                        Text(entry.text)
                            .font(.system(size: 14))
                            .foregroundColor(.adaptiveText)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.system(size: 10))
                            .foregroundColor(.adaptiveSecondary)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(card)
                }
            }
        }
    }

    @ViewBuilder
    private var keptSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel(hi ? "जो श्लोक आपने रखे" : "WORDS YOU KEPT",
                         icon: "bookmark.fill")
            if keptVerses.isEmpty {
                emptyCard(hi ? "अभी कोई श्लोक सहेजा नहीं गया।"
                             : "You haven't kept any verses yet.",
                          hint: hi ? "किसी भी श्लोक पर ♥ दबाकर उसे यहाँ रखें।"
                                   : "Tap ♥ on any verse to keep it here.") {
                    BookmarksView()
                }
            } else {
                ForEach(keptVerses) { saved in
                    NavigationLink {
                        DailyVerseView()
                    } label: {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 11))
                                .foregroundColor(.adaptiveGold)
                                .padding(.top, 2)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(hi ? "भगवद् गीता · \(saved.id)" : "Bhagavad Gita \u{00B7} \(saved.id)")
                                    .font(.system(size: 10, weight: .semibold))
                                    .tracking(1.2)
                                    .foregroundColor(.adaptiveGold)
                                Text(saved.text ?? (hi ? "सहेजा गया श्लोक" : "A verse you kept."))
                                    .font(.system(size: 13))
                                    .foregroundColor(.adaptiveText)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(card)
                    }
                    .buttonStyle(SmoothPressStyle())
                }
            }
        }
    }

    @ViewBuilder
    private var journalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel(hi ? "आपके जर्नल से" : "FROM YOUR JOURNAL", icon: "text.book.closed.fill")
            if journalEntries.isEmpty {
                emptyCard(hi ? "जर्नल अभी खाली है।" : "Your journal is empty for now.",
                          hint: hi ? "आज जो मन में है, दो पंक्तियों में लिखें।"
                                   : "Write two lines about what is on your mind today.") {
                    JournalView()
                }
            } else {
                ForEach(journalEntries) { entry in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            if let mood = entry.mood {
                                Text(mood)
                                    .font(.system(size: 10, weight: .semibold))
                                    .tracking(1.0)
                                    .foregroundColor(.adaptiveGold)
                            }
                            Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.system(size: 10))
                                .foregroundColor(.adaptiveSecondary)
                        }
                        Text(entry.text)
                            .font(.custom("Georgia", size: 13.5))
                            .foregroundColor(.adaptiveText)
                            .lineLimit(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(card)
                }
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            Divider().overlay(Color.adaptiveHairline)
            Text(hi
                 ? "यह सब आपके डिवाइस पर ही रहता है। कोई खाता नहीं, कोई सर्वर नहीं।"
                 : "All of this stays on your device. No account, no server, nothing shared.")
                .font(.system(size: 11))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
    }

    // MARK: Building blocks

    private var card: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color.adaptiveCard)
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.adaptiveHairline, lineWidth: 1))
    }

    private func sectionLabel(_ text: String, icon: String) -> some View {
        HStack(spacing: 7) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundColor(.adaptiveGold)
            Text(text)
                .font(.system(size: 10, weight: .semibold))
                .tracking(1.6)
                .foregroundColor(.adaptiveSecondary)
        }
    }

    /// An honest empty state: it names the gap and offers the shortest way to fill it.
    private func emptyCard<Destination: View>(
        _ title: String, hint: String,
        @ViewBuilder destination: @escaping () -> Destination
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.adaptiveText)
            Text(hint)
                .font(.system(size: 12))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
            NavigationLink { destination() } label: {
                HStack(spacing: 5) {
                    Text(hi ? "शुरू करें" : "Begin")
                        .font(.system(size: 12, weight: .semibold))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundColor(.adaptiveGold)
            }
            .buttonStyle(SmoothPressStyle())
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(card)
    }
}

private extension String {
    /// `nil` when empty, so optional UI fields collapse cleanly.
    var nonEmpty: String? { isEmpty ? nil : self }
}



// MARK: - Weekly reflection report (Profile)
struct WeeklyReportCard: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared

    var body: some View {
        let report = store.weeklyReport()
        let isHi = lang.current == .hindi
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 13))
                    .foregroundColor(.adaptiveGold)
                Text(isHi ? "आपका सप्ताह" : "Your Week")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.5)
                    .foregroundColor(.adaptiveSecondary)
                Spacer()
                Text(Date.now.formatted(.dateTime.week()))
                    .font(.system(size: 10))
                    .foregroundColor(.adaptiveSecondary)
            }

            if report.totalPicks == 0 {
                Text(isHi ? "इस हफ्ते कोई भावना नहीं चुकी — जब मन करे, फीलिंग चुनें।"
                          : "No feelings checked this week yet — tap Mood Check when you like.")
                    .font(.system(size: 12))
                    .foregroundColor(.adaptiveSecondary)
            } else {
                // 7-day mini bars
                HStack(alignment: .bottom, spacing: 7) {
                    ForEach(0..<7, id: \.self) { i in
                        let h = report.perDay[i]
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.adaptiveGold.opacity(h == 0 ? 0.18 : 0.75))
                            .frame(height: CGFloat(6 + min(h, 5) * 8))
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 46)

                HStack(spacing: 6) {
                    Text(isHi ? "\(report.totalPicks) भावनाएँ"
                              : "\(report.totalPicks) mood check\(report.totalPicks == 1 ? "" : "s")")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.adaptiveText)
                    if let top = report.topMood {
                        Text(isHi ? "· सबसे अधिक: \(top)" : "· most felt: \(top)")
                            .font(.system(size: 12))
                            .foregroundColor(.adaptiveSecondary)
                    }
                    if report.meditationCount > 0 {
                        Text(isHi ? "· \(report.meditationCount) ध्यान" : "· \(report.meditationCount) meditation\(report.meditationCount == 1 ? "" : "s")")
                            .font(.system(size: 12))
                            .foregroundColor(.adaptiveSecondary)
                    }
                }

                if report.reflectionCount > 0 {
                    Text(isHi ? "\(report.reflectionCount) चिंतन इस हफ्ते — शाबाश।"
                              : "\(report.reflectionCount) journal reflections this week — beautiful.")
                        .font(.system(size: 11))
                        .foregroundColor(.adaptiveSecondary)
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
    }
}

// MARK: - Mood Journey: 7-day mood check-in pattern (from the mood log)
struct MoodJourneyCard: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared

    private var days: [(label: String, count: Int, isToday: Bool)] {
        let cal = Calendar.current
        let fmt = DateFormatter(); fmt.dateFormat = "yyyy-MM-dd"
        let lbl = DateFormatter(); lbl.dateFormat = "E"
        return (0..<7).reversed().map { off in
            let d = cal.date(byAdding: .day, value: -off, to: Date())!
            let key = fmt.string(from: d)
            return (lbl.string(from: d), store.profile.moodLogByDay[key]?.count ?? 0, off == 0)
        }
    }

    private var topMood: String? {
        let cal = Calendar.current
        let fmt = DateFormatter(); fmt.dateFormat = "yyyy-MM-dd"
        var counts: [String: Int] = [:]
        for off in 0..<7 {
            let key = fmt.string(from: cal.date(byAdding: .day, value: -off, to: Date())!)
            for m in store.profile.moodLogByDay[key] ?? [] { counts[m, default: 0] += 1 }
        }
        return counts.max { $0.value < $1.value }?.key
    }

    var body: some View {
        let isHi = lang.current == .hindi
        let total = days.reduce(0) { $0 + $1.count }
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "chart.xyaxis.line")
                    .font(.system(size: 13))
                    .foregroundColor(.adaptiveGold)
                Text(isHi ? "आपकी भावना यात्रा" : "Your Mood Journey")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.5)
                    .foregroundColor(.adaptiveSecondary)
                Spacer()
            }

            if total == 0 {
                Text(isHi ? "फीलिंग चुनना शुरू करें — यहाँ आपका हफ़्ता दिखेगा।"
                          : "Start checking in with your feelings — your week will appear here.")
                    .font(.system(size: 12))
                    .foregroundColor(.adaptiveSecondary)
            } else {
                HStack(alignment: .bottom, spacing: 7) {
                    ForEach(days.indices, id: \.self) { i in
                        let d = days[i]
                        VStack(spacing: 5) {
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(d.count > 0
                                      ? AnyShapeStyle(Color.adaptiveGold.opacity(d.isToday ? 1.0 : 0.55))
                                      : AnyShapeStyle(Color.adaptiveHairline))
                                .frame(height: d.count > 0 ? CGFloat(14 + min(d.count, 5) * 11) : 5)
                            Text(d.label)
                                .font(.system(size: 9, weight: d.isToday ? .bold : .regular))
                                .foregroundColor(d.isToday ? .adaptiveText : .adaptiveSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(d.label): \(d.count) mood check\(d.count == 1 ? "" : "s")")
                    }
                }
                .frame(height: 82, alignment: .bottom)

                HStack(spacing: 6) {
                    Text(isHi ? "\(total) चेक-इन इस हफ़्ते" : "\(total) check-in\(total == 1 ? "" : "s") this week")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.adaptiveText)
                    if let top = topMood {
                        Text(isHi ? "· सबसे अधिक: \(top)" : "· most felt: \(top)")
                            .font(.system(size: 12))
                            .foregroundColor(.adaptiveSecondary)
                    }
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .accessibilityElement(children: .contain)
    }
}
