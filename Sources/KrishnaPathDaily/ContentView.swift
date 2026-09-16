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

    private let pages: [(image: String, title: String, sub: String)] = [
        ("onboarding_01_night", "More Peace\nIn Your Daily Life", "Find clarity, strength and happiness with timeless wisdom."),
        ("onboarding_02_night", "Guidance\nFor Real Life", "Practical lessons from the Bhagavad Gita for modern living."),
        ("onboarding_03_night", "You Are\nNot Alone", "Krishna's wisdom is always with you.")
    ]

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
                        Button("Skip") { withAnimation { page = 3 } }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.5), radius: 3, y: 1)
                        Spacer()
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) { page += 1 }
                        } label: {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                                .frame(width: 52, height: 52)
                                .background(Circle().fill(Color(red: 0.976, green: 0.905, blue: 0.686)))
                                .overlay(Circle().stroke(Color.black.opacity(0.25), lineWidth: 0.5))
                                .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
                                .accessibilityLabel("Next page")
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
                Text("Begin Your\nJourney")
                    .font(.custom("Georgia", size: 30).bold())
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(red: 0.30, green: 0.20, blue: 0.08))
                    .shadow(color: .white.opacity(0.5), radius: 3, x: 0, y: 1)
                Text("A calmer mind. A brighter you.")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.35, green: 0.26, blue: 0.14))
                    .shadow(color: .white.opacity(0.45), radius: 2, x: 0, y: 1)

                TextField("Your name (optional)", text: $nameInput)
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
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    finishOnboarding()
                } label: {
                    Text("Begin with Krishna")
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
                    Text("I already have an account")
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
    @State private var milestone: Int?
    @State private var showDiyaRitual = false
    @ObservedObject private var lang = LanguageManager.shared
    @ObservedObject private var paywall = PaywallStore.shared
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var deepLink = DeepLink.shared

    var body: some View {
        shell
            .onChange(of: deepLink.pendingRoute) { route in
                guard let route else { return }
                switch route {
                case .meditate: tab = 1
                case .journal:  tab = 2
                case .mood:     showMood = true   // MoodPickerView consumes pendingMood
                case .verse:    break             // Home quote card is the verse surface
                case .mala, .library, .gratitude, .guided:
                    tab = 0                        // HomeView consumes pendingHomeNav
                }
                deepLink.pendingRoute = nil
            }
            .tint(Color.theme(Color(red: 0.55, green: 0.40, blue: 0.14), Color(red: 224/255, green: 184/255, blue: 110/255)))

            .fullScreenCover(isPresented: $showMood) {
                MoodCoverView()
            }
            // Paywall is attached at the ROOT level, not to the shell — a sheet
            // attached under a presented fullScreenCover is silently suppressed by
            // UIKit, which made the verse speaker button (inside MoodCoverView)
            // feel completely dead. Root attachment presents above everything.
            PaywallSheetHost()
            // Streak milestone celebration (7/21/30/50/100 days)
            .onAppear {
                checkMilestone()
                // The morning ritual replaces the cold open on the first launch of each day.
                // Skipped after 10pm — the ritual is a morning gesture, not a bedtime gate.
                if !isUITestRunner {
                    let hour = Calendar.current.component(.hour, from: Date())
                    let debugForce = ProcessInfo.processInfo.arguments.contains("--seed-onboarded")
                        || UserDefaults.standard.bool(forKey: "kpd.debugForceRitual")
                    let isMorningRitualHour = debugForce || (4..<21).contains(hour)
                    if isMorningRitualHour && AppStore.shared.needsDiyaRitual() {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                            withAnimation(.easeInOut(duration: 0.4)) { showDiyaRitual = true }
                        }
                    }
                }
            }
            .overlay {
                if let m = milestone {
                    MilestoneView(days: m) { withAnimation { milestone = nil } }
                        .transition(.opacity)
                        .zIndex(10)
                }
            }
            .overlay { ToastOverlay().zIndex(11) }
            .fullScreenCover(isPresented: $showDiyaRitual) {
                DiyaRitualView { withAnimation(.easeInOut(duration: 0.4)) { showDiyaRitual = false } }
            }
    }

    @ViewBuilder
    private var shell: some View {
        if hSize == .regular {
            iPadSidebar
        } else {
            TabView(selection: $tab) {
                HomeView(showMood: $showMood, tab: $tab).tag(0).tabItem { Label(loc(.home), systemImage: "house.fill") }
                MeditationView().tag(1).tabItem { Label(loc(.meditate), systemImage: "wind") }
                ZStack {
                    JournalView()
                    if !journalLock.isUnlocked { JournalLockView() }
                }
                .tag(2)
                .tabItem { Label(loc(.journal), systemImage: "book.closed.fill") }
                ProfileView(tab: $tab).tag(3).tabItem { Label(loc(.profile), systemImage: "person.crop.circle.fill") }
            }
            .onAppear { journalLock.evaluateInitialLock() }
            // SINGLE tab-change handler: persistence + one-shot journal lock prompt.
            .onChange(of: tab) { newTab in
                UserDefaults.standard.set(newTab, forKey: "kpd.lastTab")
                // Arriving at a locked Journal triggers at most one authentication
                // prompt (re-entrancy-guarded inside JournalLockManager).
                if newTab == 2 && !journalLock.isUnlocked {
                    journalLock.authenticate()
                }
            }
        }
    }

    // iPad: real split view — sidebar navigation, detail content. iPhone keeps TabView.
    private var iPadSidebar: some View {
        NavigationSplitView {
            List {
                Section("Practice") {
                    sidebarButton(loc(.home), icon: "house.fill", index: 0)
                    sidebarButton(loc(.meditate), icon: "wind", index: 1)
                    sidebarButton(loc(.journal), icon: "book.closed.fill", index: 2)
                    sidebarButton(loc(.profile), icon: "person.crop.circle.fill", index: 3)
                }
                Section("Explore") {
                    NavigationLink { MoodCoverHost() } label: { Label(loc(.moodCheck), systemImage: "heart.text.square.fill") }
                    NavigationLink { DailyVerseView() } label: { Label(loc(.dailyVerse), systemImage: "book.fill") }
                    NavigationLink { AmbientSoundsView() } label: { Label(loc(.sounds), systemImage: "speaker.wave.2.fill") }
                    NavigationLink { KrishnaGuideView() } label: { Label(loc(.krishnaGuide), systemImage: "sparkles") }
                    NavigationLink { LearnView() } label: { Label(loc(.learnGrow), systemImage: "graduationcap.fill") }
                    NavigationLink { CommunityView() } label: { Label(loc(.community), systemImage: "person.2.fill") }
                    NavigationLink { JapaMalaView() } label: { Label("Japa Mala · Prayer Counter", systemImage: "circle.grid.cross") }
                    NavigationLink { GitaLibraryView() } label: { Label("Gita Library", systemImage: "books.vertical.fill") }
                    NavigationLink { GratitudeJarView() } label: { Label("Gratitude", systemImage: "hands.and.sparkles.fill") }
                    NavigationLink { GuidedMeditationView() } label: { Label(LanguageManager.shared.current == .hindi ? "मार्गदर्शित ध्यान" : "Guided", systemImage: "figure.meditation") }
                }
                Section("You") {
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
            ZStack {
                JournalView()
                if !journalLock.isUnlocked { JournalLockView() }
            }
            .onAppear { journalLock.evaluateInitialLock() }
            .onChange(of: tab) { newTab in
                if newTab == 2 && !journalLock.isUnlocked { journalLock.authenticate() }
            }
        default: ProfileView(tab: $tab)
        }
    }

    private var isUITestRunner: Bool { NSClassFromString("XCTestCase") != nil }

    private func checkMilestone() {
        if let m = store.newMilestone() {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeInOut(duration: 0.35)) { milestone = m }
                SoundEffects.streak()
                UINotificationFeedbackGenerator().notificationOccurred(.success)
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

/// Root-level paywall presentation so it can appear over ANY fullScreenCover
/// (mood picker, verse, sleep ritual) — a sheet on a covered view never shows.
struct PaywallSheetHost: View {
    @ObservedObject private var paywall = PaywallStore.shared
    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .sheet(isPresented: $paywall.showPaywall) {
                NavigationStack { PaywallView() }
                    .presentationDetents([.large])
            }
    }
}

// MARK: - Home (showcase: wallpaper, greeting, quote card, guidance, 6-tile grid)
struct HomeView: View {
    @Binding var showMood: Bool
    @Binding var tab: Int
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var deepLink = DeepLink.shared
    @ObservedObject private var lang = LanguageManager.shared
    @Environment(\.colorScheme) private var scheme
    @State private var showVerse = false
    @State private var showLearn = false
    @State private var showCommunity = false
    @State private var showSounds = false
    @State private var showGuide = false
    @State private var showMala = false
    @State private var showLibrary = false
    @State private var showGratitude = false
    @State private var showGuided = false
    @State private var showSleep = false
    @State private var breatheIn = false   // slow Ken Burns + glow rhythm
    /// Gentle return after 3+ days away — no guilt, no streak talk.
    @State private var welcomeBack = false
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
                                .background(Capsule().fill(.ultraThinMaterial))
                                .accessibilityLabel("\(store.diyaDaysLabel) days of lighting the diya")
                            }
                            NavigationLink { MoreView() } label: {
                                Image(systemName: "line.3.horizontal")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.adaptiveGold)
                                    .frame(width: 38, height: 38)
                                    .background(Circle().fill(.ultraThinMaterial))
                            }
                            .accessibilityLabel("More menu")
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
                            .accessibilityLabel("Tip: tap any feeling below")
                            .transition(.opacity)
                        }

                        // THE CORE LOOP — how are you feeling? Everything else is secondary.
                        Button { showMood = true } label: {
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
                        .accessibilityLabel("What weighs on your heart today? Open the mood picker")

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
                                    Text("Stay in the present. Your effort is never wasted.")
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

                        sixTileGrid
                    }
                    .padding(20)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showLearn) { LearnView() }
            .navigationDestination(isPresented: $showCommunity) { CommunityView() }
            .navigationDestination(isPresented: $showSounds) { AmbientSoundsView() }
            .navigationDestination(isPresented: $showGuide) { KrishnaGuideView() }
            .navigationDestination(isPresented: $showMala) { JapaMalaView() }
            .navigationDestination(isPresented: $showLibrary) { GitaLibraryView() }
            .navigationDestination(isPresented: $showGratitude) { GratitudeJarView() }
            .navigationDestination(isPresented: $showGuided) { GuidedMeditationView() }
        }
        .fullScreenCover(isPresented: $showVerse) { DailyVerseCover() }
        .fullScreenCover(isPresented: $showSleep) { SleepRitualView() }
        .onReceive(deepLink.$pendingHomeNav) { route in
            guard let route else { return }
            withAnimation(.easeInOut(duration: 0.25)) {
                if route == .mala { showMala = true }
                if route == .library { showLibrary = true }
                if route == .gratitude { showGratitude = true }
                if route == .guided { showGuided = true }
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
            Text("— Bhagavad Gita · \(v.ref)")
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
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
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

    private var sixTileGrid: some View {
        let tiles: [(String, String, Int)] = [
            ("book.fill", loc(.dailyVerse), -2),
            ("wind", "Meditation", 1),
            ("heart.text.square.fill", loc(.moodCheck), -1),
            ("book.closed.fill", loc(.journal), 2),
            ("speaker.wave.2.fill", loc(.sounds), 12),
            ("sparkles", loc(.krishnaGuide), 13),
            ("graduationcap.fill", "Learn", 10),
            ("person.2.fill", "Community", 11),
            ("circle.grid.cross", LanguageManager.shared.current == .hindi ? "जप माला" : "Japa Mala · Prayer Counter", 14),
            ("books.vertical.fill", "Gita Library", 15),
            ("hands.and.sparkles.fill", "Gratitude", 16),
            ("figure.meditation", LanguageManager.shared.current == .hindi ? "मार्गदर्शित ध्यान" : "Guided", 17)
        ]
        let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: cols, spacing: 12) {
            ForEach(tiles, id: \.1) { tile in
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    switch tile.2 {
                    case -2: showVerse = true
                    case -1: showMood = true
                    case 1, 2: tab = tile.2
                    case 10: showLearn = true
                    case 11: showCommunity = true
                    case 12: showSounds = true
                    case 13: showGuide = true
                    case 14: showMala = true
                    case 15: showLibrary = true
                    case 16: showGratitude = true
                    case 17: showGuided = true
                    default: break
                    }
                } label: {
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(Color.adaptiveGold.opacity(0.16))
                                .frame(width: 62, height: 62)
                            Image(systemName: tile.0)
                                .font(.system(size: 30, weight: .medium))
                                .foregroundColor(Color.adaptiveGold)
                        }
                        Text(tile.1)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 128)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(scheme == .dark
                              ? AnyShapeStyle(.ultraThinMaterial)
                              : AnyShapeStyle(Color(red: 12/255, green: 20/255, blue: 34/255).opacity(0.60))))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.adaptiveGold.opacity(0.28), lineWidth: 1))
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
