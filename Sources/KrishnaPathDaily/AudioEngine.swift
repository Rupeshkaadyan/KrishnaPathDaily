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
        AmbientSound(id: "birds",    title: "Morning Birds", titleHi: "प्रातः के पक्षी", subtitle: "Dawn chorus",       subtitleHi: "भोर की चहचहाहट", image: "SoundBirds",    file: "sound-birds",    isPro: true)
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
    }

    /// Playable in silent mode + mixes with others (it's ambient, not media).
    private func configureAudioSession() {
        #if !targetEnvironment(simulator)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)
        #endif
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
