import SwiftUI

// MARK: - Root: splash → onboarding or main shell
struct ContentView: View {
    @ObservedObject private var store = AppStore.shared
    @Environment(\.colorScheme) private var scheme
    @State private var splashDone = false

    var body: some View {
        ZStack {
            if splashDone {
                if store.profile.onboarded {
                    MainShellView()
                } else {
                    OnboardingFlowView()
                }
            } else {
                SplashView()
                    .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.5), value: splashDone)
        .task {
            #if DEBUG
            // Visual QA: `--seed-onboarded` jumps straight to the shell with the ritual due.
            if ProcessInfo.processInfo.arguments.contains("--seed-onboarded") {
                store.profile.onboarded = true
                store.profile.diyaRitualDoneDay = ""
                UserDefaults.standard.set(true, forKey: "kpd.debugForceRitual")
                store.persist()
            }
            #endif
            // Hold the branded splash just long enough to register, then hand over.
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            splashDone = true
        }
    }
}

// MARK: - Splash: full-screen wallpaper (same art as the launch screen) + lotus
struct SplashView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var glow = false

    var body: some View {
        ZStack {
            GeometryReader { geo in
                Image("SplashArt")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            }
            .ignoresSafeArea()
            .overlay(
                LinearGradient(colors: [.clear, .black.opacity(scheme == .dark ? 0.30 : 0.10)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            )

            VStack(spacing: 16) {
                Spacer()
                Image("LogoMark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 96, height: 96)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.adaptiveGold.opacity(0.55), lineWidth: 1))
                    .shadow(color: .black.opacity(0.35), radius: 14, y: 6)
                    .scaleEffect(glow ? 1.0 : 0.92)
                    .opacity(glow ? 1.0 : 0.4)
                Text("Krishna Path Daily")
                    .font(.custom("Georgia", size: 22).bold())
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.45), radius: 3, y: 1)
                Text("A  C A L M E R  Y O U")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(3)
                    .foregroundColor(.white.opacity(0.9))
                    .shadow(color: .black.opacity(0.45), radius: 3, y: 1)
                Spacer()
                Spacer()
            }
            .padding(.bottom, 60)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) { glow = true }
        }
    }
}

// MARK: - Onboarding: 3 pages + Get Started + gentle notification ask
struct OnboardingFlowView: View {
    @State private var page = 0
    @State private var nameInput = ""
    @State private var appear = false
    @State private var notifAsk = false
    @ObservedObject private var lang = LanguageManager.shared

    private var isHi: Bool { lang.current == .hindi }

    private var pages: [(image: String, title: String, sub: String)] {
        [
            ("onboarding_01_night",
             isHi ? "और शांति\nअपने दैनिक जीवन में" : "More Peace\nIn Your Daily Life",
             isHi ? "सदाकालीन ज्ञान से स्पष्टता, शक्ति और सुख पाएँ।" : "Find clarity, strength and happiness with timeless wisdom."),
            ("onboarding_02_night",
             isHi ? "वास्तविक जीवन के लिए\nमार्गदर्शन" : "Guidance\nFor Real Life",
             isHi ? "आधुनिक जीवन के लिए गीता के व्यावहारिक पाठ।" : "Practical lessons from the Bhagavad Gita for modern living."),
            ("onboarding_03_night",
             isHi ? "आप अकेले\nनहीं हैं" : "You Are\nNot Alone",
             isHi ? "कृष्ण का ज्ञान सदा आपके साथ है।" : "Krishna's wisdom is always with you.")
        ]
    }

    var body: some View {
        ZStack {
            if notifAsk {
                NotifAskView(name: nameInput)
                    .transition(.opacity)
            } else if page < 3 {
                fullImage(pages[page].image)
                VStack(spacing: 0) {
                    Spacer()
                    // Scrim makes white type readable on ANY art, day or night.
                    VStack(spacing: 14) {
                        Text(pages[page].title)
                            .font(.custom("Georgia", size: 30).bold())
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.55), radius: 5, x: 0, y: 2)
                        Text(pages[page].sub)
                            .font(.system(size: 14))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white.opacity(0.92))
                            .shadow(color: .black.opacity(0.55), radius: 4, x: 0, y: 1)
                            .padding(.horizontal, 30)
                    }
                    .padding(.vertical, 18)
                    .background(
                        Rectangle()
                            .fill(LinearGradient(colors: [.clear, .black.opacity(0.38), .black.opacity(0.52)],
                                                 startPoint: .top, endPoint: .bottom))
                            .ignoresSafeArea(edges: .bottom)
                    )
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 14)

                    HStack {
                        Button(isHi ? "छोड़ें" : "Skip") { withAnimation { page = 3 } }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.5), radius: 3, y: 1)
                        Spacer()
                        Button {
                            Haptics.tap()
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) { page += 1 }
                        } label: {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                                .frame(width: 52, height: 52)
                                .background(Circle().fill(Color(red: 0.976, green: 0.905, blue: 0.686)))
                                .overlay(Circle().stroke(Color.black.opacity(0.25), lineWidth: 0.5))
                                .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
                                .accessibilityLabel(isHi ? "अगला पेज" : "Next page")
                        }
                        .buttonStyle(SmoothPressStyle())
                    }
                    .padding(.horizontal, 28)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                    .background(Color.black.opacity(0.38).ignoresSafeArea(edges: .bottom))

                    HStack(spacing: 8) {
                        ForEach(0..<3, id: \.self) { i in
                            Circle()
                                .fill(i == page ? Color.white : Color.white.opacity(0.35))
                                .frame(width: 7, height: 7)
                        }
                    }
                    .padding(.bottom, 18)
                }
                .onAppear { withAnimation(.easeOut(duration: 0.6)) { appear = true } }
            } else {
                getStarted
            }
        }
        .animation(.easeInOut(duration: 0.3), value: notifAsk)
        .ignoresSafeArea()
    }

    private func fullImage(_ name: String) -> some View {
        // Pin the layout frame to the screen — scaledToFill on a wide image
        // would otherwise widen the whole ZStack and push controls off-screen.
        GeometryReader { geo in
            Image(name)
                .resizable()
                .scaledToFill()
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
                .overlay(Color.black.opacity(0.22))
                .id(name)
                .transition(.opacity)
        }
        .ignoresSafeArea()
    }

    private var getStarted: some View {
        ZStack {
            GeometryReader { geo in
                Image("getstarted_day")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            }
            .ignoresSafeArea()
            VStack(spacing: 16) {
                Spacer()
                Image("LogoMark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 88, height: 88)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color.adaptiveGold.opacity(0.5), lineWidth: 1))
                    .shadow(radius: 10)
                Text(isHi ? "अपनी यात्रा\nशुरू करें" : "Begin Your\nJourney")
                    .font(.custom("Georgia", size: 30).bold())
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(red: 0.30, green: 0.20, blue: 0.08))
                    .shadow(color: .white.opacity(0.5), radius: 3, x: 0, y: 1)
                Text(isHi ? "एक शांत मन। एक उज्जवल आप।" : "A calmer mind. A brighter you.")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.35, green: 0.26, blue: 0.14))
                    .shadow(color: .white.opacity(0.45), radius: 2, x: 0, y: 1)

                TextField(isHi ? "आपका नाम (वैकल्पिक)" : "Your name (optional)", text: $nameInput)
                    .textFieldStyle(.plain)
                    .multilineTextAlignment(.center)
                    .font(.system(size: 15))
                    .foregroundColor(Color(red: 0.25, green: 0.18, blue: 0.10))
                    .padding(.vertical, 12)
                    .padding(.horizontal, 20)
                    .background(Capsule().fill(Color.white.opacity(0.88)))
                    .overlay(Capsule().stroke(Color.adaptiveGold.opacity(0.55), lineWidth: 1))
                    .padding(.horizontal, 44)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.words)

                Button {
                    Haptics.medium()
                    finishOnboarding()
                } label: {
                    Text(isHi ? "कृष्ण के साथ शुरू करें" : "Begin with Krishna")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Capsule().fill(Color(red: 0.075, green: 0.11, blue: 0.20)))
                        .shadow(color: .black.opacity(0.25), radius: 10, y: 5)
                        .padding(.horizontal, 44)
                }
                .buttonStyle(SmoothPressStyle())

                Button {
                    finishOnboarding()
                } label: {
                    Text(isHi ? "मेरा खाता पहले से है" : "I already have an account")
                        .font(.system(size: 13))
                        .foregroundColor(Color(red: 0.25, green: 0.18, blue: 0.10))
                        .underline()
                }
                .padding(.top, 2)
                Spacer()
            }
            .padding(.bottom, 24)
        }
    }

    /// Onboarding finish now routes through the gentle notification ask,
    /// so the daily verse can actually reach the lock screen.
    private func finishOnboarding() {
        // Dismiss the name field's keyboard before presenting the sheet.
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        notifAsk = true
    }
}

// MARK: - One-time notification permission moment (Apple HIG-friendly:
// custom in-app context first, real system prompt only on explicit yes)
struct NotifAskView: View {
    let name: String
    @ObservedObject private var lang = LanguageManager.shared
    @State private var asking = false

    var body: some View {
        let isHi = lang.current == .hindi
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer()
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.adaptiveGold)
                    .padding(26)
                    .background(Circle().fill(Color.adaptiveGold.opacity(0.13)))
                    .scaleEffect(asking ? 0.97 : 1.0)
                Text(isHi ? "हर सुबह एक कोमल स्मरण" : "A gentle reminder\neach morning")
                    .font(.custom("Georgia", size: 22).bold())
                    .multilineTextAlignment(.center)
                    .foregroundColor(.adaptiveText)
                Text(isHi ? "एक शांत श्लोक, हर सुबह। कभी स्पैम नहीं — कभी भी बंद कर सकते हैं।"
                          : "One quiet verse at sunrise. No spam, ever — turn it off anytime.")
                    .font(.system(size: 14))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.adaptiveSecondary)
                    .padding(.horizontal, 30)
                Spacer()

                Button {
                    asking = true
                    Task {
                        _ = await NotificationCenterManager.shared.requestAccess()
                        // Completing onboarding flips the parent state; this view swaps out.
                        AppStore.shared.completeOnboarding(name: name)
                    }
                } label: {
                    HStack(spacing: 8) {
                        if asking { ProgressView().tint(Color(red: 30/255, green: 24/255, blue: 14/255)) }
                        Text(isHi ? "स्मरण चालू करें" : "Allow Reminders")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Capsule().fill(Color.adaptiveGold))
                }
                .buttonStyle(SmoothPressStyle())
                .disabled(asking)
                .padding(.horizontal, 28)

                Button {
                    AppStore.shared.completeOnboarding(name: name)
                } label: {
                    Text(isHi ? "अभी नहीं" : "Not now")
                        .font(.system(size: 14))
                        .foregroundColor(.adaptiveSecondary)
                        .padding(.vertical, 10)
                }
                .padding(.bottom, 26)

                Text(isHi ? "सेटिंग्स → सूचनाएँ से कभी भी बदलें।"
                          : "Change anytime in Settings → Notifications.")
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary.opacity(0.7))
                    .padding(.bottom, 16)
            }
        }
    }
}

// MARK: - Main shell: TabView on iPhone, sidebar split view on iPad
struct MainShellView: View {
    @Environment(\.horizontalSizeClass) private var hSize
    @State private var tab = UserDefaults.standard.integer(forKey: "kpd.lastTab")
    @ObservedObject private var journalLock = JournalLockManager.shared
    @State private var showMood = false
    /// The daily challenge is a cover at the shell, like the mood picker: a deep
    /// link can land on it from any tab, and it must not depend on Home's stack.
    @State private var showChallenge = false
    @State private var showSituation = false
    @State private var milestone: Int?
    @State private var showSoundPlayer = false
    /// iPad sidebar: the Jar is a full-screen cover, never a push — the ritual
    /// hides all nav chrome and owns 100% of the screen (its own comment says
    /// so); pushing it produced a chevron that dismissed the wrong context.
    @State private var sidebarJarCover = false
    /// Automation entry to the Jar (`--open-jar`): the shell owns this cover so
    /// the debug flag can drive it without touching Home.
    @State private var debugJarCover = false
    @ObservedObject private var lang = LanguageManager.shared
    @ObservedObject private var paywall = PaywallStore.shared
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var deepLink = DeepLink.shared

    var body: some View {
        shell
            // Automated first-frame measurement of the mood cover (simctl runs).
            // Marks the same "mood.present" probe the Home button sets.
            .onAppear {
                #if DEBUG
                PerfProbe.mark("shell.appear")
                if ProcessInfo.processInfo.arguments.contains("--probe-mood-present") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        PerfProbe.mark("mood.present")
                        showMood = true
                    }
                }
                if ProcessInfo.processInfo.arguments.contains("--open-jar") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        debugJarCover = true
                    }
                }
                #endif
            }
            .fullScreenCover(isPresented: $debugJarCover) {
                WisdomJarView(isPresented: $debugJarCover)
            }
            .onChange(of: deepLink.pendingRoute) { _, route in
                guard let route else { return }
                switch route {
                case .meditate: tab = 1
                case .journal:  tab = 2
                case .mood:
                    PerfProbe.mark("mood.present")   // same probe the Home button sets — the deep link IS a user tap for measurement
                    showMood = true                  // MoodPickerView consumes pendingMood
                case .verse, .dailyVerse:
                    tab = 0                        // Open Home before its daily-verse cover is presented
                case .mala, .library, .gratitude, .progress, .path, .reset:
                    tab = 0                        // HomeView consumes pendingHomeNav
                case .jar:
                    // Same cover the iPad sidebar presents — the ritual is
                    // always a full-screen cover, never a push (see its own
                    // comment on the state declaration).
                    sidebarJarCover = true
                case .todayStep:
                    tab = 0                        // today's step lives on Home
                case .challenge:
                    tab = 0                        // Open Home behind the cover, then present it
                    showChallenge = true
                case .situation:
                    tab = 0
                    showSituation = true
                }
                deepLink.pendingRoute = nil
            }
            .tint(Color.theme(Color(red: 0.55, green: 0.40, blue: 0.14), Color(red: 224/255, green: 184/255, blue: 110/255)))

            .fullScreenCover(isPresented: $showMood) {
                MoodCoverView()
            }
            .fullScreenCover(isPresented: $showChallenge) {
                DailyChallengeView()
            }
            .fullScreenCover(isPresented: $showSituation) {
                SituationFinderView()
            }
            // The paywall is a layer inside the shell, not a sheet — a nested sheet
            // could be suppressed (dead speaker button) or tear down the screen that
            // asked for it. See PaywallOverlay.
            .overlay { PaywallOverlay() }
            // Streak milestone celebration (7/21/30/50/100 days)
            .onAppear {
                checkMilestone()
                PerfProbe.since("launch.start", "shell first frame")
                // The diya ritual no longer interrupts the cold open. A user's first
                // opening should be the app itself, not a ceremony — the ritual now
                // lives at More → Light Your Diya, where it is opened on purpose.
            }
            .overlay {
                if let m = milestone {
                    MilestoneView(days: m) { withAnimation { milestone = nil } }
                        .transition(.opacity)
                        .zIndex(10)
                }
            }
            .overlay { ToastOverlay().zIndex(11) }
            // Ambient sound started anywhere (sounds list, meditation, "Shubh Ratri"
            // night ritual) stays controllable everywhere — pause or stop without
            // going back to the Sounds screen.
            .overlay(alignment: .bottom) {
                NowPlayingBar(onTap: { showSoundPlayer = true })
                    .padding(.bottom, hSize == .regular ? 14 : 62)
                    .zIndex(9)
            }
            .sheet(isPresented: $showSoundPlayer) {
                SoundPlayerSheet()
                    .presentationDetents([.height(320)])
                    .presentationDragIndicator(.visible)
            }
    }

    @ViewBuilder
    private var shell: some View {
        if hSize == .regular {
            iPadSidebar
        } else {
            // iOS 18 `Tab` API: each destination is described once, which is what
            // lets the system place it in the bar, the sidebar, and the new tab
            // customisation sheet without three copies of the same label.
            TabView(selection: $tab) {
                Tab(loc(.home), systemImage: "house.fill", value: 0) {
                    HomeView(showMood: $showMood, tab: $tab)
                }
                Tab(loc(.meditate), systemImage: "wind", value: 1) {
                    MeditationView()
                }
                Tab(loc(.journal), systemImage: "book.closed.fill", value: 2) {
                    journalTab
                }
                Tab(loc(.profile), systemImage: "person.crop.circle.fill", value: 3) {
                    ProfileView(tab: $tab)
                }
            }
            .onAppear { journalLock.evaluateInitialLock() }
            // SINGLE tab-change handler: persistence + one-shot journal lock prompt.
            .onChange(of: tab) { _, newTab in
                UserDefaults.standard.set(newTab, forKey: "kpd.lastTab")
                // Arriving at a locked Journal triggers at most one authentication
                // prompt (re-entrancy-guarded inside JournalLockManager).
                if newTab == 2 && !journalLock.isUnlocked {
                    journalLock.authenticate()
                }
            }
        }
    }

    /// The Journal carries the privacy lock, so it is defined once and reused by
    /// the phone tab bar and the iPad detail pane rather than duplicated.
    private var journalTab: some View {
        ZStack {
            JournalView()
            if !journalLock.isUnlocked { JournalLockView() }
        }
        .onAppear { journalLock.evaluateInitialLock() }
    }

    // iPad: real split view — sidebar navigation, detail content. iPhone keeps TabView.
    private var iPadSidebar: some View {
        NavigationSplitView {
            List {
                Section(loc(.practice)) {
                    sidebarButton(loc(.home), icon: "house.fill", index: 0)
                    sidebarButton(loc(.meditate), icon: "wind", index: 1)
                    sidebarButton(loc(.journal), icon: "book.closed.fill", index: 2)
                    sidebarButton(loc(.profile), icon: "person.crop.circle.fill", index: 3)
                }
                Section(loc(.explore)) {
                    NavigationLink { MoodCoverHost() } label: { Label(loc(.moodCheck), systemImage: "heart.text.square.fill") }
                    NavigationLink { DailyVerseView() } label: { Label(loc(.dailyVerse), systemImage: "book.fill") }
                    NavigationLink { AmbientSoundsView() } label: { Label(loc(.sounds), systemImage: "speaker.wave.2.fill") }
                    NavigationLink { KrishnaGuideView() } label: { Label(loc(.krishnaGuide), systemImage: "sparkles") }
                    NavigationLink { LearnView() } label: { Label(loc(.learnGrow), systemImage: "graduationcap.fill") }
                    NavigationLink { ReflectionsView() } label: { Label(loc(.reflections), systemImage: "quote.bubble.fill") }
                    NavigationLink { JapaMalaView() } label: { Label(loc(.japaMala), systemImage: "circle.grid.cross") }
                    NavigationLink { GitaLibraryView() } label: { Label(loc(.gitaLibrary), systemImage: "books.vertical.fill") }
                    NavigationLink { GratitudeJarView() } label: { Label(loc(.gratitude), systemImage: "hands.and.sparkles.fill") }
                    Button {
                        sidebarJarCover = true
                    } label: { Label(loc(.wisdomJar), systemImage: "archivebox.fill") }
                        .buttonStyle(.plain)
                }
                Section(loc(.yourSpace)) {
                    NavigationLink { ProgressView2() } label: { Label(loc(.myProgress), systemImage: "chart.line.uptrend.xyaxis") }
                    NavigationLink { BookmarksView() } label: { Label(loc(.savedVerses), systemImage: "bookmark.fill") }
                    NavigationLink { NotificationsView() } label: { Label(loc(.notifications), systemImage: "bell.fill") }
                }
            }
            .navigationTitle("Krishna Path Daily")
            .listStyle(.sidebar)
        } detail: {
            detail
        }
        .fullScreenCover(isPresented: $sidebarJarCover) {
            WisdomJarView(isPresented: $sidebarJarCover)
        }
    }

    private func sidebarButton(_ title: String, icon: String, index: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) { tab = index }
        } label: {
            Label(title, systemImage: icon)
                .foregroundColor(tab == index ? Color.adaptiveGold : Color.primary)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(tab == index ? [.isSelected] : [])
    }

    @ViewBuilder
    private var detail: some View {
        switch tab {
        case 0: HomeView(showMood: $showMood, tab: $tab)
        case 1: MeditationView()
        case 2:
            // Same privacy lock on iPad — one behavior on every device.
            journalTab
                .onChange(of: tab) { _, newTab in
                    if newTab == 2 && !journalLock.isUnlocked { journalLock.authenticate() }
                }
        default: ProfileView(tab: $tab)
        }
    }




    private func checkMilestone() {
        if let m = store.newMilestone() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeInOut(duration: 0.35)) { milestone = m }
                SoundEffects.streak()
                // A milestone is an arrival, not an acknowledgement — give it the
                // one haptic pattern that builds. It is used nowhere else.
                Haptics.celebrate()
            }
        }
    }
}

// MARK: - Streak milestone celebration
struct MilestoneView: View {
    let days: Int
    let onDismiss: () -> Void
    @ObservedObject private var lang = LanguageManager.shared
    @State private var appeared = false

    private var message: (String, String) {
        switch days {
        case 7: return ("A full week of showing up.", "पूरा एक हफ्ता — तुम आए, यही बड़ी बात है।")
        case 21: return ("21 days — a habit is taking root.", "21 दिन — आदत जड़ें जमा रही है।")
        case 30: return ("One month of calm. This is who you are now.", "एक महीने की शांति। अब यह तुम्हारी पहचान है।")
        case 50: return ("50 days. Few reach here — you did.", "50 दिन। यहाँ कम लोग पहुँचते हैं — तुम पहुँचे।")
        default: return ("100 days of devotion. Krishna is smiling.", "100 दिन की साधना। कृष्ण प्रसन्न हैं।")
        }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
                .onTapGesture(perform: onDismiss)
            PetalFallView()
                .ignoresSafeArea()
                .zIndex(1)
            VStack(spacing: 16) {
                Text("🔥")
                    .font(.system(size: 56))
                    .scaleEffect(appeared ? 1.0 : 0.3)
                Text("\(days)")
                    .font(.custom("Georgia", size: 64).bold())
                    .foregroundColor(.adaptiveGold)
                    .scaleEffect(appeared ? 1.0 : 0.5)
                Text(lang.current == .hindi ? "दिन की बढ़त" : "day streak")
                    .font(.system(size: 13, weight: .semibold))
                    .tracking(2)
                    .foregroundColor(.white.opacity(0.7))
                Text(lang.current == .hindi ? message.1 : message.0)
                    .font(.custom("Georgia", size: 17))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 10)
                Button {
                    onDismiss()
                } label: {
                    Text(lang.current == .hindi ? "आगे बढ़ें 🪷" : "Keep going 🪷")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                        .padding(.horizontal, 30)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.adaptiveGold))
                }
                .buttonStyle(SmoothPressStyle())
                .padding(.top, 6)
            }
            .padding(32)
            .background(RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 20/255, green: 28/255, blue: 48/255), Color(red: 10/255, green: 16/255, blue: 32/255)], startPoint: .top, endPoint: .bottom)))
            .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(Color.adaptiveGold.opacity(0.5), lineWidth: 1))
            .shadow(color: .black.opacity(0.4), radius: 30, y: 10)
            .padding(36)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 30)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1)) { appeared = true }
        }
        .accessibilityLabel(lang.current == .hindi ? "\(days) दिन की बढ़त पूरी!" : "\(days) day streak milestone!")
    }
}

// MARK: - Mood picker presented as its own full screen
struct MoodCoverView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        MoodPickerView { dismiss() }
    }
}

// iPad sidebar pushes the picker; its Back button pops the NavigationStack
struct MoodCoverHost: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        MoodPickerView { dismiss() }
    }
}


// MARK: - Home (showcase: wallpaper, greeting, quote card, guidance, 6-tile grid)
struct HomeView: View {
    @Binding var showMood: Bool
    @Binding var tab: Int
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var deepLink = DeepLink.shared
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }
    @Environment(\.colorScheme) private var scheme
    @State private var showVerse = false
    @State private var showLearn = false
    @State private var showReflections = false
    @State private var showSounds = false
    @State private var showGuide = false
    @State private var showMala = false
    @State private var showLibrary = false
    @State private var showGratitude = false
    @State private var showProgress = false
    @State private var showTodayPath = false
    @State private var showReset = false
    @State private var showJar = false
    @State private var showSleep = false
    @State private var breatheIn = false   // slow Ken Burns + glow rhythm
    /// Gentle return after 3+ days away — no guilt, no streak talk.
    @State private var welcomeBack = false
    /// The daily-return loop: yesterday's ritual offered back with one tap, and
    /// the new-day streak acknowledgment. Both decided by AppStore on appear, so
    /// the rules ("only before today's practice", "once per day per value") live
    /// in one tested place instead of in view state.
    @State private var continueRitual: RitualKind?
    @State private var streakAck: (days: Int, isNew: Bool)?
    @State private var showDiya = false
    /// Weekly insight — "Krishna notices" — shown at most once a week.
    @State private var weeklyInsight: AppStore.WeeklyReport?
    /// Infinite ambient animations keep XCUITest from reaching quiescence,
    /// so they run only for real users — tests get a still, deterministic UI.
    private var isUITesting: Bool { NSClassFromString("XCTestCase") != nil }

    var body: some View {
        NavigationStack {
            ZStack {
                // Static wallpaper — the user asked for NO movement. Stillness reads as calm.
                Image(scheme == .dark ? "home_night" : "home_day")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                // Time-of-day tint: warm mornings, clear midday, amber evening, deep night
                LinearGradient(colors: [timeOfDayTint.opacity(0.85), timeOfDayTint.opacity(0.4)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                LinearGradient(colors: [.clear, .black.opacity(scheme == .dark ? 0.45 : 0.18)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                .onAppear {
                    if !isUITesting && !UIAccessibility.isReduceMotionEnabled { breatheIn = true }
                    weeklyInsight = weeklyInsightIfDue()
                    continueRitual = store.continueSuggestion()
                    streakAck = store.acknowledgeNewDay()
                    // Load the mood glyphs during Home's idle moment so the picker's
                    // first frame is layout only — this is what "instant" costs.
                    // CoverArt adds the 941×1672 sunrise + logo bitmaps.
                    MoodArt.warm()
                    CoverArt.warm()
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(greeting)
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.85))
                                Text(store.profile.name)
                                    .font(.custom("Georgia", size: 26).bold())
                                    .foregroundColor(.white)
                            }
                            Spacer()
                            // Diya flame-days — quiet devotion, no fire emoji, no shame
                            if store.diyaDaysLabel >= 2 {
                                HStack(spacing: 5) {
                                    Text("🪔").font(.system(size: 12))
                                    Text("\(store.diyaDaysLabel)")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(Color(red: 0.984, green: 0.902, blue: 0.741))
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .glassCapsule()
                                .accessibilityLabel(isHi ? "\(store.diyaDaysLabel) दिन दीया जलाया" : "\(store.diyaDaysLabel) days of lighting the diya")
                            }
                            NavigationLink { MoreView() } label: {
                                Image(systemName: "line.3.horizontal")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.adaptiveGold)
                                    .frame(width: 38, height: 38)
                                    .glassCircle()
                            }
                            .accessibilityLabel(isHi ? "और मेनू" : "More menu")
                        }
                        .padding(.top, 6)

                        // First-run coach tip — vanishes forever after the first mood pick
                        if !store.profile.coachMoodTipSeen {
                            Button {
                                withAnimation(.easeOut(duration: 0.3)) { store.profile.coachMoodTipSeen = true }
                                store.persist()
                                showMood = true
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "hand.tap.fill")
                                        .font(.system(size: 14))
                                        .foregroundColor(.adaptiveGold)
                                    Text(lang.current == .hindi
                                         ? "नीचे कोई भी भावना दबाएं — कृष्ण उत्तर देंगे 🪷"
                                         : "Tap any feeling below — Krishna answers with a verse 🪷")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.white)
                                        .multilineTextAlignment(.leading)
                                    Spacer(minLength: 0)
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(.adaptiveGold)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color(red: 12/255, green: 20/255, blue: 34/255).opacity(0.6)))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1))
                            }
                            .buttonStyle(SmoothPressStyle())
                            .accessibilityLabel(isHi ? "संकेत: नीचे कोई भाव छुएँ" : "Tip: tap any feeling below")
                            .transition(.opacity)
                        }

                        // Continue where you left off — the one-tap resume of
                        // yesterday's ritual. Exists only before today's practice;
                        // once the day has its practice, the loop is closed and
                        // the card is gone (see continueSuggestion).
                        if let ritual = continueRitual {
                            Button {
                                Haptics.tap()
                                continueRitual = nil
                                switch ritual {
                                case .mood: PerfProbe.mark("mood.present"); showMood = true
                                case .jar: showJar = true
                                case .diya: showDiya = true
                                case .breathe: withAnimation(.easeInOut(duration: 0.25)) { tab = 1 }
                                case .verse: showVerse = true
                                case .mala: showMala = true
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: continueSymbol(ritual))
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(.adaptiveGold)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(isHi ? "वहीं से जारी रखें" : "Continue where you left off")
                                            .font(.custom("Georgia", size: 15).bold())
                                            .foregroundColor(.white)
                                        Text(continueSubtitle(ritual))
                                            .font(.system(size: 12))
                                            .foregroundColor(.white.opacity(0.75))
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(.adaptiveGold)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 13)
                                .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color(red: 12/255, green: 20/255, blue: 34/255).opacity(0.55)))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(Color.adaptiveGold.opacity(0.4), lineWidth: 1))
                            }
                            .buttonStyle(SmoothPressStyle())
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel(isHi ? "कल का अभ्यास जारी रखें" : "Continue yesterday's practice")
                            .transition(.opacity)
                        }

                        // New-day acknowledgment: the streak, seen once a day.
                        // Deliberately quiet — milestones get the celebration.
                        if let ack = streakAck, store.profile.streakDays >= 2 {
                            HStack(spacing: 5) {
                                Text("🔥").font(.system(size: 12))
                                Text(isHi ? "\(ack.days) दिन की बढ़त" : "\(ack.days)-day streak")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(Color(red: 0.984, green: 0.902, blue: 0.741))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color.white.opacity(0.10)))
                            .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
                            .accessibilityLabel(isHi ? "\(ack.days) दिन की लगातार साधना" : "\(ack.days) day streak")
                            .transition(.opacity)
                        }

                        // THE CORE LOOP — how are you feeling? Everything else is secondary.
                        Button {
                            PerfProbe.mark("mood.present")
                            showMood = true
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "heart.text.square.fill")
                                    .font(.system(size: 26))
                                    .foregroundColor(Color(red: 0.25, green: 0.18, blue: 0.08))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(lang.current == .hindi ? "आज आपके मन पर क्या है?" : "What weighs on your heart today?")
                                        .font(.custom("Georgia", size: 17).bold())
                                        .foregroundColor(Color(red: 0.25, green: 0.18, blue: 0.08))
                                    Text(lang.current == .hindi ? "अर्जुन भी यहीं खड़ा था — उत्तर सुनिए" : "Arjuna stood here too — hear the answer")
                                        .font(.system(size: 12.5))
                                        .foregroundColor(Color(red: 0.32, green: 0.24, blue: 0.11))
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(Color(red: 0.25, green: 0.18, blue: 0.08))
                            }
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(LinearGradient(colors: [Color(red: 0.984, green: 0.902, blue: 0.741),
                                                              Color(red: 0.945, green: 0.816, blue: 0.573)],
                                                     startPoint: .topLeading, endPoint: .bottomTrailing)))
                            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(Color.white.opacity(0.4), lineWidth: 0.7))
                            .shadow(color: .black.opacity(scheme == .dark ? 0.30 : 0.14), radius: 12, y: 5)
                        }
                        .buttonStyle(SmoothPressStyle())
                        .accessibilityLabel(isHi ? "आज मन पर क्या है? मूड पिकर खोलें" : "What weighs on your heart today? Open the mood picker")

                        // THE SECOND DOOR — the Wisdom Jar. Mood = you tell the app;
                        // the jar = you stop choosing and let a message find you.
                        jarDoor

                        quoteCard

                        // Daily Sankalpa — fresh intention every morning
                        sankalpaCard

                        // KRISHNA NOTICES — weekly mood insight, warm and rare.
                        if let wi = weeklyInsight, let top = wi.topMood {
                            WeeklyInsightCard(report: wi, topMood: top) {
                                withAnimation(.easeOut(duration: 0.3)) { weeklyInsight = nil }
                            }
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }

                        // Festival mode — special verse card on holy days
                        if let f = FestivalEngine.today() {
                            FestivalCard(festival: f)
                        }

                        // Sleep mode — after 10pm the app winds down with you
                        if let sleep = SleepBannerModel.current(isHi: lang.current == .hindi) {
                            Button { showSleep = true } label: {
                                HStack(spacing: 12) {
                                    Image("IconMoon").resizable().scaledToFit()
                                        .frame(width: 26, height: 26)
                                        .foregroundColor(VerseShareCard.paleGold)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(sleep.title)
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(.white)
                                        Text(sleep.subtitle)
                                            .font(.system(size: 11))
                                            .foregroundColor(.white.opacity(0.7))
                                            .lineLimit(2)
                                    }
                                    Spacer()
                                    Text(sleep.cta)
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 7)
                                        .background(Capsule().fill(VerseShareCard.gold))
                                }
                                .padding(13)
                                .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color(red: 10/255, green: 14/255, blue: 28/255).opacity(0.72)))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(VerseShareCard.gold.opacity(0.4), lineWidth: 1))
                            }
                            .buttonStyle(SmoothPressStyle())
                            .accessibilityLabel(sleep.title)
                        }

                        // Daily karma — one tiny real-world act of devotion
                        karmaCard

                        NavigationLink { DailyVerseView() } label: {
                            HStack(spacing: 14) {
                                Image(systemName: "sun.max.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(Color(red: 0.42, green: 0.30, blue: 0.08))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(loc(.guidance))
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(Color(red: 0.25, green: 0.18, blue: 0.08))
                                    Text(isHi ? "वर्तमान में रहो। तुम्हारा प्रयास कभी व्यर्थ नहीं।" : "Stay in the present. Your effort is never wasted.")
                                        .font(.system(size: 13))
                                        .foregroundColor(Color(red: 0.32, green: 0.24, blue: 0.11))
                                }
                                Spacer()
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(Color(red: 0.25, green: 0.18, blue: 0.08).opacity(0.85))
                            }
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(LinearGradient(colors: [Color(red: 0.984, green: 0.902, blue: 0.741),
                                                              Color(red: 0.945, green: 0.816, blue: 0.573)],
                                                     startPoint: .topLeading, endPoint: .bottomTrailing)))
                            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(Color.white.opacity(0.35), lineWidth: 0.7))
                            .shadow(color: .black.opacity(scheme == .dark ? 0.30 : 0.12), radius: 10, y: 5)
                        }
                        .buttonStyle(SmoothPressStyle())

                        practiceRow

                        // The full directory, one tap away. Twelve tiles used to
                        // duplicate this menu on Home and bury the two real doors.
                        NavigationLink { MoreView() } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "square.grid.2x2.fill")
                                    .font(.system(size: 13, weight: .semibold))
                                Text(lang.current == .hindi ? "सभी सुविधाएँ देखें" : "Explore all features")
                                    .font(.system(size: 13, weight: .semibold))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .semibold))
                            }
                            .foregroundColor(.adaptiveGold)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.white.opacity(scheme == .dark ? 0.06 : 0.14)))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1))
                        }
                        .buttonStyle(SmoothPressStyle())
                    }
                    .padding(20)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showLearn) { LearnView() }
            .navigationDestination(isPresented: $showReflections) { ReflectionsView() }
            .navigationDestination(isPresented: $showSounds) { AmbientSoundsView() }
            .navigationDestination(isPresented: $showGuide) { KrishnaGuideView() }
            .navigationDestination(isPresented: $showMala) { JapaMalaView() }
            .navigationDestination(isPresented: $showLibrary) { GitaLibraryView() }
            .navigationDestination(isPresented: $showGratitude) { GratitudeJarView() }
            .navigationDestination(isPresented: $showProgress) { ProgressView2() }
            .navigationDestination(isPresented: $showTodayPath) { TodayPathView() }
            .navigationDestination(isPresented: $showReset) { ResetPracticeView() }
        }
        .fullScreenCover(isPresented: $showVerse) { DailyVerseCover() }
        .fullScreenCover(isPresented: $showSleep) { SleepRitualView() }
        .fullScreenCover(isPresented: $showDiya) {
            DiyaRitualView { withAnimation(.easeInOut(duration: 0.4)) { showDiya = false } }
        }
        .fullScreenCover(isPresented: $showJar) { WisdomJarView(isPresented: $showJar) }
        .onReceive(deepLink.$pendingHomeNav) { route in
            guard let route else { return }
            withAnimation(.easeInOut(duration: 0.25)) {
                if route == .verse || route == .dailyVerse { showVerse = true }
                if route == .mala { showMala = true }
                if route == .library { showLibrary = true }
                if route == .gratitude { showGratitude = true }
                if route == .progress { showProgress = true }
                if route == .path { showTodayPath = true }
                if route == .reset { showReset = true }
            }
            deepLink.pendingHomeNav = nil
        }
    }

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        let isHi = LanguageManager.shared.current == .hindi
        if isHi { return h < 12 ? loc(.goodMorning) : h < 17 ? loc(.goodAfternoon) : loc(.goodEvening) }
        return h < 12 ? "Good Morning ☀️" : h < 17 ? "Good Afternoon 🌤" : "Good Evening 🌙"
    }

    private var quoteCard: some View {
        let v = DailyVerse.todays()
        let isHi = LanguageManager.shared.current == .hindi
        return VStack(alignment: .leading, spacing: 10) {
            Text("\"\(isHi ? v.hindi : v.english)\"")
                .font(isHi ? .system(size: 15) : .custom("Georgia", size: 16))
                .foregroundColor(.white)
                .lineSpacing(4)
                .lineLimit(4)
            Text(isHi ? "— भगवद् गीता · \(v.ref)" : "— Bhagavad Gita · \(v.ref)")
                .font(.system(size: 12))
                .foregroundColor(Color(red: 0.976, green: 0.905, blue: 0.686))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(Color(red: 12/255, green: 20/255, blue: 34/255).opacity(0.72)))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
            .stroke(Color(red: 0.976, green: 0.905, blue: 0.686).opacity(0.3), lineWidth: 1))
    }

    // Daily Sankalpa: one small honest intention, deterministic per day
    private var sankalpaCard: some View {
        let isHi = lang.current == .hindi
        let sankalpa = store.todaysSankalpa()
        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: "sunrise.fill")
                .font(.system(size: 18))
                .foregroundColor(Color.adaptiveGold)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 4) {
                Text(isHi ? "आज का संकल्प" : "TODAY'S INTENTION · SANKALPA")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.2)
                    .foregroundColor(Color(red: 0.976, green: 0.905, blue: 0.686))
                Text(isHi ? sankalpa.hindi : sankalpa.text)
                    .font(isHi ? .system(size: 14) : .custom("Georgia", size: 14).italic())
                    .foregroundColor(.white)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(Color(red: 12/255, green: 20/255, blue: 34/255).opacity(0.55)))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .stroke(Color.adaptiveGold.opacity(0.22), lineWidth: 1))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isHi ? "आज का संकल्प: \(sankalpa.hindi)" : "Today's Intention: \(sankalpa.text)")
    }

    // Time-of-day wallpaper tint — the app feels alive with the day
    private var timeOfDayTint: Color {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<11:  return Color(red: 1.0, green: 0.85, blue: 0.55).opacity(0.14)  // sunrise gold
        case 11..<17: return Color.clear                                              // clear midday
        case 17..<20: return Color(red: 0.95, green: 0.6, blue: 0.35).opacity(0.16)  // amber evening
        default:      return Color(red: 0.1, green: 0.15, blue: 0.3).opacity(0.22)   // deep night
        }
    }

    // Daily karma task — one tiny real-world act, checked off for the day
    private var karmaCard: some View {
        let isHi = lang.current == .hindi
        let karma = store.todaysKarma()
        let done = store.karmaDoneToday
        return Button {
            guard !done else { return }
            Haptics.medium()
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { store.completeKarma() }
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: done ? "checkmark.circle.fill" : "hands.sparkles.fill")
                    .font(.system(size: 18))
                    .foregroundColor(done ? Color.green.opacity(0.9) : Color.adaptiveGold)
                    .padding(.top, 2)
                VStack(alignment: .leading, spacing: 4) {
                    Text(isHi ? "आज का कर्म" : "Today's Karma")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(1.2)
                        .foregroundColor(Color(red: 0.976, green: 0.905, blue: 0.686))
                    Text(isHi ? karma.hindi : karma.text)
                        .font(isHi ? .system(size: 14) : .custom("Georgia", size: 14).italic())
                        .foregroundColor(.white)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                    if done {
                        Text(isHi ? "आज के लिए पूर्ण 🪷" : "Done for today 🪷")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.green.opacity(0.9))
                            .padding(.top, 2)
                            .transition(.opacity)
                    } else {
                        Text(isHi ? "पूरा करने के लिए टैप करें" : "Tap when done")
                            .font(.system(size: 11))
                            .foregroundColor(.white.opacity(0.55))
                            .padding(.top, 2)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(red: 12/255, green: 20/255, blue: 34/255).opacity(0.55)))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.adaptiveGold.opacity(done ? 0.12 : 0.22), lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isHi ? "आज का कर्म: \(karma.hindi)" : "Today's Karma: \(karma.text)")
        .accessibilityHint(done ? "Already completed" : "Double-tap to mark as done")
    }

    private func continueSymbol(_ ritual: RitualKind) -> String {
        switch ritual {
        case .mood: return "heart.text.square.fill"
        case .jar: return "archivebox.fill"
        case .diya: return "flame.fill"
        case .breathe: return "wind"
        case .verse: return "book.fill"
        case .mala: return "circle.grid.cross"
        }
    }

    private func continueSubtitle(_ ritual: RitualKind) -> String {
        let hi = lang.current == .hindi
        switch ritual {
        case .mood: return hi ? "आपका भाव चेक-इन यहीं है" : "Your mood check-in is waiting"
        case .jar: return hi ? "विस्डम जार यहीं है" : "The Wisdom Jar is waiting"
        case .diya: return hi ? "दीया यहीं है" : "The diya is waiting"
        case .breathe: return hi ? "दो धीमी साँसें यहीं हैं" : "Two quiet breaths are waiting"
        case .verse: return hi ? "आज का श्लोक यहीं है" : "Today's verse is waiting"
        case .mala: return hi ? "जप माला यहीं है" : "The japa mala is waiting"
        }
    }

    /// The Wisdom Jar door: gold-framed jar art + the invitation, built natively
    /// so it scales on every iPhone rather than being a flat screenshot.
    private var jarDoor: some View {
        let isHi = lang.current == .hindi
        return Button {
            Haptics.tap()
            showJar = true
        } label: {
            HStack(spacing: 14) {
                Image(scheme == .dark ? "WisdomJarNight" : "WisdomJarWarm")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 74, height: 74)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color(red: 0.94, green: 0.80, blue: 0.48).opacity(0.75), lineWidth: 1))
                VStack(alignment: .leading, spacing: 4) {
                    Text(isHi ? "विस्डम जार" : "Wisdom Jar")
                        .font(.custom("Georgia", size: 22).bold())
                        .foregroundColor(Color(red: 0.98, green: 0.88, blue: 0.62))
                    Text(isHi ? "आँखें बंद करो। 1 या 2 कार्ड चुनो।" : "Close your eyes. Pick 1 or 2.")
                        .font(.system(size: 12.5))
                        .foregroundColor(.white.opacity(0.88))
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color(red: 0.98, green: 0.88, blue: 0.62))
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 8/255, green: 22/255, blue: 42/255),
                                              Color(red: 14/255, green: 16/255, blue: 30/255)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing)))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(LinearGradient(colors: [Color(red: 0.99, green: 0.87, blue: 0.58),
                                                Color(red: 0.83, green: 0.62, blue: 0.26)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 1.4))
            .shadow(color: Color(red: 0.95, green: 0.75, blue: 0.35).opacity(scheme == .dark ? 0.22 : 0.14),
                    radius: 14, y: 4)
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel(isHi ? "विस्डम जार। आँखें बंद करो, एक या दो कार्ड चुनो।"
                                : "Wisdom Jar. Close your eyes. Pick one or two cards.")
    }

    /// Four practice doors, not twelve. Everything else already lives in the More
    /// directory — the old grid duplicated that entire menu on Home and pushed the
    /// two things that matter (mood, jar) underneath it.
    private var practiceRow: some View {
        let tiles: [(String, String, Int)] = [
            ("wind", "Meditation", 1),
            ("book.closed.fill", loc(.journal), 2),
            ("circle.grid.cross", lang.current == .hindi ? "जप माला" : "Japa Mala", 14),
            ("speaker.wave.2.fill", loc(.sounds), 12),
        ]
        let cols = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)
        return LazyVGrid(columns: cols, spacing: 10) {
            ForEach(tiles, id: \.1) { tile in
                Button {
                    Haptics.tap()
                    switch tile.2 {
                    case 1, 2: tab = tile.2
                    case 12: showSounds = true
                    case 14: showMala = true
                    default: break
                    }
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: tile.0)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.adaptiveGold)
                        Text(tile.1)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 86)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(red: 12/255, green: 20/255, blue: 34/255).opacity(scheme == .dark ? 0.62 : 0.52)))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.adaptiveGold.opacity(0.24), lineWidth: 1))
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(tile.1)
            }
        }
    }
}

// MARK: - Krishna Notices (weekly mood insight — warm, rare, zero gamification)
struct WeeklyInsightCard: View {
    let report: AppStore.WeeklyReport
    let topMood: String
    var onDismiss: () -> Void
    @ObservedObject private var lang = LanguageManager.shared

    private var hi: Bool { lang.current == .hindi }
    private var moodHi: String {
        MoodItem.all.first(where: { $0.titleEn == topMood })?.titleHi ?? topMood
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "sparkle")
                .font(.system(size: 15))
                .foregroundColor(.adaptiveGold)
            VStack(alignment: .leading, spacing: 3) {
                Text(hi ? "कृष्ण देखते हैं" : "Krishna notices")
                    .font(.custom("Georgia", size: 15).bold())
                    .foregroundColor(.adaptiveText)
                Text(hi ? "इस हफ़्ते आप सबसे ज़्यादा \(moodHi) की ओर आए।"
                        : "This week you reached for \(topMood.lowercased()) most.")
                    .font(.system(size: 12.5))
                    .foregroundColor(.adaptiveSecondary)
            }
            Spacer()
            Button {
                UserDefaults.standard.set(AppStore.shared.dayKey(), forKey: "kpd.insightDismissedDay")
                onDismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.adaptiveSecondary)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Color.adaptiveSecondary.opacity(0.12)))
            }
            .accessibilityLabel(hi ? "साप्ताहिक विचार बंद करें" : "Dismiss weekly insight")
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(Color.adaptiveCard.opacity(0.96)))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .stroke(Color.adaptiveGold.opacity(0.3), lineWidth: 1))
        .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
    }
}

extension HomeView {
    /// Due when there's enough history (3+ picks) and not dismissed in the last 7 days.
    func weeklyInsightIfDue() -> AppStore.WeeklyReport? {
        let report = AppStore.shared.weeklyReport()
        guard report.totalPicks >= 3, report.topMood != nil else { return nil }
        if let dismissed = UserDefaults.standard.string(forKey: "kpd.insightDismissedDay") {
            if let then = DateFormatter.yyyyMMdd.date(from: dismissed),
               let days = Calendar.current.dateComponents([.day], from: then, to: Date()).day,
               days < 7 { return nil }
        }
        return report
    }
}

extension DateFormatter {
    static let yyyyMMdd: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()
}
