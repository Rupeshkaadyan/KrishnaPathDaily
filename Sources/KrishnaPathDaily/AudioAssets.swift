import Foundation

// MARK: - Audio asset resolution — ONE place, so the bug can't come back
//
// `Resources/Audio` ships as an Xcode *folder reference* (a blue folder), so the
// files land inside `KrishnaPathDaily.app/Audio/` — NOT at the bundle root.
// `Bundle.url(forResource:withExtension:)` does not search subdirectories, so a
// root-only lookup returns nil and any `guard let` around it fails *silently*.
//
// That exact mistake shipped twice. Ambient audio was mute until `2fb0f1f` fixed
// `AudioEngine` — its own commit message reads: "files ship in an Audio folder
// reference but the player searched only the bundle root, so the URL guard
// silently returned." Then `SoundEffects` (added later) repeated it, leaving
// every tap, mood select and milestone silent, and `startMoodBed` repeated it
// again, leaving all twelve mood beds mute.
//
// Every audio call site now goes through `url(named:)`, and `AudioAssetTests`
// asserts each declared sound resolves — so this failure mode breaks the build
// instead of quietly hollowing out the app.

enum AudioAssets {
    /// The folder reference's name inside the app bundle.
    static let folderName = "Audio"

    /// Extensions we ship, in preference order. `.m4a` (AAC) is the mastered
    /// format; `.caf` is reserved for future lossless beds; `.mp3` is legacy.
    static let extensions = ["m4a", "caf", "mp3"]

    /// Resolve a bundled sound by resource name (no extension).
    ///
    /// Searches the `Audio/` folder reference first, then the bundle root so
    /// builds configured without the folder reference keep working.
    static func url(named name: String) -> URL? {
        for ext in extensions {
            if let url = Bundle.main.url(forResource: name,
                                        withExtension: ext,
                                        subdirectory: folderName) {
                return url
            }
        }
        for ext in extensions {
            if let url = Bundle.main.url(forResource: name, withExtension: ext) {
                return url
            }
        }
        return nil
    }

    /// True when the asset is present. Used by tests, and by the Sounds screen to
    /// mark a sound unavailable rather than appearing broken.
    static func exists(_ name: String) -> Bool { url(named: name) != nil }

    // MARK: Mood sound beds
    // The mapping lives here rather than inside the player so tests can verify
    // that every mood the picker offers has a real bed behind it.

    static let defaultMoodBed = "bed_peaceful"

    /// All twelve moods in `MoodItem.all` get their own bed. The previous mapping
    /// covered only eight, so Lonely, Hopeful, Overwhelmed and Excited quietly
    /// played the Peaceful bed instead.
    private static let moodBeds: [String: String] = [
        "Sad": "bed_sad",
        "Angry": "bed_angry",
        "Worried": "bed_worried",
        "Tired": "bed_tired",
        "Lost": "bed_lost",
        "Peaceful": "bed_peaceful",
        "Grateful": "bed_grateful",
        "Focus": "bed_focus",
        "Lonely": "bed_lonely",
        "Hopeful": "bed_hopeful",
        "Overwhelmed": "bed_overwhelmed",
        "Excited": "bed_excited",
    ]

    static func moodBedName(for mood: String) -> String {
        moodBeds[mood] ?? defaultMoodBed
    }

    /// Every mood bed resource name, de-duplicated — the contract tests assert on this.
    static var allMoodBedNames: [String] {
        Array(Set(moodBeds.values)).sorted()
    }
}
