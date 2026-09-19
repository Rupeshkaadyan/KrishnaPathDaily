import SwiftUI

// MARK: - Japa Mala: 108-bead counter
// Tap to advance one bead. Gentle haptic per bead, chime + gold burst on
// completing a round of 108. Daily rounds tracked; lifetime rounds shown.

struct JapaMalaView: View {
    @ObservedObject private var store = AppStore.shared
    @ObservedObject private var lang = LanguageManager.shared
    @State private var burst = false          // round-complete animation

    private var isHi: Bool { lang.current == .hindi }
    private var mala: AppStore.MalaState { store.malaState() }

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()

            VStack(spacing: 22) {
                Spacer(minLength: 4)

                // The mala ring
                ZStack {
                    // progress track
                    Circle()
                        .stroke(Color.adaptiveGold.opacity(0.14), lineWidth: 10)
                        .frame(width: 272, height: 272)
                    // progress arc
                    Circle()
                        .trim(from: 0, to: progressFraction)
                        .stroke(Color.adaptiveGold, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .frame(width: 272, height: 272)
                        .rotationEffect(.degrees(-90))
                        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: progressFraction)

                    // 108 tick marks — a subtle mala texture
                    ZStack {
                        ForEach(0..<108, id: \.self) { i in
                            let a = Double(i) / 108.0 * 2 * .pi - .pi / 2
                            let done = Double(i) < Double(beadPosition) / 108.0 * 108
                            RoundedRectangle(cornerRadius: 0.8)
                                .fill(done ? Color.adaptiveGold.opacity(0.75) : Color.adaptiveGold.opacity(0.16))
                                .frame(width: i % 9 == 0 ? 2.4 : 1.4, height: i % 9 == 0 ? 9 : 5)
                                .offset(y: -136)
                                .rotationEffect(.radians(a + .pi / 2))
                        }
                    }
                    .frame(width: 272, height: 272)
                    .allowsHitTesting(false)

                    // center bead button
                    Button(action: tapBead) {
                        VStack(spacing: 6) {
                            Image("IconLotus")
                                .resizable().scaledToFit()
                                .frame(width: 34, height: 34)
                                .foregroundColor(.adaptiveGold)
                            Text("\(mala.beadsToday)")
                                .font(.system(size: 52, weight: .light, design: .serif))
                                .monospacedDigit()
                                .foregroundColor(.adaptiveText)
                            Text(isHi ? "मनके आज" : "beads today")
                                .font(.system(size: 11, weight: .medium))
                                .tracking(1)
                                .foregroundColor(.adaptiveSecondary)
                        }
                        .frame(width: 200, height: 200)
                        .background(
                            Circle()
                                .fill(Color.adaptiveCard)
                                .shadow(color: Color.adaptiveGold.opacity(burst ? 0.55 : 0.18), radius: burst ? 26 : 14)
                        )
                        .overlay(Circle().stroke(Color.adaptiveGold.opacity(0.3), lineWidth: 1))
                        .scaleEffect(burst ? 1.06 : 1.0)
                    }
                    .buttonStyle(MalaPressStyle())
                    .accessibilityLabel(isHi ? "माला मनका गिनें" : "Count one bead")
                    .accessibilityValue("\(mala.beadsToday) of 108")
                    .accessibilityHint(isHi ? "टैप करके एक मनका गिनें" : "Double-tap to count one bead of 108")

                    // Round-complete overlay burst
                    if burst {
                        VStack(spacing: 10) {
                            Image("IconLotus")
                                .resizable().scaledToFit()
                                .frame(width: 40, height: 40)
                                .foregroundColor(.adaptiveGold)
                            Text(isHi ? "माला पूर्ण 🪷" : "Mala complete 🪷")
                                .font(.custom("Georgia", size: 20))
                                .foregroundColor(.adaptiveText)
                            Text(isHi ? "108 जप — अद्भुत।" : "108 chants — beautiful.")
                                .font(.system(size: 12))
                                .foregroundColor(.adaptiveSecondary)
                        }
                        .padding(24)
                        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color.adaptiveCard.opacity(0.97)))
                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.adaptiveGold.opacity(0.5), lineWidth: 1))
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                        .zIndex(5)
                    }
                }

                // Counter stats
                HStack(spacing: 0) {
                    malaStat(value: "\(mala.roundsToday)", label: isHi ? "आज के चक्कर" : "rounds today")
                    Divider().frame(height: 30).overlay(Color.adaptiveHairline)
                    malaStat(value: "\(mala.roundsLifetime)", label: isHi ? "जीवन चक्कर" : "lifetime rounds")
                }
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.adaptiveCard.opacity(0.6)))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                .padding(.horizontal, 40)

                Text(isHi ? "हरे कृष्ण हरे कृष्ण · कृष्ण कृष्ण हरे हरे" : "Hare Krishna · tap each bead as you chant")
                    .font(.system(size: 12, weight: .medium))
                    .tracking(0.8)
                    .foregroundColor(.adaptiveSecondary)
                    .multilineTextAlignment(.center)

                Spacer(minLength: 8)
            }
            .padding(.top, 8)
        }
        .navigationTitle(isHi ? "जप माला" : "Japa Mala")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var beadPosition: Int { mala.beadsToday }
    private var progressFraction: Double { Double(mala.beadsToday) / 108.0 }


    private func malaStat(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 20, weight: .semibold, design: .serif))
                .foregroundColor(.adaptiveText)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .tracking(1)
                .foregroundColor(.adaptiveSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func tapBead() {
        let completed = store.countMalaBead()
        if completed {
            // Round done — celebrate
            Haptics.success()
            SoundEffects.malaRound()
            AudioEngine.playCompletionChime()
            // A full mala is a real mindful session, even without a timer.
            HealthKitManager.shared.logMoment(seconds: 108)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { burst = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                withAnimation(.easeOut(duration: 0.4)) { burst = false }
            }
        } else {
            // Per-bead feedback. A bead should feel mechanical — the same click
            // every time — with a firmer one on each 27th to mark the quarter
            // point of the round, which is how a real mala is counted.
            if mala.beadsToday % 27 == 0 { Haptics.medium() } else { Haptics.bead() }
        }
    }
}

// Distinct press feel for the bead button
struct MalaPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
