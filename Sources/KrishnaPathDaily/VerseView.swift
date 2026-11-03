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

// MARK: - Screen 2: Verse Detail
//
// Layout contract (this screen used to clip its own text):
//   • The whole page scrolls — the card grows to fit its content and is never
//     given a fixed height, so no line of Sanskrit, Hindi or English can be cut.
//   • The action bar is pinned at the bottom behind a soft scrim, so text
//     scrolls *under* a fade instead of colliding with the buttons.
//   • The mood is named inside the card as a chip ("Sad · उदासीन") rather than
//     squeezed into the top-right corner of the top bar.
struct VerseView: View {
    let mood: MoodItem
    let onBack: () -> Void
    /// Optional: hand the moment over to the jar. Nil keeps existing call sites
    /// unchanged (and keeps the verse screen usable on its own).
    var onOpenJar: (() -> Void)? = nil

    private var verses: [GitaVerse] {
        gitaVersesByMood[mood.titleEn] ?? gitaVersesByMood["Focus"]!
    }

    @State private var verseIndex = 0
    // Verse Reveal Ritual: a breath of light, then the shloka, then the hands.
    @State private var glowIn = false
    @State private var cardIn = false
    @State private var controlsIn = false
    @State private var showShare = false
    @ScaledMetric(relativeTo: .body) private var sanskritSize: CGFloat = 18
    @ScaledMetric(relativeTo: .body) private var hindiSize: CGFloat = 13.5
    @ObservedObject private var parallax = ParallaxMotion.shared
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var narration = NarrationEngine.shared
    @ObservedObject private var paywall = PaywallStore.shared
    @ObservedObject private var lang = LanguageManager.shared

    private var isHi: Bool { lang.current == .hindi }
    private var scale: CGFloat { store.profile.effectiveTextScale }

    var body: some View {
        let verse = verses[verseIndex]

        VStack(spacing: 0) {
            topBar

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    verseCard(verse)
                    arjunaLine
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)
                .padding(.bottom, 22)
                .id(verseIndex)
                .transition(.opacity.combined(with: .offset(y: 10)))
                .gesture(
                    DragGesture(minimumDistance: 30)
                        .onEnded { value in
                            if value.translation.width < -40 { nextVerse() }
                            else if value.translation.width > 40 { prevVerse() }
                        }
                )
                .accessibilityHint(isHi ? "दूसरे श्लोक के लिए स्वाइप करें" : "Swipe left or right for another verse")
                .opacity(cardIn ? 1 : 0)
                .scaleEffect(cardIn ? 1 : 0.94)
                .blur(radius: cardIn ? 0 : 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            actionBar(verse)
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
        .sheet(isPresented: $showShare) {
            VerseShareSheet(sanskrit: verses[verseIndex].sanskrit,
                            hindi: verses[verseIndex].hindi,
                            english: verses[verseIndex].english,
                            ref: verses[verseIndex].ref)
        }
        .onAppear {
            if !UIAccessibility.isReduceMotionEnabled { parallax.start() }
            SoundEffects.guidance()
            withAnimation(.easeIn(duration: 0.9)) { glowIn = true }
            withAnimation(.spring(response: 0.8, dampingFraction: 0.85).delay(0.55)) { cardIn = true }
            withAnimation(.easeOut(duration: 0.45).delay(1.35)) { controlsIn = true }
        }
        .onDisappear {
            parallax.stop()
            narration.stop()
        }
        .simultaneousGesture(TapGesture().onEnded { completeReveal() })  // tap anywhere = skip
    }

    // MARK: Top bar — back on the left, the question centered. Never cramped.

    private var topBar: some View {
        ZStack {
            Text(isHi ? "उस भाव के लिए उन्होंने क्या कहा" : "What He said to that feeling")
                .font(.system(size: 10.5, weight: .semibold))
                .tracking(1.0)
                .foregroundColor(.adaptiveSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 64)

            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.adaptiveText)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.adaptiveCard.opacity(0.8)))
                        .contentShape(Circle())
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(isHi ? "भाव पर वापस जाएँ" : "Back to moods")
                Spacer()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 4)
    }

    // MARK: The verse card

    private func verseCard(_ verse: GitaVerse) -> some View {
        VStack(spacing: 14) {
            // Which feeling this verse answers — named right on the card.
            HStack(spacing: 7) {
                Image(systemName: mood.iconName)
                    .font(.system(size: 11, weight: .semibold))
                Text("\(mood.titleEn) · \(mood.titleHi)")
                    .font(.system(size: 11.5, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundColor(.adaptiveGold)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(Color.adaptiveGold.opacity(0.12)))
            .overlay(Capsule().stroke(Color.adaptiveGold.opacity(0.28), lineWidth: 1))

            VStack(spacing: 4) {
                Text(isHi ? "भगवद् गीता" : "BHAGAVAD GITA")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(2.0)
                    .foregroundColor(.adaptiveGold)
                Text(verse.ref)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.adaptiveSecondary)
            }

            Text(verse.sanskrit)
                .font(.system(size: sanskritSize * scale, weight: .regular))
                .multilineTextAlignment(.center)
                .lineSpacing(9)
                .foregroundColor(.adaptiveText)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 2)

            HStack(spacing: 8) {
                Rectangle().fill(Color.adaptiveGold.opacity(0.25)).frame(width: 26, height: 1)
                Image("IconLotus")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
                    .foregroundColor(.adaptiveGold.opacity(0.85))
                Rectangle().fill(Color.adaptiveGold.opacity(0.25)).frame(width: 26, height: 1)
            }
            .padding(.vertical, 2)

            Text(verse.hindi)
                .font(.system(size: hindiSize * scale))
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .foregroundColor(.adaptiveText.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)

            Text(verse.english)
                .font(.custom("Georgia", size: 13.5 * scale, relativeTo: .body).italic())
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)

            // The bridge from scripture to life — inside the card so the
            // meaning is ALWAYS visually attached to the verse, never
            // floating loosely below it. Presented as reflection, never
            // as the literal words of Krishna.
            if !verse.why.isEmpty {
                VStack(alignment: .leading, spacing: 9) {
                    Text(isHi ? "आज यह क्यों मायने रखता है" : "WHY THIS MATTERS TODAY")
                        .font(.system(size: 9.5, weight: .semibold))
                        .tracking(1.6)
                        .foregroundColor(.adaptiveGold)
                    Text(isHi ? verse.whyHi : verse.why)
                        .font(.system(size: 13 * scale))
                        .lineSpacing(4)
                        .multilineTextAlignment(.leading)
                        .foregroundColor(.adaptiveText.opacity(0.92))
                        .fixedSize(horizontal: false, vertical: true)
                    if !verse.action.isEmpty {
                        HStack(alignment: .top, spacing: 7) {
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.system(size: 13))
                                .foregroundColor(.adaptiveGold)
                                .padding(.top, 2)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(isHi ? "एक छोटा कदम" : "ONE SMALL STEP")
                                    .font(.system(size: 9, weight: .semibold))
                                    .tracking(1.2)
                                    .foregroundColor(.adaptiveGold.opacity(0.9))
                                Text(isHi ? verse.actionHi : verse.action)
                                    .font(.system(size: 13 * scale, weight: .medium))
                                    .lineSpacing(4)
                                    .multilineTextAlignment(.leading)
                                    .foregroundColor(.adaptiveText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.adaptiveGold.opacity(0.08)))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.adaptiveGold.opacity(0.2), lineWidth: 1))
                .padding(.top, 2)
            }

            // Word by word: free meanings, Pro study mode. Sits inside the card
            // so a word's meaning is always next to the shloka it comes from.
            WordByWordSection(verseRef: verse.ref)
                .padding(.top, 4)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 22)
        .frame(maxWidth: 360)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.adaptiveCard.opacity(0.95))
                .shadow(color: Color.adaptiveGold.opacity(0.18), radius: 18, x: 0, y: 8)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 1)
        )
        .offset(x: parallax.offset.width * 0.4, y: parallax.offset.height * 0.4)
    }

    private var arjunaLine: some View {
        VStack(spacing: 10) {
            Text(isHi
                 ? "अर्जुन ने संदेह में पूछा। कृष्ण ने प्रेम से उत्तर दिया।"
                 : "Arjuna asked in doubt. Krishna answered in love.")
                .font(.custom("Georgia", size: 12.5).italic())
                .foregroundColor(.adaptiveSecondary)
                .multilineTextAlignment(.center)

            // The two doors meet: you chose this feeling, now let a card choose you.
            if let onOpenJar {
                Button {
                    Haptics.tap()
                    onOpenJar()
                } label: {
                    Text(isHi ? "या विस्डम जार से पूछो →" : "Or let the jar choose →")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.adaptiveGold)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(Color.adaptiveGold.opacity(0.12)))
                        .overlay(Capsule().stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1))
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(isHi ? "विस्डम जार खोलें" : "Open the Wisdom Jar")
            }
        }
        .padding(.horizontal, 30)
    }

    // MARK: Action bar — pinned, scrimmed, four honest actions

    private func actionBar(_ verse: GitaVerse) -> some View {
        HStack(spacing: 12) {
            circleAction(icon: narration.isSpeaking ? "stop.fill" : "speaker.wave.2.fill",
                         label: narration.isSpeaking
                            ? (isHi ? "सुनाना बंद करें" : "Stop narration")
                            : (isHi ? "यह श्लोक सुनें" : "Listen to this verse"),
                         active: paywall.isPro,
                         locked: !paywall.isPro) {
                narrate(verse)
            }

            circleAction(icon: store.isSaved(verse.ref) ? "bookmark.fill" : "bookmark",
                         label: store.isSaved(verse.ref)
                            ? (isHi ? "सहेजा गया" : "Saved")
                            : (isHi ? "श्लोक सहेजें" : "Save this verse"),
                         active: store.isSaved(verse.ref),
                         locked: false) {
                Haptics.tap()
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    store.toggleSaved(verse.ref, text: verse.english)
                }
                ToastCenter.shared.show(store.isSaved(verse.ref)
                    ? (isHi ? "आपके सहेजे श्लोकों में जोड़ा गया 🪷" : "Saved to your verses 🪷")
                    : (isHi ? "सहेजे श्लोकों से हटाया गया" : "Removed from saved verses"), seconds: 2)
            }

            circleAction(icon: "square.and.arrow.up",
                         label: isHi ? "कार्ड साझा करें" : "Share this verse",
                         active: false,
                         locked: false) {
                Haptics.tap()
                showShare = true
            }

            Button(action: nextVerse) {
                HStack(spacing: 8) {
                    Text(isHi ? "अगला" : "Next")
                        .font(.system(size: 15, weight: .medium))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                .frame(maxWidth: .infinity)
                .frame(height: 46)
                .background(
                    Capsule().fill(Color.adaptiveGold)
                        .shadow(color: Color.adaptiveGold.opacity(0.35), radius: 10, x: 0, y: 4)
                )
            }
            .buttonStyle(SmoothPressStyle())
            .accessibilityLabel(isHi ? "अगला श्लोक" : "Next verse")
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 26)
        .opacity(controlsIn ? 1 : 0)
        .offset(y: controlsIn ? 0 : 12)
        .background(
            // Scrim: content scrolling behind the bar fades out instead of
            // appearing chopped off at a hard edge.
            LinearGradient(colors: [Color.adaptiveBackground.opacity(0),
                                    Color.adaptiveBackground.opacity(0.92),
                                    Color.adaptiveBackground],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private func circleAction(icon: String, label: String, active: Bool, locked: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(active ? Color(red: 30/255, green: 24/255, blue: 14/255) : .adaptiveText)
                .frame(width: 46, height: 46)
                .background(
                    Circle().fill(active ? Color.adaptiveGold : Color.adaptiveCard.opacity(0.92))
                        .shadow(color: Color.adaptiveGold.opacity(0.22), radius: 8, x: 0, y: 3)
                )
                .overlay(alignment: .topTrailing) {
                    if locked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                            .padding(3)
                            .background(Circle().fill(Color.adaptiveGold))
                            .offset(x: 2, y: -2)
                    }
                }
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel(label)
    }

    // MARK: Behaviour

    /// Narration is a Pro perk. If the device has no usable speech voice, say so
    /// calmly instead of leaving the button looking dead.
    private func narrate(_ verse: GitaVerse) {
        Haptics.tap()
        guard paywall.isPro else {
            paywall.requestPaywall(reason: .narration)
            return
        }
        let started = narration.speak(verse: verse, hindiLanguage: isHi)
        if !started {
            ToastCenter.shared.show(isHi
                ? "इस फ़ोन में वाणी की आवाज़ उपलब्ध नहीं है। सेटिंग्स → एक्सेसिबिलिटी → स्पोकन कॉन्टेंट से आवाज़ डाउनलोड करें।"
                : "No narration voice is installed on this device. Download one in Settings → Accessibility → Spoken Content.", seconds: 5)
        }
    }

    private func completeReveal() {
        glowIn = true; cardIn = true; controlsIn = true
    }

    private func nextVerse() {
        if narration.isSpeaking { narration.stop() }
        completeReveal()
        Haptics.tap()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.9)) {
            verseIndex = (verseIndex + 1) % verses.count
        }
    }

    private func prevVerse() {
        if narration.isSpeaking { narration.stop() }
        completeReveal()
        Haptics.tap()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.9)) {
            verseIndex = (verseIndex - 1 + verses.count) % verses.count
        }
    }
}
