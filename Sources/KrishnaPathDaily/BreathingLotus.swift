import SwiftUI

// MARK: - Guided breathing: a drawn lotus that opens and closes with the breath
// Cycle: inhale 4s -> hold 4s -> exhale 6s, driven only while the session runs.

enum BreathPhase {
    case inhale, hold, exhale

    var label: (en: String, hi: String) {
        switch self {
        case .inhale: return ("Breathe in", "साँस लो")
        case .hold:   return ("Hold", "रोको")
        case .exhale: return ("Let go", "छोड़ दो")
        }
    }
}

// Petal shape: pointed tip, rounded base
struct LotusPetalPath: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        p.move(to: CGPoint(x: w / 2, y: 0))
        p.addCurve(to: CGPoint(x: w / 2, y: h),
                   control1: CGPoint(x: w * 1.02, y: h * 0.28),
                   control2: CGPoint(x: w * 1.02, y: h * 0.78))
        p.addCurve(to: CGPoint(x: w / 2, y: 0),
                   control1: CGPoint(x: -w * 0.02, y: h * 0.78),
                   control2: CGPoint(x: -w * 0.02, y: h * 0.28))
        p.closeSubpath()
        return p
    }
}

struct BreathLotus: View {
    let isRunning: Bool
    @Binding var phase: BreathPhase
    @ObservedObject private var lang = LanguageManager.shared

    @State private var openness: CGFloat = 0.15
    @State private var currentCycle: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let petalGold = Color(red: 0.88, green: 0.72, blue: 0.43)

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                // soft glow
                Circle()
                    .fill(Self.petalGold.opacity(0.10 + 0.10 * Double(openness)))
                    .frame(width: 196, height: 196)
                    .blur(radius: 2)

                // 7 petals
                ZStack {
                    ForEach(0..<7, id: \.self) { i in
                        LotusPetalPath()
                            .fill(
                                LinearGradient(colors: [Self.petalGold.opacity(0.42),
                                                        Self.petalGold.opacity(0.10)],
                                               startPoint: .top, endPoint: .bottom)
                            )
                            .overlay(
                                LotusPetalPath()
                                    .stroke(Self.petalGold.opacity(0.35), lineWidth: 0.8)
                            )
                            .frame(width: 44, height: 104)
                            .offset(y: -52) // base at center, tip upward
                            .rotationEffect(.degrees(Double(i) * 360.0 / 7.0))
                            .scaleEffect(0.42 + 0.58 * openness)
                            .opacity(0.45 + 0.55 * openness)
                    }
                    // center jewel
                    Circle()
                        .fill(Self.petalGold.opacity(0.85))
                        .frame(width: 10 + 6 * openness, height: 10 + 6 * openness)
                        .shadow(color: Self.petalGold.opacity(0.6), radius: 6)
                }
                .frame(width: 196, height: 196)
            }
            .accessibilityHidden(true)

            // Phase label
            Text(phaseLabel)
                .font(.system(size: 14, weight: .medium))
                .tracking(1.2)
                .foregroundColor(.white.opacity(0.9))
                .contentTransition(.opacity)
                .animation(.easeInOut(duration: 0.6), value: phase)
        }
        .task(id: isRunning) { await runBreathCycle() }
        .onChange(of: isRunning) { _, running in
            guard !running else { return }
            currentCycle?.cancel() // stop mid-phase immediately
            withAnimation(.easeInOut(duration: 1.2)) { openness = 0.15 }
            phase = .inhale
        }
        .onDisappear {
            currentCycle?.cancel()
        }
    }

    private var phaseLabel: String {
        let l = phase.label
        return lang.current == .hindi ? l.hi : l.en
    }

    @MainActor
    private func runBreathCycle() async {
        // One cancellable Task per breath cycle. Pause/end cancels it mid-phase,
        // so loops can never stack (the old try? version kept running after cancel
        // and each resume added another loop -> phases flipping faster and faster).
        while !Task.isCancelled {
            let cycle = Task { @MainActor in
                // inhale
                phase = .inhale
                if reduceMotion { openness = 1.0 } else { withAnimation(.easeInOut(duration: 4)) { openness = 1.0 } }
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                guard !Task.isCancelled else { return }
                // hold
                phase = .hold
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                guard !Task.isCancelled else { return }
                // exhale
                phase = .exhale
                if reduceMotion { openness = 0.12 } else { withAnimation(.easeInOut(duration: 6)) { openness = 0.12 } }
                try? await Task.sleep(nanoseconds: 6_000_000_000)
            }
            currentCycle = cycle
            await cycle.value
            if Task.isCancelled { return }
        }
    }
}
