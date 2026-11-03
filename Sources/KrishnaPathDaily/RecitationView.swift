import SwiftUI
import AVFoundation

// MARK: - Playing a chapter recitation, only when one really exists
//
// `RecitationAvailability` is the single gate: a chapter is playable only when an
// authentic recording is in the bundle. Nothing here invents a track, and no
// ambient loop is ever re-labelled as a recitation. The bundle ships no
// recordings today, so this screen spends its life on the honest empty state —
// and the moment a licensed `recitation_ch<N>.m4a` lands, the same code plays it.

enum RecitationFailure: LocalizedError {
    case missingRecording(Int)
    case unreadableRecording

    var errorDescription: String? {
        switch self {
        case .missingRecording(let chapter):
            return "No authentic recording of chapter \(chapter) is included yet."
        case .unreadableRecording:
            return "The recording is in the bundle but could not be opened."
        }
    }
}

@MainActor
final class RecitationPlayer: NSObject, ObservableObject {
    static let shared = RecitationPlayer()

    @Published private(set) var chapter: Int?
    @Published private(set) var isPlaying = false
    @Published private(set) var progress: Double = 0
    @Published private(set) var failure: String?

    private var audio: AVAudioPlayer?
    private var ticker: Timer?

    /// Play the chapter, or pause it if it is the one already loaded. Returns the
    /// chapter number on success so the caller can tell refusal from playback.
    @discardableResult
    func toggle(_ chapterNumber: Int) -> Bool {
        if chapter == chapterNumber, let audio {
            if audio.isPlaying {
                audio.pause()
                isPlaying = false
            } else {
                guard audio.play() else { return fail(.unreadableRecording) }
                isPlaying = true
            }
            syncStore()
            return true
        }
        return start(chapterNumber)
    }

    @discardableResult
    func start(_ chapterNumber: Int) -> Bool {
        stop(clearingFailure: false)
        guard let url = RecitationAvailability.url(for: chapterNumber) else {
            return fail(.missingRecording(chapterNumber))
        }
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.prepareToPlay()
            guard player.play() else { return fail(.unreadableRecording) }
            audio = player
            chapter = chapterNumber
            isPlaying = true
            progress = 0
            failure = nil
            startTicker()
            // The store only records a session it can justify; a chapter without
            // audio returns false there too, so the two can never disagree.
            if AppStore.shared.loadRecitationChapter(chapterNumber) {
                AppStore.shared.playRecitation()
            }
            return true
        } catch {
            return fail(.unreadableRecording)
        }
    }

    func pause() {
        audio?.pause()
        isPlaying = false
        syncStore()
    }

    func stop(clearingFailure: Bool = true) {
        ticker?.invalidate()
        ticker = nil
        audio?.stop()
        audio = nil
        chapter = nil
        isPlaying = false
        progress = 0
        if clearingFailure { failure = nil }
        AppStore.shared.stopRecitation()
    }

    private func syncStore() {
        guard AppStore.shared.isRecitationLoaded else { return }
        if isPlaying {
            AppStore.shared.playRecitation()
        } else {
            AppStore.shared.pauseRecitation()
        }
    }

    @discardableResult
    private func fail(_ error: RecitationFailure) -> Bool {
        stop(clearingFailure: false)
        failure = error.errorDescription
        return false
    }

    private func startTicker() {
        ticker?.invalidate()
        ticker = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func tick() {
        guard let audio else { return }
        let duration = audio.duration
        progress = duration > 0 ? min(max(audio.currentTime / duration, 0), 1) : 0
        // Reaching the end is not a pause: clear the session so the row goes back
        // to "play" rather than looking mid-recitation forever.
        if !audio.isPlaying && (duration <= 0 || audio.currentTime >= duration - 0.15) {
            stop()
        }
    }
}

struct RecitationView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var player = RecitationPlayer.shared
    @ObservedObject private var lang = LanguageManager.shared
    private var isHi: Bool { lang.current == .hindi }

    private var chapters: [RecitationChapter] { RecitationAvailability.chapters() }
    private var anyAvailable: Bool { RecitationAvailability.anyAvailable }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                intro
                if !anyAvailable { gate }
                chapterList
                if let failure = player.failure {
                    Text(failure)
                        .font(.system(size: 12))
                        .foregroundColor(.adaptiveSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("recitation-failure")
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 40)
        }
        .background(Color.adaptiveBackground.ignoresSafeArea())
        .navigationTitle(isHi ? "अध्याय पाठ" : "Chapter recitation")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { player.stop() }
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(isHi ? "श्रवण" : "LISTENING")
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.4)
                .foregroundColor(.adaptiveGold)
            Text(isHi ? "अध्याय पाठ" : "Hear a chapter, start to finish")
                .font(.custom("Georgia", size: 22).bold())
                .foregroundColor(.adaptiveText)
                .fixedSize(horizontal: false, vertical: true)
            Text(isHi
                 ? "केवल प्रामाणिक, लाइसेंस प्राप्त पाठ। जहाँ रिकॉर्डिंग नहीं है, वहाँ कुछ नहीं बजता।"
                 : "Only authentic, licensed recitation. Where a chapter has no recording, nothing plays.")
                .font(.system(size: 13))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var gate: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "waveform.slash")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.adaptiveGold)
                Text(isHi ? "अभी कोई रिकॉर्डिंग नहीं" : "No recordings yet")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.adaptiveText)
            }
            Text(isHi
                 ? "इस ऐप में अभी किसी अध्याय का पाठ शामिल नहीं है। हम परिवेशी (ambient) ध्वनि को पाठ बनाकर नहीं दिखाते — रिकॉर्डिंग मिलने पर यही सूची चलने लगेगी।"
                 : "No chapter has been licensed into the app yet. Ambient audio is never passed off as recitation — when a recording is added, this list starts playing it.")
                .font(.system(size: 12))
                .foregroundColor(.adaptiveSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.adaptiveCard))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
        .accessibilityIdentifier("recitation-gate")
    }

    private var chapterList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(isHi ? "अध्याय १–१८" : "Chapters 1–18")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.adaptiveGold)
            VStack(spacing: 8) {
                ForEach(chapters) { chapter in
                    chapterRow(chapter)
                }
            }
        }
    }

    private func chapterRow(_ chapter: RecitationChapter) -> some View {
        let isCurrent = player.chapter == chapter.number
        let playable = chapter.hasAudio
        return Button {
            guard playable else { return }
            Haptics.tap()
            player.toggle(chapter.number)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 12) {
                    Text("\(chapter.number)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(playable ? .adaptiveGold : .adaptiveSecondary)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Color.adaptiveGold.opacity(playable ? 0.13 : 0.06)))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(isHi ? chapter.nameHi : chapter.nameEn)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.adaptiveText)
                            .lineLimit(1)
                        Text(isHi ? "\(chapter.verseCount) श्लोक" : "\(chapter.verseCount) verses")
                            .font(.system(size: 11))
                            .foregroundColor(.adaptiveSecondary)
                    }
                    Spacer(minLength: 0)
                    if playable {
                        Image(systemName: isCurrent && player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.adaptiveGold)
                    } else {
                        Text(isHi ? "उपलब्ध नहीं" : "Not yet")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.adaptiveSecondary)
                    }
                }
                if isCurrent, let progress = Optional(player.progress) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.adaptiveHairline)
                            Capsule().fill(Color.adaptiveGold)
                                .frame(width: max(2, geo.size.width * progress))
                        }
                    }
                    .frame(height: 3)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.adaptiveCard))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.adaptiveHairline, lineWidth: 1))
            .opacity(playable ? 1 : 0.72)
        }
        .buttonStyle(SmoothPressStyle())
        .disabled(!playable)
        .accessibilityIdentifier("recitation-chapter-\(chapter.number)")
    }
}
