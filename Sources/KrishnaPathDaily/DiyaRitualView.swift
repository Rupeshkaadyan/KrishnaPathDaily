import SwiftUI

// MARK: - Morning Diya Ritual
// The app's opening ritual on the first launch of each day:
//   temple bell → one guided breath → light the diya → today begins.
// Silence is the design: no voice, no gamification, no guilt.
// Skippable in one tap ("Not now") — the ritual invites, never demands.

struct DiyaRitualView: View {
    var onFinish: () -> Void

    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Phase { case bell, breath, diya, blessing }
    @State private var phase: Phase = .bell
    @State private var breathOut = false
    @State private var lit = false
    @State private var appeared = false

    private var isUITesting: Bool { NSClassFromString("XCTestCase") != nil }
    private var hi: Bool { lang.current == .hindi }

    var body: some View {
        ZStack {
            // Same wallpaper as Home — the ritual grows out of the app's world
            Image(scheme == .dark ? "home_night" : "home_day")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .overlay(Color.black.opacity(scheme == .dark ? 0.45 : 0.28).ignoresSafeArea())
                .accessibilityHidden(true)

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button {
                        store.completeDiyaRitual(lit: lit)
                        onFinish()
                    } label: {
                        Text(hi ? "अभी नहीं" : "Not now")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white.opacity(0.75))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .glassCapsule()
                    }
                    .accessibilityLabel(hi ? "अभी नहीं — अनुष्ठान छोड़ें" : "Not now — skip the ritual")
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                Spacer()

                switch phase {
                case .bell: bellPhase
                case .breath: breathPhase
                case .diya: diyaPhase
                case .blessing: blessingPhase
                }

                Spacer()
                Spacer()
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) { appeared = true }
            // UI tests: complete instantly so flows stay deterministic.
            if isUITesting {
                store.completeDiyaRitual(lit: true)
                onFinish()
                return
            }
            SoundEffects.templeBell()
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) { advance() }
        }
    }

    // MARK: Phase 1 — the bell settles the room

    private var bellPhase: some View {
        VStack(spacing: 18) {
            Image("IconLotus")
                .resizable()
                .scaledToFit()
                .frame(width: 46, height: 46)
                .foregroundColor(Color.adaptiveGold.opacity(appeared ? 0.95 : 0.2))
                .scaleEffect(appeared ? 1 : 0.85)
                .accessibilityHidden(true)
            Text(hi ? "एक शांत पल" : "A quiet moment")
                .font(.custom("Georgia", size: 26).bold())
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.5), radius: 4, y: 1)
            Text(hi ? "दिन शुरू होने से पहले" : "Before the day begins")
                .font(.system(size: 13))
                .tracking(1.5)
                .foregroundColor(.white.opacity(0.8))
        }
        .transition(.opacity)
    }

    // MARK: Phase 2 — one breath together

    private var breathPhase: some View {
        VStack(spacing: 26) {
            ZStack {
                Circle()
                    .stroke(Color.adaptiveGold.opacity(0.35), lineWidth: 1.5)
                    .frame(width: 150, height: 150)
                Circle()
                    .fill(Color.adaptiveGold.opacity(0.14))
                    .frame(width: 128, height: 128)
                    .scaleEffect(breathOut ? 1.0 : 0.62)
                Circle()
                    .fill(Color.adaptiveGold.opacity(0.22))
                    .frame(width: 86, height: 86)
                    .scaleEffect(breathOut ? 1.0 : 0.5)
            }
            .animation(reduceMotion ? nil : .easeInOut(duration: 3.4).repeatForever(autoreverses: true), value: breathOut)
            .accessibilityHidden(true)

            Text(breathOut ? (hi ? "साँस छोड़ो…" : "Breathe out…") : (hi ? "साँस लो…" : "Breathe in…"))
                .font(.custom("Georgia", size: 19))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.45), radius: 3, y: 1)
        }
        .transition(.opacity)
        .onAppear {
            breathOut = true // ring pulses via repeatForever; static under Reduce Motion
            // Two slow cycles, then hand over to the diya.
            DispatchQueue.main.asyncAfter(deadline: .now() + 7.4) { advance() }
        }
    }

    // MARK: Phase 3 — light the diya

    private var diyaPhase: some View {
        VStack(spacing: 22) {
            Text(hi ? "अपना दीया जलाएँ" : "Light your diya")
                .font(.custom("Georgia", size: 24).bold())
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.5), radius: 4, y: 1)
            Text(hi ? "एक छोटा संकल्प — ज्योति को देखें" : "One small intention — watch the flame")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.9))
                .shadow(color: .black.opacity(0.55), radius: 3, y: 1)

            DiyaFlame(lit: lit, reduceMotion: reduceMotion)
                .frame(width: 190, height: 170)
                .onTapGesture { lightDiya() }
                .accessibilityLabel(lit ? (hi ? "दीया जल रहा है" : "The diya is lit")
                                       : (hi ? "दीया जलाएँ" : "Light the diya"))
                .accessibilityAddTraits(.isButton)

            if !lit {
                Button(action: lightDiya) {
                    Text(hi ? "जलाएँ 🪔" : "Light it 🪔")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color(red: 0.25, green: 0.18, blue: 0.08))
                        .padding(.horizontal, 26)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(LinearGradient(colors: [Color(red: 0.984, green: 0.902, blue: 0.741),
                                                                            Color(red: 0.945, green: 0.816, blue: 0.573)],
                                                                  startPoint: .top, endPoint: .bottom)))
                        .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(isHi ? "दीया जलाएँ" : "Light the diya")
                .transition(.opacity)
            }
        }
        .transition(.opacity)
    }

    private func lightDiya() {
        guard !lit else { return }
        lit = true
        // Lighting a lamp gets the bell feel, matching the bell it plays.
        Haptics.bell()
        SoundEffects.templeBell()
        // The morning ritual is a mindful moment too — short, but real.
        HealthKitManager.shared.logMoment(seconds: 60)
        store.completeDiyaRitual(lit: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { advance() }
    }

    // MARK: Phase 4 — the blessing, then the day

    private var blessingPhase: some View {
        VStack(spacing: 16) {
            Text("🪔")
                .font(.system(size: 54))
                .accessibilityHidden(true)
            Text(hi ? "आपका दिन स्थिर रहे।" : "May your day be steady.")
                .font(.custom("Georgia", size: 22).bold())
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.5), radius: 4, y: 1)
            if store.diyaDaysLabel >= 2 {
                Text(hi ? "\(store.diyaDaysLabel) दिनों से जल रहा है · यह हमेशा यहीं है"
                        : "Lit for \(store.diyaDaysLabel) days · it's always here when you return")
                    .font(.system(size: 12.5))
                    .foregroundColor(.white.opacity(0.75))
            }
        }
        .transition(.opacity)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) { onFinish() }
        }
    }

    private func advance() {
        switch phase {
        case .bell: withAnimation(.easeInOut(duration: 0.6)) { phase = .breath }
        case .breath: withAnimation(.easeInOut(duration: 0.6)) { phase = .diya }
        // Only lightDiya() schedules an advance from .diya (and only after lit
        // is true), so this is the hand-off to the blessing. It used to be a
        // no-op "break": the blessing phase and its auto-dismiss were
        // unreachable, and anyone who lit the diya sat on the lit screen until
        // they tapped Not now. The flow suite found this (diya-lighting).
        case .diya: withAnimation(.easeInOut(duration: 0.6)) { phase = .blessing }
        case .blessing: onFinish()
        }
    }
}

// MARK: - The diya, drawn entirely in code (crisp on every device, no asset)
struct DiyaFlame: View {
    let lit: Bool
    var reduceMotion = false
    @State private var flicker = false

    var body: some View {
        ZStack {
            // Warm halo once lit
            Circle()
                .fill(RadialGradient(colors: [Color(red: 1.0, green: 0.82, blue: 0.45).opacity(lit ? 0.5 : 0),
                                              .clear],
                                     center: .center, startRadius: 4, endRadius: 92))
                .frame(width: 190, height: 190)
                .scaleEffect(lit ? (reduceMotion ? 1.0 : (flicker ? 1.05 : 0.97)) : 0.8)
                .opacity(lit ? 0.9 : 0)
                .accessibilityHidden(true)

            // Flame
            FlameShape()
                .fill(LinearGradient(colors: lit
                                     ? [Color(red: 1.0, green: 0.95, blue: 0.72),
                                        Color(red: 1.0, green: 0.72, blue: 0.25),
                                        Color(red: 0.95, green: 0.45, blue: 0.12)]
                                     : [Color.gray.opacity(0.55), Color(red: 0.35, green: 0.3, blue: 0.25).opacity(0.45)],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: 26, height: 44)
                .offset(y: -52)
                .scaleEffect(lit ? 1.0 : 0.72, anchor: .bottom)
                .opacity(lit ? 1 : 0.85)
                .animation(.spring(response: 0.7, dampingFraction: 0.6), value: lit)
                .accessibilityHidden(true)

            // Wick
            Capsule()
                .fill(Color(red: 0.25, green: 0.16, blue: 0.08))
                .frame(width: 4, height: 10)
                .offset(y: -26)
                .accessibilityHidden(true)

            // Brass bowl
            BowlShape()
                .fill(LinearGradient(colors: [Color(red: 0.86, green: 0.66, blue: 0.34),
                                              Color(red: 0.62, green: 0.44, blue: 0.18),
                                              Color(red: 0.45, green: 0.30, blue: 0.12)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 150, height: 74)
                .shadow(color: .black.opacity(0.4), radius: 10, y: 6)
                .accessibilityHidden(true)

            // Oil glint
            Ellipse()
                .fill(Color(red: 1.0, green: 0.9, blue: 0.6).opacity(lit ? 0.5 : 0.3))
                .frame(width: 108, height: 12)
                .offset(y: -18)
                .accessibilityHidden(true)
        }
        .onAppear { startFlickerIfNeeded() }
        .onChange(of: lit) { startFlickerIfNeeded() }
    }

    private func startFlickerIfNeeded() {
        guard lit, !reduceMotion else { return }
        withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { flicker = true }
    }

    struct FlameShape: Shape {
        func path(in rect: CGRect) -> Path {
            var p = Path()
            let w = rect.width, h = rect.height
            p.move(to: CGPoint(x: w / 2, y: 0))
            p.addCurve(to: CGPoint(x: w, y: h * 0.62),
                       control1: CGPoint(x: w * 0.98, y: h * 0.22),
                       control2: CGPoint(x: w * 1.04, y: h * 0.46))
            p.addCurve(to: CGPoint(x: w / 2, y: h),
                       control1: CGPoint(x: w * 0.94, y: h * 0.9),
                       control2: CGPoint(x: w * 0.72, y: h))
            p.addCurve(to: CGPoint(x: 0, y: h * 0.62),
                       control1: CGPoint(x: w * 0.28, y: h),
                       control2: CGPoint(x: w * 0.06, y: h * 0.9))
            p.addCurve(to: CGPoint(x: w / 2, y: 0),
                       control1: CGPoint(x: -w * 0.04, y: h * 0.46),
                       control2: CGPoint(x: w * 0.02, y: h * 0.22))
            p.closeSubpath()
            return p
        }
    }

    struct BowlShape: Shape {
        func path(in rect: CGRect) -> Path {
            var p = Path()
            let w = rect.width, h = rect.height
            p.move(to: CGPoint(x: 0, y: h * 0.18))
            p.addLine(to: CGPoint(x: w, y: h * 0.18))
            p.addCurve(to: CGPoint(x: w * 0.72, y: h),
                       control1: CGPoint(x: w * 0.94, y: h * 0.85),
                       control2: CGPoint(x: w * 0.85, y: h))
            p.addLine(to: CGPoint(x: w * 0.28, y: h))
            p.addCurve(to: CGPoint(x: 0, y: h * 0.18),
                       control1: CGPoint(x: w * 0.15, y: h),
                       control2: CGPoint(x: w * 0.06, y: h * 0.85))
            p.closeSubpath()
            return p
        }
    }
}
