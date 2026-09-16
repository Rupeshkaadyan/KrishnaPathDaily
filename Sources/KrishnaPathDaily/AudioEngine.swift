import AVFoundation
import SwiftUI

// MARK: - Ambient sound model
struct AmbientSound: Identifiable, Equatable {
    let id: String
    let title: String
    let titleHi: String
    let subtitle: String
    let subtitleHi: String
    let image: String
    let file: String     // bundle resource name
    let isPro: Bool

    static let all: [AmbientSound] = [
        AmbientSound(id: "bells",    title: "Temple Bells", titleHi: "मंदिर की घंटियाँ", subtitle: "Sacred atmosphere", subtitleHi: "पवित्र वातावरण", image: "SoundBells",    file: "sound-bells",    isPro: false),
        AmbientSound(id: "flute",    title: "Krishna Flute", titleHi: "कृष्ण बाँसुरी",   subtitle: "Soft melody",       subtitleHi: "मधुर धुन",       image: "SoundFlute",    file: "sound-flute",    isPro: false),
        AmbientSound(id: "river",    title: "River",         titleHi: "नदी",             subtitle: "Flowing water",     subtitleHi: "बहता जल",       image: "SoundRiver",    file: "sound-river",    isPro: false),
        AmbientSound(id: "ocean",    title: "Ocean",         titleHi: "सागर",            subtitle: "Gentle waves",      subtitleHi: "कोमल लहरें",    image: "SoundOcean",    file: "sound-ocean",    isPro: false),
        AmbientSound(id: "rain",     title: "Rain",          titleHi: "वर्षा",           subtitle: "Monsoon calm",      subtitleHi: "सावन की शांति", image: "SoundRain",     file: "sound-rain",     isPro: true),
        AmbientSound(id: "forest",   title: "Forest Night",  titleHi: "वन रात्रि",       subtitle: "Deep stillness",    subtitleHi: "गहरी नीरवता",   image: "SoundForest",   file: "sound-forest",   isPro: true),
        AmbientSound(id: "tanpura",  title: "Tanpura",       titleHi: "तानपूरा",         subtitle: "Meditation drone",  subtitleHi: "ध्यान की ध्वनि", image: "SoundTanpura",  file: "sound-tanpura",  isPro: true),
        AmbientSound(id: "birds",    title: "Morning Birds", titleHi: "प्रातः के पक्षी", subtitle: "Dawn chorus",      subtitleHi: "भोर की चहचहाहट", image: "SoundBirds",    file: "sound-birds",    isPro: true),
        // v3 — original Krishna Path recordings (license-clean, generated)
        AmbientSound(id: "riverFlute",     title: "River Flute",      titleHi: "नदी बाँसुरी",        subtitle: "Flute over water",     subtitleHi: "जल पर धुन",          image: "SoundRiverFlute",     file: "river_flute",      isPro: false),
        AmbientSound(id: "templeAir",     title: "Temple Air",       titleHi: "मंदिर वातावरण",      subtitle: "Morning courtyard",   subtitleHi: "प्रातः का आँगन",     image: "SoundTempleAir",      file: "temple_air",       isPro: false),
        AmbientSound(id: "sunriseGlow",   title: "Sunrise Glow",     titleHi: "सूर्योदय आभा",       subtitle: "First light",          subtitleHi: "पहली किरण",         image: "SoundSunriseGlow",    file: "sunrise_glow",     isPro: false),
        AmbientSound(id: "breathCalm",    title: "Breath Calm",      titleHi: "श्वास शांति",        subtitle: "Slow breathing bed",  subtitleHi: "धीमी साँसों का संगीत", image: "SoundBreathCalm",   file: "breath_calm",      isPro: true),
        AmbientSound(id: "deepMeditation", title: "Deep Meditation", titleHi: "गहन ध्यान",          subtitle: "For long sittings",    subtitleHi: "लंबे सत्रों हेतु",    image: "SoundDeepMeditation", file: "deep_meditation",  isPro: true),
        AmbientSound(id: "nightChimes",   title: "Night Chimes",     titleHi: "रात्रि झंकार",       subtitle: "Temple bells at night", subtitleHi: "रात की घंटियाँ",   image: "SoundNightChimes",    file: "night_chimes",     isPro: true),
        AmbientSound(id: "rainTanpura",   title: "Rain & Tanpura",   titleHi: "वर्षा तानपूरा",      subtitle: "Monsoon drone",        subtitleHi: "सावन की धुन",       image: "SoundRainTanpura",    file: "rain_tanpura",     isPro: true),
        AmbientSound(id: "forestDawn",    title: "Forest Dawn",      titleHi: "वन भोर",            subtitle: "Birds at first light", subtitleHi: "भोर के पक्षी",      image: "SoundForestDawn",     file: "forest_dawn",      isPro: true)
    ]

    func title(for lang: AppLanguage) -> String { lang == .hindi ? titleHi : title }
    func subtitle(for lang: AppLanguage) -> String { lang == .hindi ? subtitleHi : subtitle }
}

// MARK: - Audio Engine (looping ambient player + volume + pro gating)
@MainActor
final class AudioEngine: NSObject, ObservableObject {
    static let shared = AudioEngine()

    @Published var current: AmbientSound?
    @Published var isPlaying = false
    @Published var volume: Double {
        didSet { player?.setVolume(Float(volume), fadeDuration: 0.15); UserDefaults.standard.set(volume, forKey: "audio.volume") }
    }

    private var player: AVAudioPlayer?

    override private init() {
        volume = UserDefaults.standard.object(forKey: "audio.volume") as? Double ?? 0.7
        super.init()
        configureAudioSession()
        installSessionObservers()
    }

    /// Playable in silent mode + mixes with others (it's ambient, not media).
    private func configureAudioSession() {
        #if !targetEnvironment(simulator)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)
        #endif
    }

    // MARK: - Session observers: keep UI state honest through real-world events
    // (phone call, Siri, Bluetooth unplug, media-server reset). AVAudioPlayer can
    // be paused underneath us — these observers re-sync the published state.
    private var sessionObservers: [NSObjectProtocol] = []

    private func installSessionObservers() {
        let center = NotificationCenter.default
        let session = AVAudioSession.sharedInstance()
        sessionObservers.append(center.addObserver(
            forName: AVAudioSession.interruptionNotification, object: session, queue: nil) { [weak self] note in
            let typeRaw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt ?? 0
            let optionRaw = note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let shouldResume = AVAudioSession.InterruptionOptions(rawValue: optionRaw).contains(.shouldResume)
            Task { @MainActor [weak self] in
                guard let self else { return }
                switch AVAudioSession.InterruptionType(rawValue: typeRaw) ?? .began {
                case .began:
                    self.isPlaying = false          // call/Siri started — reflect reality
                case .ended:
                    if shouldResume, self.current != nil {
                        self.resume()
                    }
                @unknown default: break
                }
            }
        })
        sessionObservers.append(center.addObserver(
            forName: AVAudioSession.routeChangeNotification, object: session, queue: nil) { [weak self] note in
            let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt ?? 0
            let isUnplug = AVAudioSession.RouteChangeReason(rawValue: raw) == .oldDeviceUnavailable
            Task { @MainActor [weak self] in
                guard let self else { return }
                // Headphones pulled out — pause and stay quiet until the user plays again.
                if isUnplug, self.current != nil {
                    self.pause()
                }
            }
        })
        sessionObservers.append(center.addObserver(
            forName: AVAudioSession.mediaServicesWereResetNotification, object: session, queue: nil) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.stopInternal()
                self.isPlaying = false
                if let s = self.current { self.play(s) } // rebuild the player after a reset
            }
        })
    }

    func toggle(_ sound: AmbientSound) {
        if sound.isPro && !PaywallStore.shared.isPro {
            PaywallStore.shared.requestPaywall(reason: .proSound)
            return
        }
        if current?.id == sound.id, isPlaying {
            pause()
        } else {
            play(sound)
        }
    }

    func play(_ sound: AmbientSound) {
        // Sounds ship inside the "Audio" folder reference in the bundle;
        // fall back to the bundle root for older build configurations.
        let url = Bundle.main.url(forResource: sound.file, withExtension: "mp3", subdirectory: "Audio")
            ?? Bundle.main.url(forResource: sound.file, withExtension: "mp3")
            ?? Bundle.main.url(forResource: sound.file, withExtension: "m4a", subdirectory: "Audio")
        guard let url else {
            assertionFailure("Ambient sound missing from bundle: \(sound.file)")
            return
        }
        configureAudioSession()
        stopInternal()
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.numberOfLoops = -1 // loop forever
            p.volume = Float(volume)
            p.prepareToPlay()
            p.play()
            player = p
        } catch {
            assertionFailure("Ambient sound failed to load: \(error.localizedDescription)")
        }
        current = sound
        isPlaying = player?.isPlaying ?? false
    }

    func pause() {
        player?.pause()
        isPlaying = false
    }

    func resume() {
        configureAudioSession()
        player?.play()
        isPlaying = player?.isPlaying ?? false
    }

    func stop() {
        stopInternal()
        current = nil
        isPlaying = false
    }

    private func stopInternal() {
        player?.stop()
        player = nil
    }

    // MARK: Mood sound bed — a second, quieter player under the mood art.
    // Independent of the ambient loop: pauses it while the bed plays and
    // restores it on exit so the user's music choice is never lost.
    private var bedPlayer: AVAudioPlayer?
    private var bedWasPlayingAmbient: AmbientSound?

    func startMoodBed(forMood moodTitle: String) {
        let file = moodBedFile(moodTitle)
        guard let url = Bundle.main.url(forResource: file, withExtension: "m4a") else { return }
        stopMoodBed(restoreAmbient: false)
        bedWasPlayingAmbient = (current != nil && isPlaying) ? current : nil
        if bedWasPlayingAmbient != nil { pause() }
        guard let p = try? AVAudioPlayer(contentsOf: url) else { return }
        p.numberOfLoops = -1
        p.volume = 0.0
        p.prepareToPlay()
        p.play()
        p.setVolume(0.32, fadeDuration: 1.6)
        bedPlayer = p
    }

    func stopMoodBed(restoreAmbient: Bool = true) {
        guard bedPlayer != nil else { return }
        bedPlayer?.setVolume(0, fadeDuration: 0.7)
        let p = bedPlayer
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) { p?.stop() }
        bedPlayer = nil
        if restoreAmbient, let s = bedWasPlayingAmbient {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { [weak self] in
                self?.play(s)
            }
        }
        bedWasPlayingAmbient = nil
    }

    private func moodBedFile(_ mood: String) -> String {
        switch mood {
        case "Sad": return "sad"
        case "Angry": return "angry"
        case "Worried": return "worried"
        case "Tired": return "tired"
        case "Lost": return "lost"
        case "Peaceful": return "peaceful"
        case "Grateful": return "grateful"
        case "Focus": return "focus"
        default: return "peaceful"
        }
    }

    /// Gentle completion bell (synthesized, no asset needed)
    static func playCompletionChime() {
        #if !targetEnvironment(simulator)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)
        #endif
        guard let url = Bundle.main.url(forResource: "sound-bells", withExtension: "mp3", subdirectory: "Audio")
                ?? Bundle.main.url(forResource: "sound-bells", withExtension: "mp3") else { return }
        let chime = try? AVAudioPlayer(contentsOf: url)
        chime?.volume = 0.8
        chime?.play()
        // Keep it alive long enough to be heard (avoids ARC deallocating mid-play)
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { _ = chime }
    }
}

// MARK: - Floating "now playing" pill, visible app-wide
struct NowPlayingBar: View {
    @ObservedObject private var audio = AudioEngine.shared
    @ObservedObject private var lang = LanguageManager.shared

    var body: some View {
        if let s = audio.current {
            HStack(spacing: 12) {
                Image(s.image)
                    .resizable().scaledToFill()
                    .frame(width: 34, height: 34)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                VStack(alignment: .leading, spacing: 1) {
                    Text(s.title(for: lang.current))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.adaptiveText)
                    Text(audio.isPlaying ? loc(.nowPlaying) : loc(.paused))
                        .font(.system(size: 10))
                        .foregroundColor(.adaptiveSecondary)
                }
                Spacer()
                Button {
                    audio.isPlaying ? audio.pause() : audio.resume()
                } label: {
                    Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(red: 30/255, green: 24/255, blue: 14/255))
                        .frame(width: 32, height: 32)
                        .background(Circle().fill(Color.adaptiveGold))
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(audio.isPlaying ? loc(.pauseSound) : loc(.playSound))

                Button {
                    audio.stop()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.adaptiveSecondary)
                        .frame(width: 28, height: 28)
                        .background(Circle().stroke(Color.adaptiveHairline, lineWidth: 1))
                }
                .buttonStyle(SmoothPressStyle())
                .accessibilityLabel(loc(.stopSound))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.adaptiveCard)
                .shadow(color: .black.opacity(0.22), radius: 14, y: 6))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.adaptiveGold.opacity(0.30), lineWidth: 1))
            .padding(.horizontal, 16)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}
