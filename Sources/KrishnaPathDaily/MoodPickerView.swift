import SwiftUI

// MARK: - Color Palette
extension Color {
    static let warmCream = Color(red: 247/255, green: 244/255, blue: 238/255)
    static let cardCream = Color(red: 253/255, green: 251/255, blue: 244/255)
    static let warmCharcoal = Color(red: 44/255, green: 40/255, blue: 37/255)
    static let mutedTaupe = Color(red: 140/255, green: 130/255, blue: 122/255)
    static let accentGold = Color(red: 197/255, green: 160/255, blue: 89/255)
    
    // Mood Tints
    static let sadTint = Color(red: 232/255, green: 241/255, blue: 245/255)
    static let angryTint = Color(red: 251/255, green: 235/255, blue: 232/255)
    static let worriedTint = Color(red: 240/255, green: 236/255, blue: 244/255)
    static let tiredTint = Color(red: 250/255, green: 244/255, blue: 232/255)
    static let lostTint = Color(red: 239/255, green: 239/255, blue: 239/255)
    static let peacefulTint = Color(red: 234/255, green: 243/255, blue: 236/255)
    static let gratefulTint = Color(red: 250/255, green: 243/255, blue: 225/255)
    static let focusTint = Color(red: 230/255, green: 242/255, blue: 240/255)
}

// MARK: - Mood tints adapt for night (deep desaturated versions)
extension Color {
    static func moodTint(_ day: Color, _ dark: Color) -> Color { Color.theme(day, dark) }
}

struct MoodItem: Identifiable, Equatable {
    let id = UUID()
    let titleEn: String
    let titleHi: String
    let iconName: String
    let tint: Color
    
    static let all: [MoodItem] = [
        MoodItem(titleEn: "Sad", titleHi: "उदासीन", iconName: "drop.fill",
                 tint: .moodTint(.sadTint, Color(red: 38/255, green: 48/255, blue: 66/255))),
        MoodItem(titleEn: "Angry", titleHi: "गुस्सा", iconName: "flame.fill",
                 tint: .moodTint(.angryTint, Color(red: 66/255, green: 40/255, blue: 36/255))),
        MoodItem(titleEn: "Worried", titleHi: "चिंतित", iconName: "cloud.fill",
                 tint: .moodTint(.worriedTint, Color(red: 50/255, green: 46/255, blue: 66/255))),
        MoodItem(titleEn: "Tired", titleHi: "थका", iconName: "moon.zzz.fill",
                 tint: .moodTint(.tiredTint, Color(red: 62/255, green: 56/255, blue: 38/255))),
        MoodItem(titleEn: "Lost", titleHi: "खोया", iconName: "compass.drawing",
                 tint: .moodTint(.lostTint, Color(red: 44/255, green: 46/255, blue: 52/255))),
        MoodItem(titleEn: "Peaceful", titleHi: "शांत", iconName: "leaf.fill",
                 tint: .moodTint(.peacefulTint, Color(red: 36/255, green: 54/255, blue: 46/255))),
        MoodItem(titleEn: "Grateful", titleHi: "कृतज्ञ", iconName: "sun.max.fill",
                 tint: .moodTint(.gratefulTint, Color(red: 64/255, green: 54/255, blue: 32/255))),
        MoodItem(titleEn: "Focus", titleHi: "एकाग्र", iconName: "line.horizontal.3.decrease",
                 tint: .moodTint(.focusTint, Color(red: 34/255, green: 52/255, blue: 52/255)))
    ]
}

// MARK: - Sacred Geometry (Metatron's Cube — drawn in code, no asset needed)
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
            
            // Lines connecting all centers (Metatron's cube)
            for i in 0..<centers.count {
                for j in (i + 1)..<centers.count {
                    var line = Path()
                    line.move(to: centers[i])
                    line.addLine(to: centers[j])
                    context.stroke(line, with: .color(.adaptiveGold.opacity(0.10)), lineWidth: 0.8)
                }
            }
            
            // The 7 circles
            for p in centers {
                let rect = CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)
                context.stroke(Path(ellipseIn: rect), with: .color(.adaptiveGold.opacity(0.13)), lineWidth: 0.8)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Bottom Hero (sunrise image + quote overlay)
struct BottomHeroSection: View {
    @Environment(\.colorScheme) private var scheme
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Image("BackgroundSunrise")
                .resizable()
                .scaledToFill()
                .frame(height: 185)
                .frame(maxWidth: .infinity)
                .clipped()
            
            // Soft fade at top so image blends into the page (adaptive)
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

// MARK: - Screen 1: Mood Picker View
struct MoodPickerView: View {
    @State private var selectedMood: MoodItem?
    @Environment(\.colorScheme) private var systemScheme
    private var schemeDark: Bool { systemScheme == .dark }
    @ObservedObject private var theme = ThemeManager.shared
    
    let moods: [MoodItem] = MoodItem.all
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 4)
    
    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            
            // Always-on background layers (visible in both states → one continuous page)
            SacredGeometryBackground()
                .frame(height: 330)
                .frame(maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea(edges: .top)
            
            BottomHeroSection()
                .frame(maxHeight: .infinity, alignment: .bottom)
                .ignoresSafeArea(edges: .bottom)
            
            if let mood = selectedMood {
                VerseView(mood: mood, onBack: {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.92)) { selectedMood = nil }
                })
                .zIndex(2)
                .transition(.opacity.combined(with: .scale(scale: 1.03)))
            } else {
                pickerContent
                    .zIndex(1)
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.92), value: selectedMood)
        .preferredColorScheme(theme.mode == .system ? nil : (theme.mode == .dark ? .dark : .light))
        .onAppear(perform: handleDebugLaunch)
        .overlay(alignment: .topTrailing) { themeToggle }
    }
    
    /// Small sun/moon toggle (hidden while reading a verse to keep that screen pure)
    private var themeToggle: some View {
        Group {
            if selectedMood == nil {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.9)) { theme.toggle() }
                } label: {
                    Image(systemName: theme.resolvedScheme == .dark ? "sun.max.fill" : "moon.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.adaptiveGold)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(Color.adaptiveCard.opacity(0.8)))
                        .overlay(Circle().stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1))
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel("Switch day or night theme")
                .padding(.trailing, 16)
                .padding(.top, 54)
            }
        }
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
                    .shadow(color: Color.black.opacity(schemeDark ? 0.35 : 0.08), radius: 4, x: 0, y: 2)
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
    
    private var moodGrid: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(moods) { mood in
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.92)) { selectedMood = mood }
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: mood.iconName)
                            .font(.system(size: 20))
                            .foregroundColor(.adaptiveText.opacity(0.85))
                            .frame(width: 36, height: 36)
                        
                        VStack(spacing: 2) {
                            Text(mood.titleEn)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.adaptiveText)
                            Text(mood.titleHi)
                                .font(.system(size: 10))
                                .foregroundColor(.adaptiveSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 95)
                    .background(mood.tint)
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(schemeDark ? 0.25 : 0.03), radius: 4, x: 0, y: 2)
                }
                .buttonStyle(SmoothPressStyle())
            }
        }
        .padding(.horizontal, 20)
    }
    
    /// Debug helper: launch with `--show-verse` to open the verse screen directly (for screenshots/tests)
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
