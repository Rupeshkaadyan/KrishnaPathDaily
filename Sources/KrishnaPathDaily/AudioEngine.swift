import AVFoundation
import SwiftUI

// MARK: - Ambient sound model
struct AmbientSound: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let image: String
    let file: String // bundle resource name

    static let all: [AmbientSound] = [
        AmbientSound(id: "bells", title: "Temple Bells", subtitle: "Sacred atmosphere", image: "SoundBells", file: "sound-bells"),
        AmbientSound(id: "river", title: "River",       subtitle: "Flowing water",    image: "SoundRiver", file: "sound-river"),
        AmbientSound(id: "flute", title: "Flute",       subtitle: "Soft melody",      image: "SoundFlute", file: "sound-flute"),
        AmbientSound(id: "night", title: "Night",       subtitle: "Crickets & calm",  image: "SoundNight", file: "sound-night"),
        AmbientSound(id: "ocean", title: "Ocean",       subtitle: "Gentle waves",     image: "SoundOcean", file: "sound-ocean")
    ]
}

// MARK: - Audio Engine (looping ambient player + volume)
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
        if current?.id == sound.id, isPlaying {
            pause()
        } else {
            play(sound)
        }
    }

    func play(_ sound: AmbientSound) {
        guard let url = Bundle.main.url(forResource: sound.file, withExtension: "m4a") else { return }
        stopInternal()
        player = try? AVAudioPlayer(contentsOf: url)
        player?.numberOfLoops = -1 // loop forever
        player?.volume = Float(volume)
        player?.play()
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
}

// MARK: - Floating "now playing" pill, visible app-wide
struct NowPlayingBar: View {
    @ObservedObject private var audio = AudioEngine.shared

    var body: some View {
        if let s = audio.current {
            HStack(spacing: 12) {
                Image(s.image)
                    .resizable().scaledToFill()
                    .frame(width: 34, height: 34)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                VStack(alignment: .leading, spacing: 1) {
                    Text(s.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.adaptiveText)
                    Text(audio.isPlaying ? "Now playing" : "Paused")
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
                .accessibilityLabel(audio.isPlaying ? "Pause sound" : "Play sound")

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
                .accessibilityLabel("Stop sound")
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
