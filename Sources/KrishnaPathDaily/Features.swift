import SwiftUI

// MARK: - Daily Verse (verse-of-the-day screen from Home)
struct DailyVerseView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var store = AppStore.shared

    private var verse: GitaVerse { DailyVerse.todays() }

    var body: some View {
        ZStack {
            Image("VerseBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .overlay(Color.black.opacity(scheme == .dark ? 0.30 : 0.10).ignoresSafeArea())

            ScrollView {
                verseCard(verse)
                    .padding(.horizontal, 22)
                    .padding(.top, 10)
                    .padding(.bottom, 30)
            }
        }
        .navigationTitle("Today's Verse")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(scheme, for: .navigationBar)
    }

    func verseCard(_ verse: GitaVerse) -> some View {
        VStack(spacing: 16) {
            Text(verse.ref)
                .font(.system(size: 12, weight: .semibold))
                .tracking(1.5)
                .foregroundColor(.adaptiveGold)

            Text(verse.sanskrit)
                .font(.system(size: 19))
                .multilineTextAlignment(.center)
                .lineSpacing(9)
                .foregroundColor(.warmCharcoal)

            Rectangle().fill(Color.adaptiveGold.opacity(0.5)).frame(width: 60, height: 1)

            Text(verse.hindi)
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .foregroundColor(.warmCharcoal.opacity(0.85))

            Text(verse.english)
                .font(.custom("Georgia", size: 14).italic())
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .foregroundColor(.warmCharcoal.opacity(0.75))

            HStack(spacing: 12) {
                Button {
                    store.toggleSaved(verse.ref)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: store.isSaved(verse.ref) ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 13, weight: .medium))
                        Text(store.isSaved(verse.ref) ? "Saved" : "Save")
                            .font(.system(size: 13, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.adaptiveGold))
                }
                .buttonStyle(SmoothPressStyle())

                ShareLink(item: "\(verse.sanskrit)\n\n\(verse.hindi)\n\n\(verse.english)\n\n— Bhagavad Gita \(verse.ref)") {
                    HStack(spacing: 5) {
                        Image("IconShare").resizable().scaledToFit().frame(width: 15, height: 15).foregroundColor(.adaptiveText)
                        Text("Share").font(.system(size: 13, weight: .medium)).foregroundColor(.adaptiveText)
                    }
                    .padding(.horizontal, 18).padding(.vertical, 10)
                    .background(Capsule().stroke(Color.adaptiveGold.opacity(0.6), lineWidth: 1))
                }
            }
            .padding(.top, 6)
        }
        .padding(24)
        .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Color.adaptiveCard.opacity(0.97)))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous)
            .stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1))
        .shadow(color: .black.opacity(0.18), radius: 18, y: 8)
    }
}

// Full-screen cover variant (used from Home tile)
struct DailyVerseCover: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack { DailyVerseView() }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { dismiss() } label: { Image("IconBack").resizable().scaledToFit().frame(width: 18, height: 18).foregroundColor(.adaptiveGold) }
                    .accessibilityLabel("Close verse")
            }
        }
    }
}

// MARK: - Meditation (Krishna Breathing)
struct MeditationView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var minutes = 5
    @State private var running = false
    @State private var remaining = 0
    @State private var scale: CGFloat = 1.0
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Image("meditation_night")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .overlay(Color.black.opacity(0.30).ignoresSafeArea())

            VStack(spacing: 26) {
                Spacer()
                ZStack {
                    Circle().stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1)
                        .frame(width: 220, height: 220)
                    Circle().fill(Color.adaptiveGold.opacity(0.10))
                        .frame(width: 190, height: 190)
                    Image("LogoMark")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 120, height: 120)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Color.adaptiveGold.opacity(0.5), lineWidth: 1.5))
                        .scaleEffect(running ? scale : 1.0)
                        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: running)
                }
                Text(running ? timeString(remaining) : "Krishna Breathing")
                    .font(.custom("Georgia", size: 26))
                    .foregroundColor(.white)
                Text(running ? "Breathe in… and let go." : "Calm your mind. Feel His presence.")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.75))

                if !running {
                    HStack(spacing: 12) {
                        ForEach([5, 10, 15], id: \.self) { m in
                            Button("\(m) min") {
                                minutes = m
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            }
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(minutes == m ? Color(red: 30/255, green: 24/255, blue: 14/255) : .white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(minutes == m ? Color.adaptiveGold : Color.white.opacity(0.14)))
                        }
                    }
                }

                Button {
                    if running { stop() } else { start() }
                } label: {
                    Image(running ? "IconPause" : "IconPlay")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                        .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                        .frame(width: 68, height: 68)
                        .background(Circle().fill(Color.adaptiveGold))
                        .shadow(color: Color.adaptiveGold.opacity(0.4), radius: 12, y: 4)
                }
                .buttonStyle(SmoothPressStyle())
                Spacer()
            }
        }
        .onReceive(timer) { _ in
            guard running else { return }
            remaining -= 1
            if remaining <= 0 { stop(); UINotificationFeedbackGenerator().notificationOccurred(.success) }
        }
    }

    private func start() {
        remaining = minutes * 60
        running = true
        scale = 1.12
    }
    private func stop() {
        running = false
        scale = 1.0
        AppStore.shared.profile.meditations += 1
    }
    private func timeString(_ s: Int) -> String {
        String(format: "%d:%02d", s / 60, s % 60)
    }
}

// MARK: - Journal
struct JournalView: View {
    @ObservedObject private var store = AppStore.shared
    @State private var text = ""
    @State private var gratitude = ""
    @State private var mood: String?

    @FocusState private var textEditorFocused: Bool

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(Date.now.formatted(date: .complete, time: .omitted))
                            .font(.system(size: 13))
                            .foregroundColor(.adaptiveSecondary)

                        Text("What's on your mind today?")
                            .font(.custom("Georgia", size: 18))
                            .foregroundColor(.adaptiveText)

                        TextEditor(text: $text)
                            .focused($textEditorFocused)
                            .frame(height: 130)
                            .padding(10)
                            .scrollContentBackground(.hidden)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color.adaptiveCard))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1))

                        Text("Today I feel").font(.system(size: 14, weight: .semibold)).foregroundColor(.adaptiveText)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(MoodItem.all) { m in
                                    Button(m.titleEn) {
                                        mood = (mood == m.titleEn) ? nil : m.titleEn
                                        // Dismiss keyboard after picking mood
                                        textEditorFocused = false
                                    }
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.adaptiveText)
                                    .padding(.horizontal, 13)
                                    .padding(.vertical, 8)
                                    .background(Capsule().fill(mood == m.titleEn ? Color.adaptiveGold : Color.adaptiveCard))
                                    .overlay(Capsule().stroke(Color.adaptiveGold.opacity(0.3), lineWidth: 1))
                                }
                            }
                        }

                        Text("What I'm grateful for").font(.system(size: 14, weight: .semibold)).foregroundColor(.adaptiveText)
                        TextField("Add something…", text: $gratitude)
                            .font(.system(size: 14))
                            .padding(12)
                            .background(RoundedRectangle(cornerRadius: 14).fill(Color.adaptiveCard))

                    Button {
                        let entry = JournalEntry(text: text, gratitude: gratitude, mood: mood)
                        store.addJournal(entry)
                        text = ""; gratitude = ""; mood = nil
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        textEditorFocused = false
                    } label: {
                        HStack {
                            Text("Save Entry")
                                .font(.system(size: 15, weight: .semibold))
                            if !text.isEmpty || !gratitude.isEmpty {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                        }
                        .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Capsule().fill(Color.adaptiveGold))
                    }
                    .buttonStyle(SmoothPressStyle())
                    .padding(.top, 4)

                    if !store.journal.isEmpty {
                        Text("Past Reflections")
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
        .navigationTitle("My Journal")
    }
}

// MARK: - Journal Entry Card
struct JournalEntryCard: View {
    let entry: JournalEntry
    let store: AppStore

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
                if let m = entry.mood {
                    Text("· felt \(m)").font(.system(size: 11)).foregroundColor(.adaptiveGold)
                }
            }
            if !entry.text.isEmpty { Text(entry.text).font(.system(size: 14)).foregroundColor(.adaptiveText) }
            if !entry.gratitude.isEmpty {
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill").font(.system(size: 10)).foregroundColor(.adaptiveGold)
                    Text("Grateful: \(entry.gratitude)").font(.system(size: 12).italic()).foregroundColor(.adaptiveSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.adaptiveGold.opacity(0.15), lineWidth: 1))
        .contextMenu {
            Button(role: .destructive) {
                store.journal.removeAll { $0.id == entry.id }
            } label: {
                Label("Delete entry", systemImage: "trash")
            }
        }
        .accessibilityAction(named: "Delete entry") {
            store.journal.removeAll { $0.id == entry.id }
        }
    }
}

// MARK: - Profile = Krishna sidebar drawer (matches the reference mockup)
struct ProfileView: View {
    @ObservedObject private var store = AppStore.shared
    @Binding var tab: Int
    @State private var path = NavigationPath()

    private let items: [(icon: String, label: String)] = [
        ("house.fill",          "Home"),
        ("book.fill",           "Daily Verse"),
        ("wind",                "Meditation"),
        ("square.and.pencil",   "Journal"),
        ("graduationcap.fill",  "Learn"),
        ("person.2.fill",       "Community"),
        ("gearshape.fill",      "Settings")
    ]

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                Color(red: 8/255, green: 16/255, blue: 33/255).ignoresSafeArea()

                HStack(spacing: 0) {
                    // Krishna art panel (left, like the mockup)
                    GeometryReader { geo in
                        Image("SidebarArt")
                            .resizable()
                            .scaledToFill()
                            .frame(width: geo.size.width * 0.47)
                            .clipped()
                            .overlay(
                                LinearGradient(colors: [.clear, Color(red: 8/255, green: 16/255, blue: 33/255).opacity(0.55)],
                                               startPoint: .center, endPoint: .trailing)
                            )
                    }
                    .frame(maxWidth: .infinity)

                    // Menu panel (right)
                    VStack(spacing: 0) {
                        Spacer().frame(height: 34)

                        // Lotus + title
                        VStack(spacing: 8) {
                            Image("IconLotus")
                                .resizable().scaledToFit()
                                .frame(width: 26, height: 26)
                                .foregroundColor(Color.adaptiveGold)
                            Text("Krishna Path")
                                .font(.custom("Georgia", size: 28))
                                .foregroundColor(.white)
                            Text("A  C A L M E R  Y O U")
                                .font(.system(size: 11, weight: .medium))
                                .tracking(3)
                                .foregroundColor(.white.opacity(0.75))
                        }
                        .padding(.bottom, 14)

                        // Ornament divider
                        HStack(spacing: 8) {
                            Rectangle().fill(Color.adaptiveGold.opacity(0.45)).frame(width: 60, height: 0.7)
                            Image("IconLotus").resizable().scaledToFit().frame(width: 12, height: 12).foregroundColor(Color.adaptiveGold.opacity(0.8))
                            Rectangle().fill(Color.adaptiveGold.opacity(0.45)).frame(width: 60, height: 0.7)
                        }
                        .padding(.bottom, 10)

                        // Nav list
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(0..<items.count, id: \.self) { i in
                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    switch i {
                                    case 0: tab = 0
                                    case 1: path.append(NavDest.dailyVerse)
                                    case 2: tab = 1
                                    case 3: tab = 2
                                    case 4: path.append(NavDest.learn)
                                    case 5: path.append(NavDest.community)
                                    case 6: path.append(NavDest.settings)
                                    default: break
                                    }
                                } label: {
                                    HStack(spacing: 18) {
                                        Image(systemName: items[i].icon)
                                            .font(.system(size: 19))
                                            .foregroundColor(Color.adaptiveGold)
                                            .frame(width: 30)
                                        Text(items[i].label)
                                            .font(.custom("Georgia", size: 19))
                                            .foregroundColor(.white)
                                        Spacer()
                                    }
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(SmoothPressStyle())
                                .accessibilityLabel("Menu \(items[i].label)")
                            }
                        }
                        .padding(.top, 8)

                        Spacer()

                        // Footer quote
                        VStack(spacing: 10) {
                            Text("“Be the light, even in darkest times.”")
                                .font(.custom("Georgia", size: 14).italic())
                                .foregroundColor(.white.opacity(0.65))
                                .multilineTextAlignment(.center)
                            HStack(spacing: 8) {
                                Rectangle().fill(Color.adaptiveGold.opacity(0.35)).frame(width: 50, height: 0.7)
                                Image("IconLotus").resizable().scaledToFit().frame(width: 10, height: 10).foregroundColor(Color.adaptiveGold.opacity(0.7))
                                Rectangle().fill(Color.adaptiveGold.opacity(0.35)).frame(width: 50, height: 0.7)
                            }
                        }
                        .padding(.horizontal, 28)
                        .padding(.bottom, 24)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(for: NavDest.self) { dest in
                switch dest {
                case .dailyVerse: DailyVerseView()
                case .learn:      LearnView()
                case .community:  CommunityView()
                case .settings:   SettingsScreen()
                }
            }
        }
    }
}

enum NavDest: Hashable { case dailyVerse, learn, community, settings }
// MARK: - Bookmarks (saved verses)
struct BookmarksView: View {
    @ObservedObject private var store = AppStore.shared

    var body: some View {
        Group {
            if store.savedVerses.isEmpty {
                Text("Your saved verses will appear here.")
                    .foregroundColor(.adaptiveSecondary)
            } else {
                List(store.savedVerses) { v in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bhagavad Gita \(v.id)").font(.system(size: 14, weight: .medium)).foregroundColor(.adaptiveText)
                        Text("Saved \(v.date.formatted(date: .abbreviated, time: .omitted))")
                            .font(.system(size: 11)).foregroundColor(.adaptiveSecondary)
                    }
                    .listRowBackground(Color.adaptiveCard)
                }
            }
        }
        .background(Color.adaptiveBackground)
        .navigationTitle("Bookmarks")
    }
}

// MARK: - Settings (calm warm list — no stock white Form)
struct SettingsScreen: View {
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var store = AppStore.shared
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
                            Text("🔥 \(store.profile.streakDays)-day streak · \(store.profile.reflections) reflections")
                                .font(.system(size: 12))
                                .foregroundColor(.adaptiveSecondary)
                        }
                        Spacer()
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))

                    // Appearance
                    VStack(alignment: .leading, spacing: 12) {
                        Text("APPEARANCE")
                            .font(.system(size: 11, weight: .semibold))
                            .tracking(1.5)
                            .foregroundColor(.adaptiveSecondary)
                            .padding(.leading, 4)

                        HStack(spacing: 10) {
                            ForEach(ThemeMode.allCases) { m in
                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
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
                                .accessibilityLabel("Theme \(m.rawValue)")
                            }
                        }
                    }

                    // Preferences
                    settingsGroup(title: "PREFERENCES") {
                        settingsRow(icon: "bell.fill", title: "Daily Reminder", value: "8:00 AM · v1.1")
                        Divider().background(Color.adaptiveHairline)
                        settingsRow(icon: "globe", title: "Language", value: "English · हिन्दी")
                        Divider().background(Color.adaptiveHairline)
                        settingsRow(icon: "lock.fill", title: "Privacy", value: "On-device only")
                    }

                    // About
                    settingsGroup(title: "ABOUT") {
                        HStack {
                            Text("Version")
                                .font(.system(size: 14))
                                .foregroundColor(.adaptiveText)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.0")
                                .font(.system(size: 13))
                                .foregroundColor(.adaptiveSecondary)
                        }
                        Divider().background(Color.adaptiveHairline)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Krishna Path Daily")
                                .font(.custom("Georgia", size: 14).bold())
                                .foregroundColor(.adaptiveText)
                            Text("Ancient Wisdom · Modern Living · A Calmer You")
                                .font(.system(size: 12))
                                .foregroundColor(.adaptiveSecondary)
                        }
                    }
                }
                .padding(20)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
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
    }
}

// MARK: - More (menu from home button)
struct MoreView: View {
    var body: some View {
        List {
            Section {
                NavigationLink("Daily Reminders") { Text("Daily reminders (v1.1)") }
                NavigationLink("Ambient Sounds") { Text("Temple bells · Rain · River · Flute · Forest (v1.1)") }
            }
            Section {
                NavigationLink("Learn & Grow") { LearnView() }
                NavigationLink("Satsang Community") { CommunityView() }
            }
            Section {
                Link("Privacy Policy", destination: URL(string: "https://krishnapathdaily.app/privacy")!)
                Link("Terms of Service", destination: URL(string: "https://krishnapathdaily.app/terms")!)
            }
        }
        .navigationTitle("More")
    }
}

// MARK: - Learn & Grow (card list with filter chips)
struct LearnView: View {
    @Environment(\.colorScheme) private var scheme

    private let categories = ["All", "Gita", "Life", "Mind", "Relations"]
    @State private var selectedCategory = "All"

    private let items: [(category: String, title: String, minutes: Int)] = [
        ("Gita", "What is Bhagavad Gita?", 5),
        ("Life", "Detachment in Daily Life", 7),
        ("Mind", "Overcoming Fear", 6),
        ("Relations", "The Power of Faith", 5),
        ("Life", "Mindful Living", 4),
        ("Gita", "Dharma & Duty", 8),
        ("Mind", "Finding Inner Peace", 5),
        ("Relations", "Living with Compassion", 6)
    ]

    private var filteredItems: [(category: String, title: String, minutes: Int)] {
        selectedCategory == "All" ? items : items.filter { $0.category == selectedCategory }
    }

    var body: some View {
        ZStack {
                // Dark background
                Color(red: 15/255, green: 23/255, blue: 42/255).ignoresSafeArea()

                VStack(spacing: 0) {
                    // Filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(categories, id: \.self) { cat in
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        selectedCategory = cat
                                    }
                                } label: {
                                    Text(cat)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(selectedCategory == cat ? Color(red: 15/255, green: 23/255, blue: 42/255) : .white)
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 8)
                                        .background(Capsule().fill(
                                            selectedCategory == cat ?
                                                Color(red: 254/255, green: 240/255, blue: 138/255) :
                                                Color(red: 30/255, green: 41/255, blue: 59/255).opacity(0.7)
                                        ))
                                }
                                .buttonStyle(SmoothPressStyle())
                            }
                        }
                        .padding(16)
                    }

                // Card list
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredItems, id: \.title) { item in
                            LearnCard(title: item.title, category: item.category, minutes: item.minutes)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
        }
        .navigationTitle("Learn & Grow")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct LearnCard: View {
    let title: String
    let category: String
    let minutes: Int

    var body: some View {
        HStack(spacing: 14) {
            // Thumbnail placeholder with icon
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color(red: 30/255, green: 41/255, blue: 59/255))
                Image(categoryIcon(category))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28, height: 28)
                    .foregroundColor(Color(red: 254/255, green: 240/255, blue: 138/255).opacity(0.9))
            }
            .frame(width: 72, height: 72)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(2)
                Text("\(minutes) min read")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.55))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.4))
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Color(red: 30/255, green: 41/255, blue: 59/255))
            .shadow(color: .black.opacity(0.2), radius: 8, y: 4))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(Color(red: 254/255, green: 240/255, blue: 138/255).opacity(0.15), lineWidth: 1))
    }

    private func categoryIcon(_ cat: String) -> String {
        switch cat {
        case "Gita": return "book.fill"
        case "Life": return "heart.fill"
        case "Mind": return "brain.head.medium"
        case "Relations": return "person.2.fill"
        default: return "questionmark.circle.fill"
        }
    }
}

// MARK: - Satsang Community (static preview for now)
struct CommunityView: View {
    let posts = [
        ("Anjali", "How do you stay positive during difficult times?"),
        ("Rohan", "This verse changed my life when I was overwhelmed."),
        ("Meera", "Grateful for this community. Krishna is always with us.")
    ]
    var body: some View {
        List(posts, id: \.0) { p in
            VStack(alignment: .leading, spacing: 5) {
                Text(p.0).font(.system(size: 14, weight: .semibold)).foregroundColor(.adaptiveText)
                Text(p.1).font(.system(size: 13)).foregroundColor(.adaptiveSecondary)
            }
            .padding(.vertical, 4)
            .listRowBackground(Color.adaptiveCard)
        }
        .scrollContentBackground(.hidden)
        .background(Color.adaptiveBackground)
        .navigationTitle("Satsang Community")
    }
}

