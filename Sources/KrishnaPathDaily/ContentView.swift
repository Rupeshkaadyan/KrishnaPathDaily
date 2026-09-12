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

// MARK: - Onboarding: 3 pages + Get Started
struct OnboardingFlowView: View {
    @State private var page = 0
    @State private var nameInput = ""
    @State private var appear = false

    private let pages: [(image: String, title: String, sub: String)] = [
        ("onboarding_01_night", "More Peace\nIn Your Daily Life", "Find clarity, strength and happiness with timeless wisdom."),
        ("onboarding_02_night", "Guidance\nFor Real Life", "Practical lessons from the Bhagavad Gita for modern living."),
        ("onboarding_03_night", "You Are\nNot Alone", "Krishna's wisdom is always with you.")
    ]

    var body: some View {
        ZStack {
            if page < 3 {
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
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) {
                        AppStore.shared.completeOnboarding(name: nameInput)
                    }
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
                    AppStore.shared.completeOnboarding(name: nameInput)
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
}

// MARK: - Main shell: 4 tabs
struct MainShellView: View {
    @State private var tab = 0
    @State private var showMood = false
    @ObservedObject private var lang = LanguageManager.shared
    @ObservedObject private var paywall = PaywallStore.shared

    var body: some View {
        TabView(selection: $tab) {
            HomeView(showMood: $showMood, tab: $tab).tag(0).tabItem { Label(loc(.home), systemImage: "house.fill") }
            MeditationView().tag(1).tabItem { Label(loc(.meditate), systemImage: "wind") }
            JournalView().tag(2).tabItem { Label(loc(.journal), systemImage: "book.closed.fill") }
            ProfileView(tab: $tab).tag(3).tabItem { Label(loc(.profile), systemImage: "person.crop.circle.fill") }
        }
        .tint(Color.theme(Color(red: 0.55, green: 0.40, blue: 0.14), Color(red: 224/255, green: 184/255, blue: 110/255)))
        .fullScreenCover(isPresented: $showMood) {
            MoodCoverView()
        }
        // Paywall can be requested from anywhere (sounds, settings, guide)
        .sheet(isPresented: $paywall.showPaywall) {
            NavigationStack { PaywallView() }
                .presentationDetents([.large])
        }
    }
}

// MARK: - Mood picker presented as its own full screen
struct MoodCoverView: View {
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
    @ObservedObject private var lang = LanguageManager.shared
    @Environment(\.colorScheme) private var scheme
    @State private var showVerse = false
    @State private var showLearn = false
    @State private var showCommunity = false
    @State private var showSounds = false
    @State private var showGuide = false

    var body: some View {
        NavigationStack {
            ZStack {
                Image(scheme == .dark ? "home_night" : "home_day")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                LinearGradient(colors: [.clear, .black.opacity(scheme == .dark ? 0.45 : 0.18)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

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
                            NavigationLink { MoreView() } label: {
                                Image(systemName: "line.3.horizontal")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.adaptiveGold)
                                    .frame(width: 38, height: 38)
                                    .background(Circle().fill(.ultraThinMaterial))
                            }
                        }
                        .padding(.top, 6)

                        quoteCard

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
        }
        .fullScreenCover(isPresented: $showVerse) { DailyVerseCover() }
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

    private var sixTileGrid: some View {
        let tiles: [(String, String, Int)] = [
            ("book.fill", loc(.dailyVerse), -2),
            ("wind", "Meditation", 1),
            ("heart.text.square.fill", loc(.moodCheck), -1),
            ("book.closed.fill", loc(.journal), 2),
            ("speaker.wave.2.fill", loc(.sounds), 12),
            ("sparkles", loc(.krishnaGuide), 13),
            ("graduationcap.fill", "Learn", 10),
            ("person.2.fill", "Community", 11)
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
