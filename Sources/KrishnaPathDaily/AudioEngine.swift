import AVFoundation
import MediaPlayer
import SwiftUI

// MARK: - Ambient sound model
struct AmbientSound: Identifiable, Equatable {
    let id: String
    let title: String
    let titleHi: String
    let subtitle: String
    let subtitleHi: String
    let image: String
    let file: String     // resource name, resolved through AudioAssets
    let isPro: Bool

    func title(for lang: AppLanguage) -> String { lang == .hindi ? titleHi : title }
    func subtitle(for lang: AppLanguage) -> String { lang == .hindi ? subtitleHi : subtitle }

    /// False when the asset is missing from the bundle. The list shows these as
    /// unavailable instead of letting them fail silently on tap.
    var isAvailable: Bool { AudioAssets.exists(file) }

    // Every file here is authored by Tools/Audio/generate_audio.py to one
    // mastering standard: stereo 48 kHz, -20 LUFS, seamless 76-second loop.
    // The previous pack mixed sources with no mastering step, which is what made
    // it feel cheap — mono, 7.5 kbps at worst, and spanning 40 dB of loudness.
    static let all: [AmbientSound] = [
        // ---- Free ----
        AmbientSound(id: "bells", title: "Temple Bells", titleHi: "मंदिर की घंटियाँ", subtitle: "Sacred atmosphere", subtitleHi: "पवित्र वातावरण", image: "SoundBells", file: "amb_bells", isPro: false),
        AmbientSound(id: "flute", title: "Krishna Flute", titleHi: "कृष्ण बाँसुरी", subtitle: "Soft melody", subtitleHi: "मधुर धुन", image: "SoundFlute", file: "amb_flute", isPro: false),
        AmbientSound(id: "river", title: "River", titleHi: "नदी", subtitle: "Flowing water", subtitleHi: "बहता जल", image: "SoundRiver", file: "amb_river", isPro: false),
        AmbientSound(id: "ocean", title: "Ocean", titleHi: "सागर", subtitle: "Gentle waves", subtitleHi: "कोमल लहरें", image: "SoundOcean", file: "amb_ocean", isPro: false),
        AmbientSound(id: "riverFlute", title: "River Flute", titleHi: "नदी बाँसुरी", subtitle: "Flute over water", subtitleHi: "जल पर धुन", image: "SoundRiverFlute", file: "amb_ganga", isPro: false),
        AmbientSound(id: "templeAir", title: "Temple Air", titleHi: "मंदिर वातावरण", subtitle: "Morning courtyard", subtitleHi: "प्रातः का आँगन", image: "SoundTempleAir", file: "amb_aarti", isPro: false),
        AmbientSound(id: "sunriseGlow", title: "Sunrise Glow", titleHi: "सूर्योदय आभा", subtitle: "First light", subtitleHi: "पहली किरण", image: "SoundSunriseGlow", file: "amb_karuna", isPro: false),
        AmbientSound(id: "breathCalm", title: "Breath Calm", titleHi: "श्वास शांति", subtitle: "Slow breathing bed", subtitleHi: "धीमी साँसों का संगीत", image: "SoundBreathCalm", file: "amb_shanti", isPro: false),

        // ---- Pro ----
        AmbientSound(id: "rain", title: "Rain", titleHi: "वर्षा", subtitle: "Monsoon calm", subtitleHi: "सावन की शांति", image: "SoundRain", file: "amb_rain", isPro: true),
        AmbientSound(id: "forest", title: "Forest Night", titleHi: "वन रात्रि", subtitle: "Deep stillness", subtitleHi: "गहरी नीरवता", image: "SoundForest", file: "amb_forest_night", isPro: true),
        AmbientSound(id: "tanpura", title: "Tanpura", titleHi: "तानपूरा", subtitle: "Meditation drone", subtitleHi: "ध्यान की ध्वनि", image: "SoundTanpura", file: "amb_tanpura", isPro: true),
        AmbientSound(id: "birds", title: "Morning Birds", titleHi: "प्रातः के पक्षी", subtitle: "Dawn chorus", subtitleHi: "भोर की चहचहाहट", image: "SoundBirds", file: "amb_birds", isPro: true),
        AmbientSound(id: "deepMeditation", title: "Deep Meditation", titleHi: "गहन ध्यान", subtitle: "For long sittings", subtitleHi: "लंबे सत्रों हेतु", image: "SoundDeepMeditation", file: "amb_om", isPro: true),
        AmbientSound(id: "nightChimes", title: "Night Chimes", titleHi: "रात्रि झंकार", subtitle: "Temple bells at night", subtitleHi: "रात की घंटियाँ", image: "SoundNightChimes", file: "amb_chimes", isPro: true),
        AmbientSound(id: "rainTanpura", title: "Rain & Tanpura", titleHi: "वर्षा तानपूरा", subtitle: "Monsoon drone", subtitleHi: "सावन की धुन", image: "SoundRainTanpura", file: "amb_monsoon_roof", isPro: true),
        AmbientSound(id: "forestDawn", title: "Forest Dawn", titleHi: "वन भोर", subtitle: "Birds at first light", subtitleHi: "भोर के पक्षी", image: "SoundForestDawn", file: "amb_sitar", isPro: true),

        // ---- New in v4 ----
        AmbientSound(id: "bowls", title: "Singing Bowls", titleHi: "सिंगिंग बाउल", subtitle: "Long, deep resonance", subtitleHi: "गहरी अनुनाद", image: "SoundDeepMeditation", file: "amb_singing_bowls", isPro: true),
        AmbientSound(id: "veena", title: "Veena", titleHi: "वीणा", subtitle: "Saraswati's strings", subtitleHi: "वीणा की झंकार", image: "SoundTanpura", file: "amb_veena", isPro: true),
        AmbientSound(id: "himalaya", title: "Himalayan Wind", titleHi: "हिमालयी पवन", subtitle: "Thin, high air", subtitleHi: "ऊँचाई की हवा", image: "SoundForestDawn", file: "amb_wind", isPro: true),
    ]
}

// MARK: - Audio Engine
//
// Owns the shared AVAudioSession, the looping ambient player, and the quieter
// mood bed underneath it. Everything here fades rather than cuts: the previous
// implementation called `stop()` and `play()` back to back, so every sound
// change produced an audible click.
@MainActor
final class AudioEngine: NSObject, ObservableObject {
    static let shared = AudioEngine()

    @Published var current: AmbientSound?
    @Published var isPlaying = false
    @Published var volume: Double {
        didSet {
            player?.setVolume(Float(volume), fadeDuration: 0.15)
            UserDefaults.standard.set(volume, forKey: "audio.volume")
        }
    }

    /// Set while a sleep timer is counting down, so the UI can show the remaining time.
    @Published var sleepTimerEndsAt: Date?

    /// Set when a bundled sound can't be found — surfaced as a calm toast, never a crash.
    @Published var lastError: String?

    private var player: AVAudioPlayer?
    private var fadeWork: DispatchWorkItem?
    private var sleepWork: DispatchWorkItem?

    /// The audio session is configured lazily, on the first sound the user
    /// actually starts. Activating a `.playback` session at launch would
    /// interrupt their music before they asked for anything, and costs launch time.
    private var sessionIsLive = false

    override private init() {
        volume = UserDefaults.standard.object(forKey: "audio.volume") as? Double ?? 0.7
        super.init()
        // Baseline: mix politely and respect the mute switch, so the app never
        // stops the user's music just by being opened. Looping sound is what
        // upgrades the session to .playback, on demand.
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default,
                                                        options: [.mixWithOthers])
        installSessionObservers()
        installNarrationObserver()
        installRemoteCommands()
    }

    /// Playable in silent mode (it's ambient, not media). Called on demand only.
    ///
    /// Not gated on the simulator: the old `#if !targetEnvironment(simulator)`
    /// guard meant audio behaved differently in the one place it gets tested.
    private func configureAudioSession() {
        guard !sessionIsLive else { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [])
        try? session.setActive(true)
        sessionIsLive = true
    }

    // MARK: - Session observers: keep UI state honest through real-world events
    // (phone call, Siri, Bluetooth unplug, media-server reset). AVAudioPlayer can
    // be paused underneath us — these observers re-sync the published state.
    private var sessionObservers: [NSObjectProtocol] = []

    private func installSessionObservers() {
        let center = NotificationCenter.default
        let session = AVAudioSession.sharedInstance()

        sessionObservers.append(center.addObserver(
            forName: AVAudioSession.interruptionNotification, object: session, queue: nil
        ) { [weak self] note in
            let typeRaw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt ?? 0
            let optionRaw = note.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let shouldResume = AVAudioSession.InterruptionOptions(rawValue: optionRaw)
                .contains(.shouldResume)
            Task { @MainActor [weak self] in
                guard let self else { return }
                switch AVAudioSession.InterruptionType(rawValue: typeRaw) ?? .began {
                case .began:
                    self.isPlaying = false          // call/Siri started — reflect reality
                    self.updateNowPlaying()
                case .ended:
                    if shouldResume, self.current != nil { self.resume() }
                @unknown default:
                    break
                }
            }
        })

        sessionObservers.append(center.addObserver(
            forName: AVAudioSession.routeChangeNotification, object: session, queue: nil
        ) { [weak self] note in
            let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt ?? 0
            let isUnplug = AVAudioSession.RouteChangeReason(rawValue: raw) == .oldDeviceUnavailable
            Task { @MainActor [weak self] in
                guard let self else { return }
                // Headphones pulled out — pause and stay quiet until the user plays again.
                if isUnplug, self.current != nil { self.pause() }
            }
        })

        sessionObservers.append(center.addObserver(
            forName: AVAudioSession.mediaServicesWereResetNotification, object: session, queue: nil
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                let wasPlaying = self.current
                self.stopInternal()
                self.isPlaying = false
                self.sessionIsLive = false
                if let s = wasPlaying { self.play(s) }   // rebuild the player after a reset
            }
        })
    }

    /// Verse narration pauses ambient sound while it speaks. `NarrationEngine`
    /// has always posted this notification — but nothing listened, so whatever the
    /// user was playing never came back afterwards.
    private func installNarrationObserver() {
        sessionObservers.append(NotificationCenter.default.addObserver(
            forName: AudioEngine.resumeAmbientNotification, object: nil, queue: nil
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.current != nil, !self.isPlaying,
                      self.player != nil else { return }
                self.resume()
            }
        })
    }

    static let resumeAmbientNotification = Notification.Name("kpd.resumeAmbient")

    // MARK: - Playback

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
        guard let url = AudioAssets.url(named: sound.file) else {
            // A missing asset must never crash the app or look "broken" — say so calmly.
            report("That sound isn't available right now.")
            current = nil
            isPlaying = false
            return
        }
        configureAudioSession()
        fadeWork?.cancel()

        do {
            let next = try AVAudioPlayer(contentsOf: url)
            next.numberOfLoops = -1        // loop forever
            next.volume = 0
            next.prepareToPlay()
            next.play()

            // Crossfade: fade the new sound up while the old one fades down.
            // Cutting straight from one to the other is an audible click, which
            // is a large part of why switching sounds used to feel cheap.
            let outgoing = player
            next.setVolume(Float(volume), fadeDuration: 0.8)
            player = next
            current = sound
            isPlaying = next.isPlaying

            if let outgoing {
                outgoing.setVolume(0, fadeDuration: 0.6)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { outgoing.stop() }
            }
            updateNowPlaying()
        } catch {
            report("That sound couldn't start. Try another one.")
            current = nil
            isPlaying = false
        }
    }

    func pause() {
        guard let p = player else {
            isPlaying = false
            return
        }
        fadeWork?.cancel()
        p.setVolume(0, fadeDuration: 0.35)
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            p.pause()
            p.volume = Float(self.volume)
            self.endSessionIfPossible()
        }
        fadeWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.38, execute: work)
        isPlaying = false
        updateNowPlaying()
    }

    func resume() {
        fadeWork?.cancel()
        configureAudioSession()
        player?.setVolume(Float(volume), fadeDuration: 0.4)
        player?.play()
        isPlaying = player?.isPlaying ?? false
        updateNowPlaying()
    }

    func stop() {
        fadeWork?.cancel()
        cancelSleepTimer()
        if let p = player {
            p.setVolume(0, fadeDuration: 0.5)
            player = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { p.stop() }
        } else {
            stopInternal()
        }
        current = nil
        isPlaying = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.endSessionIfPossible()
        }
        updateNowPlaying()
    }

    /// Hand the audio session back when nothing is playing, so the user's own
    /// music comes straight back after they stop an ambient sound.
    private func endSessionIfPossible() {
        guard sessionIsLive, bedPlayer == nil else { return }
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        sessionIsLive = false
    }

    private func stopInternal() {
        player?.stop()
        player = nil
    }

    /// Calm, honest failure: a quiet toast, never a crash or a silent no-op.
    private func report(_ message: String) {
        lastError = message
        ToastCenter.shared.show(message, seconds: 2.5)
    }

    // MARK: - Sleep timer
    //
    // The natural way to end a night ritual: sound fades out on its own rather
    // than stopping dead, so falling asleep to it is possible.

    func setSleepTimer(minutes: Int?) {
        cancelSleepTimer()
        guard let minutes, minutes > 0 else { return }
        sleepTimerEndsAt = Date().addingTimeInterval(Double(minutes) * 60)
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.sleepTimerEndsAt = nil
            self.fadeOutAndStop()
        }
        sleepWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + Double(minutes) * 60, execute: work)
    }

    func cancelSleepTimer() {
        sleepWork?.cancel()
        sleepWork = nil
        sleepTimerEndsAt = nil
    }

    private func fadeOutAndStop() {
        guard let p = player else { return }
        p.setVolume(0, fadeDuration: 8.0)
        player = nil
        isPlaying = false
        current = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 8.2) { [weak self] in
            p.stop()
            self?.endSessionIfPossible()
        }
        updateNowPlaying()
    }

    // MARK: - Lock Screen / Control Center
    //
    // Ambient sound is exactly the kind of long-running audio the system expects
    // to be controllable from the Lock Screen; without this the app was invisible
    // there and could only be paused by reopening it.

    private func installRemoteCommands() {
        let commands = MPRemoteCommandCenter.shared()
        commands.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in
                guard let self, self.current != nil else { return }
                self.resume()
            }
            return .success
        }
        commands.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.pause() }
            return .success
        }
        commands.stopCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.stop() }
            return .success
        }
    }

    private func updateNowPlaying() {
        let center = MPNowPlayingInfoCenter.default()
        guard let sound = current else {
            center.nowPlayingInfo = nil
            return
        }
        let lang = LanguageManager.shared.current
        center.nowPlayingInfo = [
            MPMediaItemPropertyTitle: sound.title(for: lang),
            MPMediaItemPropertyArtist: "Krishna Path Daily",
            MPMediaItemPropertyAlbumTitle: sound.subtitle(for: lang),
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
        ]
    }

    // MARK: - Mood sound bed
    //
    // A second, quieter player under the mood art. Independent of the ambient
    // loop: it pauses that while the bed plays and restores it on exit, so the
    // user's own choice is never lost.
    //
    // This was mute for its entire life — the lookup searched the bundle root
    // while the files live in the `Audio/` folder reference.

    private var bedPlayer: AVAudioPlayer?
    private var bedWasPlayingAmbient: AmbientSound?

    func startMoodBed(forMood moodTitle: String) {
        let name = AudioAssets.moodBedName(for: moodTitle)
        guard let url = AudioAssets.url(named: name) else { return }
        stopMoodBed(restoreAmbient: false)
        bedWasPlayingAmbient = (current != nil && isPlaying) ? current : nil
        if bedWasPlayingAmbient != nil { pause() }
        configureAudioSession() // pause() hands the session back; the bed needs it again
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

    /// Gentle completion chime.
    ///
    /// This used to play `sound-bells` — a 30-second *ambience loop* — as if it
    /// were a one-shot chime, so a "ritual complete" moment played eight seconds
    /// of unrelated texture and then got deallocated mid-phrase. It is now a real
    /// authored chime, peak-normalised like every other effect.
    static func playCompletionChime() {
        SoundEffects.completionChime()
    }
}

// MARK: - Floating "now playing" pill, visible app-wide
// Lives in the shell, so a sound started anywhere (ambient list, meditation,
// the night ritual) can always be paused or stopped from anywhere.
struct NowPlayingBar: View {
    /// Optional: tapping the pill body opens the full player (volume + pause).
    var onTap: (() -> Void)? = nil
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
                    if audio.isPlaying { audio.pause() } else { audio.resume() }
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
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .onTapGesture { onTap?() }
            .accessibilityHint(onTap == nil ? "" : "Double-tap for volume and controls")
        }
    }
}
