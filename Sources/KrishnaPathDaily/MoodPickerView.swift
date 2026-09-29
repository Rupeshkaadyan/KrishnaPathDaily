import SwiftUI

// MARK: - Color Palette
extension Color {
    static let warmCream = Color(red: 247/255, green: 244/255, blue: 238/255)
    static let cardCream = Color(red: 253/255, green: 251/255, blue: 244/255)
    static let warmCharcoal = Color(red: 44/255, green: 40/255, blue: 37/255)
    static let mutedTaupe = Color(red: 140/255, green: 130/255, blue: 122/255)
    static let accentGold = Color(red: 197/255, green: 160/255, blue: 89/255)

    // Mood tints — day / deep desaturated night versions
    static let sadTint      = Color.theme(Color(red: 232/255, green: 241/255, blue: 245/255), Color(red: 38/255, green: 48/255, blue: 66/255))
    static let angryTint    = Color.theme(Color(red: 251/255, green: 235/255, blue: 232/255), Color(red: 66/255, green: 40/255, blue: 36/255))
    static let worriedTint  = Color.theme(Color(red: 240/255, green: 236/255, blue: 244/255), Color(red: 50/255, green: 46/255, blue: 66/255))
    static let tiredTint    = Color.theme(Color(red: 250/255, green: 244/255, blue: 232/255), Color(red: 62/255, green: 56/255, blue: 38/255))
    static let lostTint     = Color.theme(Color(red: 239/255, green: 239/255, blue: 239/255), Color(red: 44/255, green: 46/255, blue: 52/255))
    static let peacefulTint = Color.theme(Color(red: 234/255, green: 243/255, blue: 236/255), Color(red: 36/255, green: 54/255, blue: 46/255))
    static let gratefulTint = Color.theme(Color(red: 250/255, green: 243/255, blue: 225/255), Color(red: 64/255, green: 54/255, blue: 32/255))
    static let focusTint    = Color.theme(Color(red: 230/255, green: 242/255, blue: 240/255), Color(red: 34/255, green: 52/255, blue: 52/255))
    static let lonelyTint   = Color.theme(Color(red: 238/255, green: 242/255, blue: 246/255), Color(red: 42/255, green: 50/255, blue: 62/255))
    static let hopefulTint  = Color.theme(Color(red: 252/255, green: 246/255, blue: 236/255), Color(red: 70/255, green: 58/255, blue: 34/255))
    static let overwhelmedTint = Color.theme(Color(red: 242/255, green: 240/255, blue: 246/255), Color(red: 52/255, green: 46/255, blue: 64/255))
    static let excitedTint  = Color.theme(Color(red: 253/255, green: 240/255, blue: 236/255), Color(red: 72/255, green: 44/255, blue: 34/255))
}


private extension String {
    func equalsIgnoringCase(_ other: String) -> Bool {
        compare(other, options: .caseInsensitive) == .orderedSame
    }
}

struct MoodItem: Identifiable, Equatable {
    let titleEn: String
    let titleHi: String
    let iconName: String
    let tint: Color

    var id: String { titleEn }

    static let all: [MoodItem] = [
        MoodItem(titleEn: "Sad",      titleHi: "उदासीन", iconName: "drop.fill",                    tint: .sadTint),
        MoodItem(titleEn: "Angry",    titleHi: "गुस्सा",  iconName: "flame.fill",                   tint: .angryTint),
        MoodItem(titleEn: "Worried",  titleHi: "चिंतित", iconName: "cloud.fill",                   tint: .worriedTint),
        MoodItem(titleEn: "Tired",    titleHi: "थका",    iconName: "moon.zzz.fill",                tint: .tiredTint),
        MoodItem(titleEn: "Lost",     titleHi: "खोया",   iconName: "location.north.circle.fill",   tint: .lostTint),
        MoodItem(titleEn: "Peaceful", titleHi: "शांत",   iconName: "leaf.fill",                    tint: .peacefulTint),
        MoodItem(titleEn: "Grateful", titleHi: "कृतज्ञ", iconName: "sun.max.fill",                 tint: .gratefulTint),
        MoodItem(titleEn: "Focus",    titleHi: "एकाग्र", iconName: "scope",                        tint: .focusTint),
        MoodItem(titleEn: "Lonely",   titleHi: "अकेला",  iconName: "person.fill.questionmark",     tint: .lonelyTint),
        MoodItem(titleEn: "Hopeful",  titleHi: "आशावान", iconName: "sparkles",                     tint: .hopefulTint),
        MoodItem(titleEn: "Overwhelmed", titleHi: "व्याकुल", iconName: "wind",                     tint: .overwhelmedTint),
        MoodItem(titleEn: "Excited",  titleHi: "उत्साहित", iconName: "party.popper.fill",          tint: .excitedTint)
    ]
}

// MARK: - Mood glyph art
/// The mood glyphs are tiny (200×200) but `UIImage(named:)` inside `body` still
/// runs an asset lookup on EVERY render — and on the picker's first frame that
/// work lands squarely inside the presentation. One cached map, warmed from Home
/// during an idle moment (`MoodArt.warm()`), keeps the first frame layout-only.
@MainActor
enum MoodArt {
    static let names: [String: String] = [
        "Sad": "sad", "Angry": "angry", "Worried": "worried",
        "Tired": "tired", "Lost": "lost", "Peaceful": "peaceful",
        "Grateful": "grateful", "Focus": "focus",
        "Lonely": "lost", "Hopeful": "grateful", "Overwhelmed": "worried", "Excited": "grateful"
    ]

    private static var cache: [String: UIImage] = [:]
    private static var warmed = false

    static func image(for mood: String) -> UIImage {
        if let hit = cache[mood] { return hit }
        let img = UIImage(named: names[mood] ?? "peaceful") ?? UIImage()
        cache[mood] = img
        return img
    }

    /// Load (and force-decode) every glyph off the main thread so the picker's
    /// first frame never pays for it. Safe to call repeatedly.
    static func warm() {
        guard !warmed else { return }
        warmed = true
        let map = names
        DispatchQueue.global(qos: .utility).async {
            var loaded: [String: UIImage] = [:]
            for (mood, name) in map {
                guard var img = UIImage(named: name) else { continue }
                // `preparingForDisplay()` forces the decode now, not on draw.
                if let decoded = img.preparingForDisplay() { img = decoded }
                loaded[mood] = img
            }
            DispatchQueue.main.async { cache.merge(loaded) { _, new in new } }
        }
    }
}

/// The mood screen's two full-size images — `BackgroundSunrise` is 941×1672 —
/// decode synchronously inside the cover's FIRST layout pass, which is where the
/// perceived "1 second" presentation lag lives (the routing itself measures
/// ~170 ms). Warmed from Home's idle time with the same pattern as `MoodArt`,
/// so by the time the user taps, the bitmaps are already resident.
@MainActor
enum CoverArt {
    private static var cache: [String: UIImage] = [:]
    private static var warmed = false

    static var sunrise: UIImage { image("BackgroundSunrise") }
    static var logo: UIImage { image("LogoMark") }

    private static func image(_ name: String) -> UIImage {
        if let hit = cache[name] { return hit }
        let img = UIImage(named: name) ?? UIImage()
        cache[name] = img
        return img
    }

    static func warm() {
        guard !warmed else { return }
        warmed = true
        let names = ["BackgroundSunrise", "LogoMark"]
        DispatchQueue.global(qos: .utility).async {
            var loaded: [String: UIImage] = [:]
            for name in names {
                guard var img = UIImage(named: name) else { continue }
                let t0 = CFAbsoluteTimeGetCurrent()
                if let decoded = img.preparingForDisplay() { img = decoded }
                loaded[name] = img
                #if DEBUG
                print(String(format: "🖼 decoded %@ in %.1f ms", name, (CFAbsoluteTimeGetCurrent() - t0) * 1000))
                #endif
            }
            DispatchQueue.main.async { cache.merge(loaded) { _, new in new } }
        }
    }
}

// MARK: - Sacred Geometry (Metatron's Cube — drawn in code)
struct SacredGeometryBackground: View {
    var body: some View {
        Canvas { context, size in
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            let r = min(size.width, size.height) * 0.28

            var centers: [CGPoint] = [c]
            for i in 0..<6 {
                let angle = CGFloat(i) * .pi / 3 - .pi / 2
                centers.append(CGPoint(x: c.x + r * cos(angle),
                                       y: c.y + r * sin(angle)))
            }

            for i in 0..<centers.count {
                for j in (i + 1)..<centers.count {
                    var line = Path()
                    line.move(to: centers[i])
                    line.addLine(to: centers[j])
                    context.stroke(line, with: .color(.adaptiveGold.opacity(0.10)), lineWidth: 0.8)
                }
            }

            for p in centers {
                let rect = CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)
                context.stroke(Path(ellipseIn: rect), with: .color(.adaptiveGold.opacity(0.13)), lineWidth: 0.8)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Bottom Hero (sunrise image + quote overlay)
// Only rendered on the picker — never behind the verse screen.
struct BottomHeroSection: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            // Pre-decoded bitmap (see `CoverArt`) — never decodes on the
            // presented frame.
            Image(uiImage: CoverArt.sunrise)
                .resizable()
                .scaledToFill()
                .frame(height: 185)
                .frame(maxWidth: .infinity)
                .clipped()

            LinearGradient(colors: [Color.adaptiveBackground, Color.adaptiveBackground.opacity(0)],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: 85)
                .frame(maxHeight: .infinity, alignment: .top)

            VStack(spacing: 10) {
                Rectangle()
                    .fill(Color.adaptiveGold.opacity(0.7))
                    .frame(width: 90, height: 1)

                Text(loc(.brandBetterYou))
                    .font(.system(size: 10, weight: .medium))
                    .tracking(1.2)
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)
                    .multilineTextAlignment(.center)

                Rectangle()
                    .fill(Color.adaptiveGold.opacity(0.7))
                    .frame(width: 90, height: 1)
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 30)
        }
        .frame(height: 185)
        .onAppear { PerfProbe.since("mood.present", "picker hero drawn") }
    }
}

// MARK: - Screen 1: Mood Picker
struct MoodPickerView: View {
    var onClose: () -> Void = {}
    @State private var selectedMood: MoodItem?
    /// The verse screen can hand the moment to the jar — same door, other side.
    @State private var showJarFromVerse = false
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var theme = ThemeManager.shared
    @ObservedObject private var paywall = PaywallStore.shared
    @ObservedObject private var lang = LanguageManager.shared

    private var isHi: Bool { lang.current == .hindi }

    let moods: [MoodItem] = MoodItem.all
    @Environment(\.horizontalSizeClass) private var hSize
    var columns: [GridItem] { Array(repeating: GridItem(.flexible(), spacing: 12), count: hSize == .regular ? 4 : 3) }

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()

            // Home layers — visible ONLY on the picker. When a feeling opens,
            // the verse screen owns 100% of the screen (no river peeking below).
            if selectedMood == nil {
                SacredGeometryBackground()
                    .frame(height: 330)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .ignoresSafeArea(edges: .top)
                    .transition(.opacity)

                BottomHeroSection()
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .ignoresSafeArea(edges: .bottom)
                    .transition(.opacity)
            }

            if let mood = selectedMood {
                VerseView(mood: mood, onBack: {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.92)) { selectedMood = nil }
                }, onOpenJar: {
                    showJarFromVerse = true
                })
                .zIndex(2)
                .transition(.opacity.combined(with: .scale(scale: 1.02)))
            } else {
                pickerContent
                    .zIndex(1)
                    .transition(.opacity)
            }
        }
        // No screen-wide implicit animation here: it used to spring-animate the
        // cover's entire first layout (and every unrelated change, like the theme
        // toggle). The swap is driven explicitly by `withAnimation` at each call
        // site, so the transitions still play — and nothing else animates by accident.
        // Mood sound bed — soft ambience under the verse art, restores user's music on exit
        .onChange(of: selectedMood) { _, mood in
            if let mood {
                AudioEngine.shared.startMoodBed(forMood: mood.titleEn)
                // Telling the app how you feel IS the check-in — record it so
                // tomorrow's Home can offer the same door back (see continueSuggestion).
                AppStore.shared.recordLastRitual(.mood)
            } else {
                AudioEngine.shared.stopMoodBed()
            }
        }
        .onAppear {
            PerfProbe.since("mood.present", "mood picker onAppear")
            handleDebugLaunch()
        }
        .onAppear {
            MoodArt.warm()
            // Second trigger: if the user reaches the picker before Home warmed
            // the art, this still beats the first frame (async off-main).
            CoverArt.warm()
        }
        // The picker's own chrome only belongs to the picker. While a feeling is
        // open the verse screen owns the top bar (it has its own back chevron),
        // so showing these too stacked two back buttons on top of each other.
        .overlay(alignment: .topTrailing) { if selectedMood == nil { themeToggle } }
        .overlay(alignment: .topLeading) { if selectedMood == nil { closeButton } }
        // The speaker button's paywall rides INSIDE this cover as a layer. A sheet
        // here is dropped by UIKit (dead button) and, on dismiss, took the whole
        // mood flow down with it — this keeps you exactly where you were.
        .overlay { PaywallOverlay() }
        .fullScreenCover(isPresented: $showJarFromVerse) {
            WisdomJarView(isPresented: $showJarFromVerse)
        }
    }


    /// Back button — a real "back", not just an exit: chevron + word, so it
    /// reads as navigation rather than dismissal.
    private var closeButton: some View {
        Button {
            Haptics.tap()
            onClose()
        } label: {
            HStack(spacing: 5) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 13, weight: .bold))
                Text(LanguageManager.shared.current == .hindi ? "वापस" : "Back")
                    .font(.system(size: 12.5, weight: .semibold))
            }
            .foregroundColor(.adaptiveText)
            .padding(.horizontal, 12)
            .frame(height: 34)
            .background(Capsule().fill(Color.adaptiveCard.opacity(0.85)))
            .overlay(Capsule().stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel(isHi ? "होम पर वापस" : "Back to home")
        .padding(.leading, 16)
        .padding(.top, 54)
    }

    /// Sun/moon button — cycles Auto → Day/Night → back to Auto,
    /// so the app can always return to following the system.
    private var themeToggle: some View {
        Button {
            Haptics.tap()
            withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) {
                theme.cycleMode(currentLookIsDark: scheme == .dark)
            }
        } label: {
            Image(systemName: theme.toggleIconName(currentLookIsDark: scheme == .dark))
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.adaptiveGold)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Color.adaptiveCard.opacity(0.8)))
                .overlay(Circle().stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel(isHi ? "थीम: \(theme.mode.rawValue). बदलने के लिए छुएँ।" : "Theme: \(theme.mode.rawValue). Tap to change.")
        .padding(.trailing, 16)
        .padding(.top, 54)
    }

    private var pickerContent: some View {
        VStack(spacing: 20) {
            headerSection
            questionSection
            moodGrid
            Spacer()
        }
    }

    private var headerSection: some View {
        HStack(alignment: .top) {
            HStack(alignment: .center, spacing: 10) {
                Image("LogoMark")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 46, height: 46)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.adaptiveGold.opacity(0.4), lineWidth: 1))
                    .shadow(color: Color.black.opacity(scheme == .dark ? 0.35 : 0.08), radius: 4, x: 0, y: 2)
                    .accessibilityLabel(isHi ? "कृष्ण पाथ डेली लोगो" : "Krishna Path Daily logo")

                VStack(alignment: .leading, spacing: 4) {
                    Text("Krishna Path Daily")
                        .font(.custom("Georgia", size: 22))
                        .bold()
                        .foregroundColor(.adaptiveText)
                    Text(loc(.brandCalmerYou))
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(1.5)
                        .foregroundColor(.adaptiveSecondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(loc(.brandCloser))
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    /// Returns the mood-specific illustration image (cached — see `MoodArt`).
    private func moodIllustration(_ mood: MoodItem) -> some View {
        Image(uiImage: MoodArt.image(for: mood.titleEn))
            .resizable()
            .scaledToFit()
            .accessibilityHidden(true) // decorative — the label carries the meaning
    }

    private var questionSection: some View {
        VStack(spacing: 6) {
            Text(loc(.moodQuestion))
                .font(.custom("Georgia", size: 24))
                .foregroundColor(.adaptiveText)
            Text(loc(.moodArjuna))
                .font(.system(size: 13))
                .foregroundColor(.adaptiveSecondary)
        }
        .padding(.top, 10)
    }

    /// Showcase-style cards: icon in a soft white circle, gold hairline,
    /// English + Hindi labels — matching the ChatGPT reference.
    private var moodGrid: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(moods) { mood in
                Button {
                    Haptics.tap()
                    SoundEffects.moodSelected()
                    AppStore.shared.logMoodPick(mood.titleEn)
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.92)) { selectedMood = mood }
                } label: {
                    VStack(spacing: 9) {
                        ZStack {
                            // Soft halo so the glyph sits in light, not on a flat disc.
                            // A radial gradient, not `.blur`: twelve blurred circles were
                            // twelve offscreen passes rasterised on the picker's first
                            // frame — this looks identical and costs nothing.
                            Circle()
                                .fill(RadialGradient(colors: [Color.adaptiveGold.opacity(scheme == .dark ? 0.22 : 0.18),
                                                              Color.adaptiveGold.opacity(0)],
                                                     center: .center, startRadius: 1, endRadius: 27))
                                .frame(width: 54, height: 54)
                            Circle()
                                .fill(LinearGradient(colors: [Color.cardCream.opacity(scheme == .dark ? 0.18 : 0.95),
                                                              Color.cardCream.opacity(scheme == .dark ? 0.10 : 0.70)],
                                                     startPoint: .top, endPoint: .bottom))
                                .frame(width: 48, height: 48)
                                .overlay(Circle().stroke(Color.adaptiveGold.opacity(0.30), lineWidth: 0.8))
                                .shadow(color: Color.black.opacity(scheme == .dark ? 0.3 : 0.07), radius: 4, y: 2)
                            moodIllustration(mood)
                                .frame(width: 31, height: 31)
                                .foregroundColor(Color.theme(.warmCharcoal, .adaptiveGold))
                        }

                        VStack(spacing: 3) {
                            Text(mood.titleEn)
                                .font(.system(size: 12.5, weight: .semibold))
                                .foregroundColor(.adaptiveText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                            Text(mood.titleHi)
                                .font(.system(size: 10.5))
                                .foregroundColor(.adaptiveSecondary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }

                        Rectangle()
                            .fill(LinearGradient(colors: [Color.adaptiveGold.opacity(0),
                                                          Color.adaptiveGold.opacity(scheme == .dark ? 0.55 : 0.65),
                                                          Color.adaptiveGold.opacity(0)],
                                                 startPoint: .leading, endPoint: .trailing))
                            .frame(width: 30, height: 1)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 118)
                    .background(
                        ZStack {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(mood.tint)
                            // A wash of gold rising from the base — warmth without noise
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(LinearGradient(colors: [.clear,
                                                              Color.adaptiveGold.opacity(scheme == .dark ? 0.10 : 0.07)],
                                                     startPoint: .center, endPoint: .bottom))
                        }
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(LinearGradient(colors: [Color.adaptiveGold.opacity(scheme == .dark ? 0.34 : 0.42),
                                                            Color.adaptiveGold.opacity(0.12)],
                                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                                    lineWidth: 0.9)
                    )
                    .shadow(color: Color.black.opacity(scheme == .dark ? 0.26 : 0.06), radius: 7, x: 0, y: 4)
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(isHi ? "\(mood.titleHi) भाव। मार्गदर्शन के लिए दो बार छुएँ।" : "\(mood.titleEn) mood. Double tap to receive guidance.")
                .accessibilityHint(LanguageManager.shared.current == .hindi
                                   ? "दूसरा श्लोक देखने के लिए बाएँ स्वाइप करें"
                                   : "Swipe left or right for another verse")
            }
        }
        .padding(.horizontal, 20)
    }

    /// Deep link / Siri entry: open directly on the requested feeling.
    private func handleDebugLaunch() {
        #if DEBUG
        if selectedMood == nil, ProcessInfo.processInfo.arguments.contains("--show-verse") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation { selectedMood = moods.first }
            }
        }
        #endif
        // Widget tap or "Hey Siri, I'm feeling sad" lands here
        if selectedMood == nil, let name = DeepLink.shared.consumeInitialMood(),
           let mood = moods.first(where: { $0.titleEn.equalsIgnoringCase(name) }) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.92)) { selectedMood = mood }
            }
        }
    }
}

// MARK: - Smooth press feedback
struct SmoothPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, pressed in
                if pressed { SoundEffects.tap() }
            }
    }
}
