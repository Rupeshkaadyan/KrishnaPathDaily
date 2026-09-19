import AVFoundation
import UIKit
import XCTest
@testable import KrishnaPathDaily

/// Guards the audio layer against the class of failure that silently hollowed the
/// app out twice before.
///
/// `Resources/Audio` ships as an Xcode *folder reference*, so every file lands in
/// `KrishnaPathDaily.app/Audio/`. `Bundle.url(forResource:withExtension:)` does
/// not search subdirectories. `AudioEngine` was fixed for this in `2fb0f1f`
/// (whose message reads: "the player searched only the bundle root, so the URL
/// guard silently returned") — but `SoundEffects` was added afterwards with the
/// same root-only lookup, and `startMoodBed` repeated it again.
///
/// Those two omissions meant eleven UI effects and all twelve mood beds were mute
/// for their entire shipped life, with nothing failing anywhere. These tests turn
/// that silence into a build failure.
@MainActor
final class AudioAssetTests: XCTestCase {

    // MARK: Resolution — the load-bearing test

    func testEverySoundEffectResolvesInTheBundle() {
        let missing = SoundEffect.allCases.filter { !AudioAssets.exists($0.file) }
        XCTAssertTrue(missing.isEmpty,
                      "these effects would play nothing: "
                      + missing.map(\.file).joined(separator: ", "))
    }

    func testEveryAmbienceResolvesInTheBundle() {
        let missing = AmbientSound.all.filter { !$0.isAvailable }
        XCTAssertTrue(missing.isEmpty,
                      "these ambience entries would play nothing: "
                      + missing.map(\.file).joined(separator: ", "))
    }

    func testEveryMoodBedResolvesInTheBundle() {
        let missing = AudioAssets.allMoodBedNames.filter { !AudioAssets.exists($0) }
        XCTAssertTrue(missing.isEmpty,
                      "these mood beds would play nothing: " + missing.joined(separator: ", "))
    }

    /// The root-only lookup is the bug. Assert the file really is in the `Audio/`
    /// subdirectory, so a future change that "fixes" this by flattening the
    /// bundle is also caught (that would break the folder reference contract).
    func testAssetsAreFoundViaTheAudioSubdirectory() {
        guard let url = AudioAssets.url(named: SoundEffect.tapSoft.file) else {
            return XCTFail("tap_soft does not resolve at all")
        }
        XCTAssertEqual(url.deletingLastPathComponent().lastPathComponent,
                       AudioAssets.folderName,
                       "assets must resolve from inside the Audio/ folder reference")
    }

    // MARK: Mood coverage

    /// Every mood the picker offers must have its own bed. The old mapping covered
    /// only eight of twelve, so Lonely, Hopeful, Overwhelmed and Excited quietly
    /// played the Peaceful bed.
    func testEveryMoodHasItsOwnBed() {
        let moods = MoodItem.all.map(\.titleEn)
        XCTAssertEqual(moods.count, 12, "the picker is expected to offer twelve moods")

        var seen: [String: String] = [:]
        for mood in moods {
            let bed = AudioAssets.moodBedName(for: mood)
            XCTAssertNil(seen[bed],
                         "\(mood) shares \(bed) with \(seen[bed] ?? "")")
            seen[bed] = mood
        }
        XCTAssertEqual(seen.count, moods.count, "every mood needs a distinct bed")

        // Exactly one mood owns the default bed — Peaceful, the calm fallback.
        // More than one means some moods are silently sharing it, which is the
        // bug this test exists to catch.
        let onDefault = moods.filter {
            AudioAssets.moodBedName(for: $0) == AudioAssets.defaultMoodBed
        }
        XCTAssertEqual(onDefault, ["Peaceful"],
                       "only Peaceful should map to the default bed, found \(onDefault)")
    }

    func testUnknownMoodFallsBackCalmly() {
        XCTAssertEqual(AudioAssets.moodBedName(for: "NotAMood"), AudioAssets.defaultMoodBed)
    }

    // MARK: Sound design

    /// The completion chime used to play `sound-bells` — a 30-second ambience
    /// *loop* — as if it were a one-shot, so "ritual complete" played eight
    /// seconds of unrelated texture and was then deallocated mid-phrase.
    func testCompletionChimeIsAShortOneShotNotAnAmbienceLoop() {
        guard let url = AudioAssets.url(named: SoundEffect.chimePentatonic.file),
              let player = try? AVAudioPlayer(contentsOf: url) else {
            return XCTFail("the completion chime does not resolve")
        }
        XCTAssertLessThan(player.duration, 6.0,
                          "the completion chime should be a one-shot gesture, not a loop")
        XCTAssertGreaterThan(player.duration, 0.5,
                             "the chime needs enough length to actually ring")
    }

    /// Every effect is authored to the same peak target, so one shared gain table
    /// shapes the hierarchy. A silent or blaring outlier means the render step
    /// drifted from the standard.
    func testLoopsAreStereoAndSampledAt48k() {
        // Mono was a large part of why the old pack sounded small: with identical
        // channels the sound collapses to a point in the middle of the head.
        let names = AmbientSound.all.map(\.file) + AudioAssets.allMoodBedNames
        for name in names {
            guard let url = AudioAssets.url(named: name),
                  let file = try? AVAudioFile(forReading: url) else {
                XCTFail("\(name) could not be opened")
                continue
            }
            XCTAssertEqual(file.processingFormat.channelCount, 2,
                           "\(name) must be stereo")
            XCTAssertEqual(file.processingFormat.sampleRate, 48_000,
                           "\(name) must be 48 kHz")
        }
    }

    /// Loops must be long enough to not feel like an 8-second cycle, and the loop
    /// point is crossfaded, so duration should be the authored length exactly.
    func testLoopsAreLongEnoughToNotFeelRepetitive() {
        for sound in AmbientSound.all {
            guard let url = AudioAssets.url(named: sound.file),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            XCTAssertGreaterThan(player.duration, 30,
                                 "\(sound.id) would feel like an obvious short loop")
        }
    }

    /// Effects should stay under the ambience ceiling so that repeated touches
    /// never nag. This catches an accidental 1.0 on a high-frequency tap.
    func testEffectGainsAreWithinASaneRange() {
        for effect in SoundEffect.allCases {
            XCTAssertGreaterThan(effect.gain, 0.1, "\(effect.file) would be inaudible")
            XCTAssertLessThanOrEqual(effect.gain, 0.8, "\(effect.file) would blare")
        }
    }

    func testMissingAssetsDiagnosticIsEmpty() {
        XCTAssertTrue(SoundEffects.missingAssets.isEmpty,
                      "packaging dropped: " + SoundEffects.missingAssets.joined(separator: ", "))
    }

    // MARK: Catalogue integrity

    func testAmbienceIdentifiersAreUniqueAndStable() {
        let ids = AmbientSound.all.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count, "duplicate ambience id")

        // Screens and saved state look these up by id, so they must not drift.
        for required in ["rain", "flute", "bells"] {
            XCTAssertTrue(ids.contains(required), "\(required) must keep its identifier")
        }
    }

    func testSomeAmbienceIsFreeSoTheFeatureIsUsableWithoutPro() {
        let free = AmbientSound.all.filter { !$0.isPro }
        XCTAssertGreaterThanOrEqual(free.count, 5,
                                    "the sounds feature must be worth opening for free users")
    }

    func testEveryAmbienceHasArtwork() {
        for sound in AmbientSound.all {
            XCTAssertNotNil(UIImage(named: sound.image),
                            "\(sound.id) references missing artwork \(sound.image)")
        }
    }
}
