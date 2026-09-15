import SwiftUI

// MARK: - Ambient Sounds screen (category chips, 2-col cards, now playing)
struct AmbientSoundsView: View {
    @ObservedObject private var audio = AudioEngine.shared
    @ObservedObject private var lang = LanguageManager.shared
    @ObservedObject private var paywall = PaywallStore.shared
    @State private var category = "All"
    @State private var showPlayer = false

    private let categories = ["All", "Temple", "Nature", "Meditation", "Night"]

    private func matches(_ s: AmbientSound) -> Bool {
        switch category {
        case "Temple":     return ["bells", "tanpura", "templeAir", "nightChimes"].contains(s.id)
        case "Nature":     return ["river", "ocean", "rain", "birds", "riverFlute", "forestDawn", "sunriseGlow"].contains(s.id)
        case "Meditation": return ["flute", "tanpura", "breathCalm", "deepMeditation", "rainTanpura"].contains(s.id)
        case "Night":      return ["forest", "rain", "nightChimes", "deepMeditation"].contains(s.id)
        default:           return true
        }
    }

    private let cols = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Category chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(categories, id: \.self) { c in
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { category = c }
                            } label: {
                                Text(c)
                                    .font(.system(size: 13, weight: category == c ? .semibold : .regular))
                                    .foregroundColor(category == c ? Color(red: 30/255, green: 24/255, blue: 14/255) : .adaptiveText)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(Capsule().fill(category == c ? AnyShapeStyle(Color.adaptiveGold)
                                                                              : AnyShapeStyle(Color.adaptiveCard)))
                                    .overlay(Capsule().stroke(Color.adaptiveHairline, lineWidth: 1))
                            }
                            .buttonStyle(SmoothPressStyle())
                        }
                    }
                    .padding(.horizontal, 18)
                }
                .padding(.top, 8)

                LazyVGrid(columns: cols, spacing: 14) {
                    ForEach(AmbientSound.all.filter(matches)) { s in
                        SoundCard(sound: s,
                                  isActive: audio.current?.id == s.id,
                                  isPlaying: audio.current?.id == s.id && audio.isPlaying,
                                  isLocked: s.isPro && !paywall.isPro,
                                  lang: lang.current) {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                audio.toggle(s)
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)

                Text("Play softly during meditation, journaling, or before sleep. Loops endlessly, gentle on battery.")
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
                    .padding(.horizontal, 22)
                    .padding(.bottom, 110)
            }
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle("Ambient Sounds")
        .navigationBarTitleDisplayMode(.inline)
        .overlay(alignment: .bottom) {
            // Tap the now-playing pill to open the volume sheet
            NowPlayingBar()
                .onTapGesture { showPlayer = true }
                .padding(.bottom, 8)
        }
        .sheet(isPresented: $showPlayer) {
            if audio.current != nil {
                SoundPlayerSheet()
                    .presentationDetents([.height(300)])
                    .presentationDragIndicator(.visible)
            }
        }
    }
}

// MARK: - Sound card
private struct SoundCard: View {
    let sound: AmbientSound
    let isActive: Bool
    let isPlaying: Bool
    let isLocked: Bool
    let lang: AppLanguage
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottomLeading) {
                Image(sound.image)
                    .resizable().scaledToFill()
                    .frame(height: 150)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        LinearGradient(colors: [.clear, .black.opacity(0.55)],
                                       startPoint: .center, endPoint: .bottom)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    )
                    .opacity(isLocked ? 0.55 : 1.0)

                VStack(alignment: .leading, spacing: 2) {
                    Text(sound.title(for: lang))
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    Text(sound.subtitle(for: lang))
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.85))
                }
                .padding(12)

                // Play/pause — or lock for pro sounds
                VStack {
                    HStack {
                        Spacer()
                        ZStack {
                            Circle().fill(.ultraThinMaterial).frame(width: 34, height: 34)
                            Image(systemName: isLocked ? "lock.fill" : (isPlaying ? "pause.fill" : "play.fill"))
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(isLocked ? Color.adaptiveGold : .white)
                        }
                        .padding(10)
                    }
                    Spacer()
                }

                if isActive {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.adaptiveGold, lineWidth: 2)
                }
            }
            .frame(height: 150)
            .shadow(color: .black.opacity(0.18), radius: 10, y: 5)
        }
        .buttonStyle(SmoothPressStyle())
        .accessibilityLabel("\(sound.title(for: lang)), \(isLocked ? "pro" : (isPlaying ? "playing" : "play"))")
    }
}

// MARK: - Volume / now-playing sheet
private struct SoundPlayerSheet: View {
    @ObservedObject private var audio = AudioEngine.shared
    @ObservedObject private var lang = LanguageManager.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.adaptiveBackground.ignoresSafeArea()
            VStack(spacing: 22) {
                if let s = audio.current {
                    Image(s.image)
                        .resizable().scaledToFill()
                        .frame(width: 110, height: 110)
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color.adaptiveGold.opacity(0.4), lineWidth: 1))
                        .shadow(color: .black.opacity(0.2), radius: 12, y: 6)

                    VStack(spacing: 3) {
                        Text(s.title(for: lang.current))
                            .font(.custom("Georgia", size: 19).bold())
                            .foregroundColor(.adaptiveText)
                        Text(audio.isPlaying ? loc(.nowPlaying) : loc(.paused))
                            .font(.system(size: 12))
                            .foregroundColor(.adaptiveSecondary)
                    }

                    // Volume
                    HStack(spacing: 12) {
                        Image(systemName: "speaker.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.adaptiveSecondary)
                        Slider(value: $audio.volume, in: 0...1)
                            .tint(Color.adaptiveGold)
                        Image(systemName: "speaker.wave.3.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.adaptiveSecondary)
                    }
                    .padding(.horizontal, 26)

                    // Play/pause
                    Button {
                        audio.isPlaying ? audio.pause() : audio.resume()
                    } label: {
                        Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                            .frame(width: 66, height: 66)
                            .background(Circle().fill(Color.adaptiveGold))
                            .shadow(color: Color.adaptiveGold.opacity(0.4), radius: 12, y: 5)
                    }
                    .buttonStyle(SmoothPressStyle())
                    .accessibilityLabel(audio.isPlaying ? "Pause" : "Play")
                }
            }
            .padding(.top, 26)
        }
    }
}
