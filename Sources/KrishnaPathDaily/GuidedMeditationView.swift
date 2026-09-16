import AVFoundation
import SwiftUI

// MARK: - Guided narration voice: best installed premium/enhanced, masculine-leaning
enum GuidedVoice {
    static func best(isHi: Bool) -> AVSpeechSynthesisVoice? {
        let lang = isHi ? "hi-IN" : "en-IN"
        let candidates = AVSpeechSynthesisVoice.speechVoices().filter { $0.language.hasPrefix(lang) }
        guard !candidates.isEmpty else { return AVSpeechSynthesisVoice(language: lang) }
        let masculine = ["aarav", "madhur", "hemant", "prabhat", "daniel", "alex",
                         "arthur", "gordon", "rishi", "aaron", "nathan", "tom",
                         "oliver", "srinivas", "ravi", "aman"]
        func score(_ v: AVSpeechSynthesisVoice) -> Int {
            var s = 0
            switch v.quality {
            case .premium: s += 100
            case .enhanced: s += 80
            default: break
            }
            if masculine.contains(v.name.lowercased()) { s += 25 }
            if v.language == lang { s += 10 }
            return s
        }
        return candidates.max { score($0) < score($1) }
    }
}

// MARK: - Guided Meditations (narrated journeys)
// Three sessions (5/10/15 min): welcome → paced breath guidance → Gita
// reflection → closing bell. Narrated with the system voice at a calm rate
// over a quiet ambient bed. 10/15-min sessions are Pro.

struct GuidedSession: Identifiable {
    let id: String
    let minutes: Int
    let title: String
    let titleHi: String
    let subtitle: String
    let subtitleHi: String
    let icon: String
    let ambientFile: String
    let isPro: Bool
}

enum GuidedSessionLibrary {
    /// The narration script: (offset-in-seconds, English line, Hindi line)
    static func script(for session: GuidedSession) -> [(at: Int, en: String, hi: String)] {
        let name = session.id
        var lines: [(Int, String, String)] = [
            (0, "Welcome. Find a comfortable seat, and let your hands rest.",
                  "स्वागत है। आराम से बैठ जाइए, और अपने हाथों को विश्राम दें।"),
            (20, "Close your eyes, or soften your gaze toward the floor.",
                  "आँखें बंद कर लीजिए, या दृष्टि को ज़मीन पर कोमल कर दें।"),
            (40, "Take a slow breath in through the nose… and let it go.",
                  "नाक से धीमी साँस लीजिए… और छोड़ दीजिए।"),
            (62, "Again. Breathe in… two… three… and release everything.",
                  "फिर से। साँस लीजिए… दो… तीन… और सब कुछ छोड़ दें।"),
            (90, "Let the shoulders drop. Let the jaw loosen. You are here.",
                  "कंधे ढीले छोड़ दें। जबड़ा शिथिल कर दें। आप यहाँ मौजूद हैं।"),
        ]
        // Middle: paced breathing + a Gita reflection — deeper in longer sessions
        let mid: [(Int, String, String)] = [
            (130, "Now breathe with the lotus. In as it opens… out as it closes.",
                   "अब कमल के साथ साँस लें। खुलने पर साँस अंदर… बंद होने पर बाहर।"),
            (200, "The Gita says: yoga is evenness of mind. Thoughts will come — let them pass like clouds.",
                   "गीता कहती है: योग समत्व है। विचार आएँगे — बादल की तरह बह जाने दें।"),
            (280, "You are not the mind's noise. You are the stillness that watches it.",
                   "आप मन का शोर नहीं हैं। आप वह शांति हैं जो उसे देखती है।"),
            (360, "Act, without clinging to the fruit. This moment of quiet is your practice.",
                   "कर्म करो, फल की चिंता किए बिना। यह क्षण की शांति ही आपका अभ्यास है।"),
            (450, "Rest in this stillness a while longer. Nothing to do. Nowhere to be.",
                   "इस शांति में कुछ और देर विश्राम करें। कुछ करना नहीं। कहीं जाना नहीं।"),
        ]
        switch session.minutes {
        case 5:  lines += Array(mid.prefix(1))
        case 10: lines += Array(mid.prefix(3))
        default: lines += mid
        }
        // Closing
        lines += [
            (session.minutes * 60 - 75, "Take one more deep breath in… and let it echo out.",
                  "एक और गहरी साँस लीजिए… और उसे धीरे से छोड़ दीजिए।"),
            (session.minutes * 60 - 40, name == "sleep"
                  ? "Carry this calm into your night. Shubh ratri."
                  : "Carry this stillness into your day. One breath at a time.",
                  name == "sleep" ? "इस शांति के साथ अपनी रात सुहानी कीजिए। शुभ रात्रि।"
                                  : "इस स्थिरता को अपने दिन में ले जाइए। एक-एक साँस करते हुए।"),
        ]
        return lines.sorted { $0.0 < $1.0 }
    }
}

struct GuidedMeditationView: View {
    @ObservedObject private var lang = LanguageManager.shared
    @ObservedObject private var paywall = PaywallStore.shared
    @ObservedObject private var store = AppStore.shared
    @Environment(\.dismiss) private var dismiss
    private var isHi: Bool { lang.current == .hindi }

    @State private var activeSession: GuidedSession?

    private let sessions: [GuidedSession] = [
        GuidedSession(id: "stillness", minutes: 5,  title: "Finding Stillness", titleHi: "स्थिरता की खोज",
                      subtitle: "5 min · breath & evenness", subtitleHi: "5 मिनट · साँस और समत्व",
                      icon: "leaf.fill", ambientFile: "breath_calm", isPro: false),
        GuidedSession(id: "karma", minutes: 10, title: "Act Without Fear", titleHi: "निर्भय कर्म",
                      subtitle: "10 min · Karma Yoga reflection", subtitleHi: "10 मिनट · कर्म योग मंथन",
                      icon: "sun.max.fill", ambientFile: "river_flute", isPro: true),
        GuidedSession(id: "sleep", minutes: 15, title: "Surrender to Sleep", titleHi: "निद्रा में समर्पण",
                      subtitle: "15 min · evening wind-down", subtitleHi: "15 मिनट · सायं विश्राम",
                      icon: "moon.zzz.fill", ambientFile: "deep_meditation", isPro: true),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // Header
                VStack(alignment: .leading, spacing: 6) {
                    Text(isHi ? "मार्गदर्शित ध्यान" : "GUIDED MEDITATIONS")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(2)
                        .foregroundColor(.adaptiveGold)
                    Text(isHi ? "कृष्ण के साथ बैठिए" : "Sit with Krishna")
                        .font(.custom("Georgia", size: 26).bold())
                        .foregroundColor(.adaptiveText)
                    Text(isHi ? "एक कोमल आवाज़ मार्गदर्शन करेगी — आप केवल साँस लीजिए।"
                              : "A soft voice guides each breath. You only have to arrive.")
                        .font(.system(size: 13))
                        .foregroundColor(.adaptiveSecondary)
                }
                .padding(.top, 6)

                ForEach(sessions) { s in
                    let locked = s.isPro && !paywall.isPro
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        if locked {
                            paywall.requestPaywall(reason: .guidedMeditation)
                        } else {
                            activeSession = s   // fullScreenCover(item:) presents from this
                        }
                    } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(Color.adaptiveGold.opacity(0.12))
                                    .frame(width: 52, height: 52)
                                Image(systemName: s.icon)
                                    .font(.system(size: 20))
                                    .foregroundColor(.adaptiveGold)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(isHi ? s.titleHi : s.title)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.adaptiveText)
                                Text(isHi ? s.subtitleHi : s.subtitle)
                                    .font(.system(size: 12))
                                    .foregroundColor(.adaptiveSecondary)
                            }
                            Spacer()
                            if locked {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.adaptiveSecondary)
                                    .padding(8)
                                    .background(Circle().fill(Color.adaptiveCard))
                            } else {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                                    .padding(10)
                                    .background(Circle().fill(Color.adaptiveGold))
                            }
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
                        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
                    }
                    .buttonStyle(SmoothPressStyle())
                    .accessibilityLabel("\(isHi ? s.titleHi : s.title), \(isHi ? s.subtitleHi : s.subtitle)\(locked ? ", Pro" : "")")
                }

                Text(isHi ? "ध्यान पूरा होने पर आपका दैनिक ध्यान चिह्न स्वतः लग जाता है।"
                          : "Completing a session counts toward your daily meditation streak.")
                    .font(.system(size: 11))
                    .foregroundColor(.adaptiveSecondary)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 20)
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle(isHi ? "ध्यान" : "Guided")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar { ToolbarItem(placement: .navigationBarLeading) { NavigationBackButton() } }
        .fullScreenCover(item: $activeSession) { s in
            GuidedPlayerView(session: s)
        }
    }
}

// MARK: - Full-screen player
private struct GuidedPlayerView: View {
    let session: GuidedSession

    @ObservedObject private var lang = LanguageManager.shared
    @Environment(\.dismiss) private var dismiss
    private var isHi: Bool { lang.current == .hindi }

    @State private var elapsed: Int = 0
    @State private var finished = false
    @State private var timer: Timer?
    @State private var spoken = Set<Int>()
    @State private var breathPhase: BreathPhase = .inhale

    private var script: [(at: Int, en: String, hi: String)] { GuidedSessionLibrary.script(for: session) }

    var body: some View {
        ZStack {
            Image("meditation_night")
                .resizable().scaledToFill()
                .ignoresSafeArea()
                .overlay(Color.black.opacity(0.42).ignoresSafeArea())

            VStack(spacing: 26) {
                Spacer()
                if finished {
                    completionView
                } else {
                    // Breathing lotus + progress
                    ZStack {
                        Circle()
                            .stroke(Color.adaptiveGold.opacity(0.25), lineWidth: 5)
                            .frame(width: 210, height: 210)
                        Circle()
                            .trim(from: 0, to: Double(elapsed) / Double(session.minutes * 60))
                            .stroke(Color.adaptiveGold, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                            .frame(width: 210, height: 210)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear(duration: 1), value: elapsed)
                        BreathLotus(isRunning: true, phase: $breathPhase)
                    }
                    Text(currentLine)
                        .font(.custom("Georgia", size: 17))
                        .italic()
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                        .padding(.horizontal, 34)
                        .id(elapsed / 10) // gentle cross-fade on line change
                        .transition(.opacity)
                }
                Spacer()
                if !finished {
                    Button {
                        stopEverything()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white.opacity(0.85))
                            .frame(width: 40, height: 40)
                            .background(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1))
                    }
                    .accessibilityLabel(isHi ? "सत्र समाप्त करें" : "End session")
                    .padding(.bottom, 26)
                }
            }
        }
        .onAppear { start() }
        .onDisappear { stopEverything(persist: false) }
    }

    private var currentLine: String {
        let shown = script.last(where: { elapsed >= $0.at })
        return isHi ? (shown?.hi ?? "") : (shown?.en ?? "")
    }

    private var completionView: some View {
        VStack(spacing: 12) {
            Image(systemName: "seal.fill")
                .font(.system(size: 36))
                .foregroundColor(.adaptiveGold)
            Text(isHi ? "सत्र पूर्ण 🪷" : "Session complete 🪷")
                .font(.custom("Georgia", size: 24))
                .foregroundColor(.white)
            Text(isHi ? "आपका ध्यान दर्ज हो गया।" : "Your practice is recorded.")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.8))
        }
    }

    private func start() {
        // Quiet ambient bed under the voice
        if let url = Bundle.main.url(forResource: session.ambientFile, withExtension: "m4a"),
           let p = try? AVAudioPlayer(contentsOf: url) {
            p.numberOfLoops = -1
            p.volume = 0.16
            p.play()
            bedPlayer = p
        }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                guard !finished else { return }
                elapsed += 1
                // Speak new lines as their moment arrives
                for line in script where line.at == elapsed && !spoken.contains(line.at) {
                    spoken.insert(line.at)
                    speak(line: isHi ? line.hi : line.en)
                }
                if elapsed >= session.minutes * 60 { complete() }
            }
        }
    }

    private func speak(line: String) {
        let u = AVSpeechUtterance(string: line)
        u.voice = GuidedVoice.best(isHi: isHi)
        // Human pacing: slow, breathing room after every line, and a soft
        // volume fade-in like a real voice arriving in the room.
        u.rate = 0.37
        u.pitchMultiplier = 0.82   // deep, calm, human
        u.volume = 0.85
        u.preUtteranceDelay = 0.3
        // Long enough to take one real breath between guidance lines.
        u.postUtteranceDelay = line.hasSuffix("?") ? 1.6 : 1.1
        synth.speak(u)
    }

    private func complete() {
        finished = true
        synth.stopSpeaking(at: .immediate)
        AppStore.shared.logMeditation()
        SoundEffects.sessionComplete()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        AudioEngine.playCompletionChime()
    }

    private func stopEverything(persist: Bool = true) {
        timer?.invalidate(); timer = nil
        synth.stopSpeaking(at: .immediate)
        bedPlayer?.stop(); bedPlayer = nil
        _ = persist
        dismiss()
    }

    @State private var bedPlayer: AVAudioPlayer?
    @State private var synth = AVSpeechSynthesizer()
}

