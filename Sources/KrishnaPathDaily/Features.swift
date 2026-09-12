import SwiftUI

// MARK: - Daily Verse (verse-of-the-day screen from Home)
struct DailyVerseView: View {
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared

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

            // Always-visible back button (system chevron disappears on light art)
            VStack {
                HStack {
                    NavigationBackButton()
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                Spacer()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
    }

    // Visible circular back button used on wallpaper screens
    fileprivate struct NavigationBackButton: View {
        @Environment(\.dismiss) private var dismiss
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
            .accessibilityLabel("Back")
        }
    }

    func verseCard(_ verse: GitaVerse) -> some View {
        VStack(spacing: 16) {
            Text(verse.ref)
                .font(.system(size: 13, weight: .semibold))
                .tracking(1.5)
                .foregroundColor(.adaptiveGold)

            Text(verse.sanskrit)
                .font(.system(size: 22))
                .multilineTextAlignment(.center)
                .lineSpacing(11)
                .foregroundColor(.adaptiveText)

            Rectangle().fill(Color.adaptiveGold.opacity(0.5)).frame(width: 60, height: 1)

            // Primary translation follows the app language
            Text(lang.current == .hindi ? verse.hindi : verse.english)
                .font(lang.current == .hindi ? .system(size: 16) : .custom("Georgia", size: 16).italic())
                .multilineTextAlignment(.center)
                .lineSpacing(6)
                .foregroundColor(.adaptiveText.opacity(0.92))

            Text(lang.current == .hindi ? verse.english : verse.hindi)
                .font(lang.current == .hindi ? .custom("Georgia", size: 14).italic() : .system(size: 14))
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .foregroundColor(.adaptiveSecondary)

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
        ("speaker.wave.2.fill", "Ambient Sounds"),
        ("sparkles",            "Krishna Guide"),
        ("square.and.pencil",   "Journal"),
        ("chart.bar.fill",      "My Progress"),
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

                        // Nav list (all 10 items fit; compact rows)
                        ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 2) {
                            ForEach(0..<items.count, id: \.self) { i in
                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    switch i {
                                    case 0: tab = 0
                                    case 1: path.append(NavDest.dailyVerse)
                                    case 2: tab = 1
                                    case 3: path.append(NavDest.sounds)
                                    case 4: path.append(NavDest.guide)
                                    case 5: tab = 2
                                    case 6: path.append(NavDest.progress)
                                    case 7: path.append(NavDest.learn)
                                    case 8: path.append(NavDest.community)
                                    case 9: path.append(NavDest.settings)
                                    default: break
                                    }
                                } label: {
                                    HStack(spacing: 16) {
                                        Image(systemName: items[i].icon)
                                            .font(.system(size: 18))
                                            .foregroundColor(Color.adaptiveGold)
                                            .frame(width: 28)
                                        Text(items[i].label)
                                            .font(.custom("Georgia", size: 17))
                                            .foregroundColor(.white)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.8)
                                        Spacer()
                                    }
                                    .padding(.horizontal, 22)
                                    .padding(.vertical, 9)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(SmoothPressStyle())
                                .accessibilityLabel("Menu \(items[i].label)")
                            }
                        }
                        .padding(.top, 8)
                        }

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
                case .dailyVerse:    DailyVerseView()
                case .learn:         LearnView()
                case .community:     CommunityView()
                case .settings:      SettingsScreen()
                case .sounds:        AmbientSoundsView()
                case .guide:         KrishnaGuideView()
                case .notifications: NotificationsView()
                case .progress:      ProgressView2()
                case .bookmarks:     BookmarksView()
                }
            }
        }
    }
}

enum NavDest: Hashable, Identifiable {
    case dailyVerse, learn, community, settings, sounds, guide, notifications, progress, bookmarks
    var id: Self { self }
}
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
    @ObservedObject private var manager = NotificationCenterManager.shared
    @ObservedObject private var lang = LanguageManager.shared
    @ObservedObject private var paywall = PaywallStore.shared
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

                    // Krishna Path Pro
                    VStack(alignment: .leading, spacing: 12) {
                        Text("KRISHNA PATH PRO")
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
                                    Text("Pro")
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
                    settingsGroup(title: loc(.preferences)) {
                        NavigationLink { NotificationsView() } label: {
                            settingsRow(icon: "bell.fill", title: "Notifications", value: manager.enabled.values.filter { $0 }.count.description + " on")
                        }
                        Divider().background(Color.adaptiveHairline)
                        NavigationLink { AmbientSoundsView() } label: {
                            settingsRow(icon: "speaker.wave.2.fill", title: loc(.sounds), value: "8 loops")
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
                        settingsRow(icon: "lock.fill", title: loc(.privacy), value: "On-device only")
                    }

                    // About
                    settingsGroup(title: loc(.about)) {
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
        .navigationTitle(loc(.settings))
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
                NavigationLink { AmbientSoundsView() } label: { Label("Ambient Sounds", systemImage: "speaker.wave.2.fill") }
                NavigationLink { KrishnaGuideView() } label: { Label("Krishna Guide", systemImage: "sparkles") }
                NavigationLink { NotificationsView() } label: { Label("Notifications", systemImage: "bell.fill") }
                NavigationLink { ProgressView2() } label: { Label("My Progress", systemImage: "chart.bar.fill") }
            }
            Section {
                NavigationLink { LearnView() } label: { Label("Learn & Grow", systemImage: "graduationcap.fill") }
                NavigationLink { CommunityView() } label: { Label("Satsang Community", systemImage: "person.2.fill") }
            }
            Section {
                NavigationLink { SettingsScreen() } label: { Label("Settings", systemImage: "gearshape.fill") }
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
                // Adaptive calm background (follows theme)
                Color.adaptiveBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(categories, id: \.self) { cat in
                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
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
                Text("\(minutes) min read")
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

