import SwiftUI
import CoreMotion

// MARK: - Device-motion parallax
// The wallpaper (and card) drift a few points in the direction the phone tilts.
@MainActor
final class ParallaxMotion: ObservableObject {
    static let shared = ParallaxMotion()
    @Published var offset: CGSize = .zero

    private let manager = CMMotionManager()
    private let maxShift: CGFloat = 7 // points — subtle, never dizzy

    func start() {
        guard manager.isDeviceMotionAvailable, !manager.isDeviceMotionActive else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 24.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            Task { @MainActor [weak self] in
                guard let self, let motion else { return }
                let roll = CGFloat(min(max(motion.attitude.roll, -0.5), 0.5))
                let pitch = CGFloat(min(max(motion.attitude.pitch, -0.5), 0.5))
                let nx = -roll / 0.5 * self.maxShift
                let ny = pitch / 0.5 * self.maxShift
                // Deadband: ignore sub-point jitter so the view never re-renders for noise
                guard abs(nx - self.offset.width) > 0.35 || abs(ny - self.offset.height) > 0.35 else { return }
                self.offset = CGSize(width: nx, height: ny)
            }
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
        offset = .zero
    }
}

// MARK: - Screen 2: Verse Detail (100% of the screen — wallpaper edge-to-edge)
struct VerseView: View {
    let mood: MoodItem
    let onBack: () -> Void

    private var verses: [GitaVerse] {
        gitaVersesByMood[mood.titleEn] ?? gitaVersesByMood["Focus"]!
    }

    @State private var verseIndex = 0
    // Verse Reveal Ritual: a breath of light, then the shloka, then the hands.
    @State private var glowIn = false
    @State private var cardIn = false
    @State private var controlsIn = false
    @ScaledMetric(relativeTo: .body) private var sanskritSize: CGFloat = 17
    @ScaledMetric(relativeTo: .body) private var hindiSize: CGFloat = 13
    @ObservedObject private var parallax = ParallaxMotion.shared
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var narration = NarrationEngine.shared
    @ObservedObject private var paywall = PaywallStore.shared
    @ObservedObject private var lang2 = LanguageManager.shared

    var body: some View {
        let verse = verses[verseIndex]

        VStack(spacing: 0) {
            // Top bar: back + mood tag (inside safe area)
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.adaptiveText)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.adaptiveCard.opacity(0.7)))
                        .contentShape(Circle())
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel("Back to moods")

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(lang2.current == .hindi ? "उस भाव के लिए उन्होंने क्या कहा" : "What He said to that feeling")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundColor(.adaptiveSecondary)
                    Text("\(mood.titleEn) · \(mood.titleHi)")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(.adaptiveGold)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)

            GeometryReader { scrollGeo in
            ScrollView(showsIndicators: false) {
            // The glowing card with the real shloka
            VStack(spacing: 14) {
                Text("BHAGAVAD GITA")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(2.0)
                    .foregroundColor(.adaptiveGold)

                Text(verse.ref)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.adaptiveSecondary)

                Text(verse.sanskrit)
                    .font(.system(size: sanskritSize * store.profile.effectiveTextScale, weight: .regular))
                    .multilineTextAlignment(.center)
                    .lineSpacing(9)
                    .foregroundColor(.adaptiveText)
                    .padding(.horizontal, 2)

                Image("IconLotus")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
                    .foregroundColor(.adaptiveGold.opacity(0.85))
                    .padding(.vertical, 2)

                Text(verse.hindi)
                    .font(.system(size: hindiSize * store.profile.effectiveTextScale))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .foregroundColor(.adaptiveText.opacity(0.78))

                Text(verse.english)
                    .font(.custom("Georgia", size: 13 * store.profile.effectiveTextScale, relativeTo: .body).italic())
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .foregroundColor(.adaptiveSecondary)

                // The bridge from scripture to life — inside the card so the
                // meaning is ALWAYS visually attached to the verse, never
                // floating loosely below it. Presented as reflection, never
                // as the literal words of Krishna.
                if !verse.why.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("WHY THIS MATTERS TODAY")
                            .font(.system(size: 9.5, weight: .semibold))
                            .tracking(1.6)
                            .foregroundColor(.adaptiveGold)
                        Text(lang2.current == .hindi ? verse.whyHi : verse.why)
                            .font(.system(size: 13 * store.profile.effectiveTextScale))
                            .lineSpacing(4)
                            .multilineTextAlignment(.leading)
                            .foregroundColor(.adaptiveText.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)
                        if !verse.action.isEmpty {
                            HStack(alignment: .top, spacing: 7) {
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.system(size: 13))
                                    .foregroundColor(.adaptiveGold)
                                    .padding(.top, 2)
                                Text(lang2.current == .hindi ? verse.actionHi : verse.action)
                                    .font(.system(size: 13 * store.profile.effectiveTextScale, weight: .medium))
                                    .lineSpacing(4)
                                    .multilineTextAlignment(.leading)
                                    .foregroundColor(.adaptiveText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.adaptiveGold.opacity(0.08)))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.adaptiveGold.opacity(0.2), lineWidth: 1))
                    .padding(.top, 6)
                }
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 28)
            .frame(maxWidth: 340)
            .background(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .fill(Color.adaptiveCard.opacity(0.94))
                    .shadow(color: Color.adaptiveGold.opacity(0.18), radius: 18, x: 0, y: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 26, style: .continuous)
                    .stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1)
            )
            .padding(.horizontal, 26)
            .padding(.top, 14)
            .padding(.bottom, 20)
            .offset(x: parallax.offset.width * 0.4, y: parallax.offset.height * 0.4)

            Text(lang2.current == .hindi
                 ? "अर्जुन ने संदेह में पूछा। कृष्ण ने प्रेम से उत्तर दिया।"
                 : "Arjuna asked in doubt. Krishna answered in love.")
                .font(.custom("Georgia", size: 12.5).italic())
                .foregroundColor(.adaptiveSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
                .padding(.top, 2)
            .id(verseIndex)
            .transition(.opacity.combined(with: .offset(y: 10)))
            .gesture(
                DragGesture(minimumDistance: 30)
                    .onEnded { value in
                        if value.translation.width < -40 { nextVerse() }
                        else if value.translation.width > 40 { prevVerse() }
                    }
            )
            .accessibilityHint("Swipe left or right for another verse")
            .opacity(cardIn ? 1 : 0)
            .scaleEffect(cardIn ? 1 : 0.93)
            .blur(radius: cardIn ? 0 : 8)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: scrollGeo.size.height, alignment: .center) // card floats mid-screen
            } // GeometryReader: centers the scroll content vertically

            // Listen (Pro) + Next
            HStack(spacing: 14) {
                Button {
                    if !paywall.isPro {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        paywall.requestPaywall(reason: .narration)
                        return
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    narration.speak(verse: verses[verseIndex], hindiLanguage: lang2.current == .hindi)
                } label: {
                    Image(systemName: narration.isSpeaking ? "stop.fill" : "speaker.wave.2.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(paywall.isPro ? Color(red: 30/255, green: 24/255, blue: 14/255) : .adaptiveText)
                        .frame(width: 44, height: 44)
                        .background(
                            Capsule().fill(paywall.isPro ? Color.adaptiveGold : Color.adaptiveCard.opacity(0.9))
                                .shadow(color: Color.adaptiveGold.opacity(0.25), radius: 8, x: 0, y: 3)
                        )
                        .overlay(Capsule().stroke(Color.adaptiveGold.opacity(paywall.isPro ? 0 : 0.5), lineWidth: 1))
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(narration.isSpeaking ? "Stop narration" : "Listen to this verse")
                .accessibilityHint("Krishna Path Pro feature")

                Button(action: nextVerse) {
                    HStack(spacing: 8) {
                        Text("Next")
                            .font(.system(size: 15, weight: .medium))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                    .frame(width: 140, height: 44)
                    .background(
                        Capsule().fill(Color.adaptiveGold)
                            .shadow(color: Color.adaptiveGold.opacity(0.35), radius: 10, x: 0, y: 4)
                    )
                }
                .buttonStyle(SmoothPressStyle())
            }
            .padding(.bottom, 90)
            .opacity(controlsIn ? 1 : 0)
            .offset(y: controlsIn ? 0 : 12)
            .onDisappear { narration.stop() }
        }
        // Wallpaper owns the FULL frame — ignoresSafeArea inside .background
        // bleeds under the status bar AND home indicator, so no cream/river
        // strip can ever peek through at any edge.
        .background(
            GeometryReader { geo in
                Image("VerseBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .offset(x: parallax.offset.width, y: parallax.offset.height)
                    .scaleEffect(1.12) // headroom so parallax never reveals edges
                    .overlay(
                        // The ritual's breath of light: a slow gold bloom behind the card
                        RadialGradient(colors: [Color.adaptiveGold.opacity(glowIn ? 0.30 : 0.0), .clear],
                                       center: .center, startRadius: 30, endRadius: 340)
                            .blendMode(.plusLighter)
                            .animation(NSClassFromString("XCTestCase") != nil || UIAccessibility.isReduceMotionEnabled ? nil : .easeInOut(duration: 2.4).repeatForever(autoreverses: true), value: glowIn)
                    )
            }
            .ignoresSafeArea()
        )
        .onAppear {
            if !UIAccessibility.isReduceMotionEnabled { parallax.start() }
            SoundEffects.guidance()
            withAnimation(.easeIn(duration: 0.9)) { glowIn = true }
            withAnimation(.spring(response: 0.8, dampingFraction: 0.85).delay(0.55)) { cardIn = true }
            withAnimation(.easeOut(duration: 0.45).delay(1.35)) { controlsIn = true }
        }
        .onDisappear { parallax.stop() }
        .simultaneousGesture(TapGesture().onEnded { completeReveal() })  // tap anywhere = skip
    }

    private func completeReveal() {
        glowIn = true; cardIn = true; controlsIn = true
    }

    private func nextVerse() {
        if narration.isSpeaking { narration.stop() }
        completeReveal()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.9)) {
            verseIndex = (verseIndex + 1) % verses.count
        }
    }

    private func prevVerse() {
        if narration.isSpeaking { narration.stop() }
        completeReveal()
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.9)) {
            verseIndex = (verseIndex - 1 + verses.count) % verses.count
        }
    }
}
