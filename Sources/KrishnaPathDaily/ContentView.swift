import SwiftUI

// MARK: - Root: onboarding or main shell
struct ContentView: View {
    @ObservedObject private var store = AppStore.shared

    var body: some View {
        if store.profile.onboarded {
            MainShellView()
        } else {
            OnboardingFlowView()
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
                    VStack(spacing: 14) {
                        Text(pages[page].title)
                            .font(.custom("Georgia", size: 30))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                        Text(pages[page].sub)
                            .font(.system(size: 14))
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white.opacity(0.82))
                            .padding(.horizontal, 30)
                    }
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 14)

                    HStack {
                        Button("Skip") { withAnimation { page = 3 } }
                            .foregroundColor(.white.opacity(0.75))
                        Spacer()
                        Button {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) { page += 1 }
                        } label: {
                            Image(systemName: "arrow.right")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                                .frame(width: 52, height: 52)
                                .background(Circle().fill(Color.adaptiveGold))
                                .accessibilityLabel("Next page")
                        }
                        .buttonStyle(SmoothPressStyle())
                    }
                    .padding(.horizontal, 28)
                    .padding(.bottom, 24)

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
        Image(name)
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
            .overlay(Color.black.opacity(0.28).ignoresSafeArea())
            .id(name)
            .transition(.opacity)
    }

    private var getStarted: some View {
        ZStack {
            Image("getstarted_day")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer()
                Image("LogoMark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 90)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .shadow(radius: 10)
                Text("Begin Your\nJourney")
                    .font(.custom("Georgia", size: 30))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.warmCharcoal)
                Text("A calmer mind. A brighter you.")
                    .font(.system(size: 14))
                    .foregroundColor(.warmCharcoal.opacity(0.65))

                TextField("Your name (optional)", text: $nameInput)
                    .textFieldStyle(.plain)
                    .multilineTextAlignment(.center)
                    .font(.system(size: 15))
                    .padding(.vertical, 12)
                    .padding(.horizontal, 20)
                    .background(Capsule().fill(Color.white.opacity(0.75)))
                    .overlay(Capsule().stroke(Color.adaptiveGold.opacity(0.4), lineWidth: 1))
                    .padding(.horizontal, 40)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.words)

                Button {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) {
                        AppStore.shared.completeOnboarding(name: nameInput)
                    }
                } label: {
                    Text("Begin with Krishna")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Capsule().fill(Color.adaptiveGold))
                        .padding(.horizontal, 40)
                }
                .buttonStyle(SmoothPressStyle())
                Spacer()
                Button("I already have an account") {}
                    .font(.system(size: 12))
                    .foregroundColor(.warmCharcoal.opacity(0.5))
            }
            .padding(.bottom, 20)
        }
    }
}

// MARK: - Main shell: 4 tabs
struct MainShellView: View {
    @State private var tab = 0
    @State private var showMood = false

    var body: some View {
        TabView(selection: $tab) {
            HomeView(showMood: $showMood, tab: $tab).tag(0).tabItem { Label("Home", systemImage: "house.fill") }
            MeditationView().tag(1).tabItem { Label("Meditate", systemImage: "wind") }
            JournalView().tag(2).tabItem { Label("Journal", systemImage: "book.closed.fill") }
            ProfileView(tab: $tab).tag(3).tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }
        }
        .tint(Color.adaptiveGold)
        .fullScreenCover(isPresented: $showMood) {
            MoodCoverView()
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
    @Environment(\.colorScheme) private var scheme
    @State private var showVerse = false
    @State private var showLearn = false
    @State private var showCommunity = false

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
                                    .font(.system(size: 22))
                                    .foregroundColor(.adaptiveGold)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Today's Guidance")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text("Stay in the present. Your effort is never wasted.")
                                        .font(.system(size: 12))
                                        .foregroundColor(.white.opacity(0.75))
                                }
                                Spacer()
                                Image(systemName: "play.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(.white.opacity(0.85))
                            }
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(.ultraThinMaterial))
                            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1))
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
        }
        .fullScreenCover(isPresented: $showVerse) { DailyVerseCover() }
    }

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        return h < 12 ? "Good Morning ☀️" : h < 17 ? "Good Afternoon 🌤" : "Good Evening 🌙"
    }

    private var quoteCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\"\(DailyVerse.todays().english)\"")
                .font(.custom("Georgia", size: 16))
                .foregroundColor(.white)
                .lineSpacing(4)
            Text("— Bhagavad Gita · \(DailyVerse.todays().ref)")
                .font(.system(size: 12))
                .foregroundColor(Color.adaptiveGold)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(Color(red: 12/255, green: 20/255, blue: 34/255).opacity(0.72)))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
            .stroke(Color.adaptiveGold.opacity(0.3), lineWidth: 1))
    }

    private var sixTileGrid: some View {
        let tiles: [(String, String, Int)] = [
            ("book.fill", "Daily Verse", -2),
            ("wind", "Meditation", 1),
            ("heart.text.square.fill", "Mood Check", -1),
            ("book.closed.fill", "Journal", 2),
            ("graduationcap.fill", "Learn", 10),
            ("person.2.fill", "Community", 11)
        ]
        let cols = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]
        return LazyVGrid(columns: cols, spacing: 14) {
            ForEach(tiles, id: \.1) { tile in
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    switch tile.2 {
                    case -2: showVerse = true
                    case -1: showMood = true
                    case 1, 2: tab = tile.2
                    case 10: showLearn = true
                    case 11: showCommunity = true
                    default: break
                    }
                } label: {
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.adaptiveGold.opacity(0.15))
                                .frame(width: 56, height: 56)
                            Image(systemName: tile.0)
                                .font(.system(size: 28, weight: .medium))
                                .foregroundColor(Color.adaptiveGold)
                        }
                        Text(tile.1)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 130)
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(.ultraThinMaterial))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1))
                }
                .buttonStyle(SmoothPressStyle())
            }
        }
    }
}
