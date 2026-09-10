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
        MoodItem(titleEn: "Focus",    titleHi: "एकाग्र", iconName: "scope",                        tint: .focusTint)
    ]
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
            Image("BackgroundSunrise")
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

                Text("A BETTER YOU BEGINS WITH A SMALL HONEST STEP")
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
    }
}

// MARK: - Screen 1: Mood Picker
struct MoodPickerView: View {
    var onClose: () -> Void = {}
    @State private var selectedMood: MoodItem?
    @Environment(\.colorScheme) private var scheme
    @ObservedObject private var theme = ThemeManager.shared

    let moods: [MoodItem] = MoodItem.all
    let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)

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
                })
                .zIndex(2)
                .transition(.opacity.combined(with: .scale(scale: 1.02)))
            } else {
                pickerContent
                    .zIndex(1)
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.92), value: selectedMood)
        .onAppear(perform: handleDebugLaunch)
        .overlay(alignment: .topTrailing) { themeToggle }
        .overlay(alignment: .topLeading) { closeButton }
    }

    /// X button — leaves the mood screen (back to Home).
    private var closeButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onClose()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.adaptiveText)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Color.adaptiveCard.opacity(0.8)))
                .overlay(Circle().stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1))
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel("Close moods")
        .padding(.leading, 16)
        .padding(.top, 54)
    }

    /// Sun/moon button — cycles Auto → Day/Night → back to Auto,
    /// so the app can always return to following the system.
    private var themeToggle: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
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
        .accessibilityLabel("Theme: \(theme.mode.rawValue). Tap to change.")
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
                    .accessibilityLabel("Krishna Path Daily logo")

                VStack(alignment: .leading, spacing: 4) {
                    Text("Krishna Path Daily")
                        .font(.custom("Georgia", size: 22))
                        .bold()
                        .foregroundColor(.adaptiveText)
                    Text("— A CALMER YOU —")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(1.5)
                        .foregroundColor(.adaptiveSecondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("One").font(.system(size: 11)).foregroundColor(.adaptiveSecondary)
                Text("Step").font(.system(size: 11)).foregroundColor(.adaptiveSecondary)
                Text("Closer").font(.system(size: 11)).foregroundColor(.adaptiveSecondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }

    /// Returns the mood-specific illustration image.
    private func moodIllustration(_ mood: MoodItem) -> some View {
        let map: [String: String] = [
            "Sad": "sad", "Angry": "angry", "Worried": "worried",
            "Tired": "tired", "Lost": "lost", "Peaceful": "peaceful",
            "Grateful": "grateful", "Focus": "focus"
        ]
        return Image(map[mood.titleEn] ?? "sad")
            .resizable()
            .scaledToFit()
    }

    private var questionSection: some View {
        VStack(spacing: 6) {
            Text("How are you feeling today?")
                .font(.custom("Georgia", size: 24))
                .foregroundColor(.adaptiveText)
            Text("Choose a mood, and let Krishna guide you.")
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
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.92)) { selectedMood = mood }
                } label: {
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Color.cardCream.opacity(scheme == .dark ? 0.14 : 0.85))
                                .frame(width: 44, height: 44)
                            Image("MoodIllustrations")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 28, height: 28)
                                .foregroundColor(Color.theme(.warmCharcoal, .adaptiveGold))
                        }
                        .hidden() // fallback — individual mood images used below

                        // Use per-mood illustration images
                        moodIllustration(mood)
                            .frame(width: 36, height: 36)

                        VStack(spacing: 3) {
                            Text(mood.titleEn)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.adaptiveText)
                            Text(mood.titleHi)
                                .font(.system(size: 10))
                                .foregroundColor(.adaptiveSecondary)
                        }

                        Rectangle()
                            .fill(Color.adaptiveGold.opacity(scheme == .dark ? 0.35 : 0.45))
                            .frame(width: 22, height: 1)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 104)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(mood.tint)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.adaptiveGold.opacity(scheme == .dark ? 0.18 : 0.25), lineWidth: 0.7)
                    )
                    .shadow(color: Color.black.opacity(scheme == .dark ? 0.22 : 0.04), radius: 5, x: 0, y: 3)
                }
                .buttonStyle(SmoothPressStyle())
            }
        }
        .padding(.horizontal, 20)
    }

    /// Debug helper: launch with `--show-verse` to open the verse screen directly.
    private func handleDebugLaunch() {
        #if DEBUG
        if selectedMood == nil, ProcessInfo.processInfo.arguments.contains("--show-verse") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                withAnimation { selectedMood = moods.first }
            }
        }
        #endif
    }
}

// MARK: - Smooth press feedback
struct SmoothPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
