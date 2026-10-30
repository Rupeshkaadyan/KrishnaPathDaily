# APPLE POLICY AUDIT — the App Store declarative surface

Audited: 2026-10-07, against commit `ef36437` plus this change.
Method: grep sweep of `Sources/`, `project.yml`, the generated `.xcodeproj`, and
the **built product**. Every claim below is verified from code or the bundle,
not from memory. Ongoing enforcement: `Tools/check_privacy.sh`, wired into the
`content-gates` CI job.

## Verdict

| Question | Answer | Evidence |
|---|---|---|
| Privacy manifest present? | YES — `Support/PrivacyInfo.xcprivacy`, embedded by all three shipped bundles | built product: manifest sits inside `KrishnaPathDaily.app`, `KrishnaPathWidgets.appex` **and** `KrishnaPathWatch.app` |
| Required-reason APIs used? | UserDefaults only → reason **CA92.1** (reads/writes the app's own defaults) | grep sweep of Sources/: no file-timestamp, system-boot-time, disk-space or active-keyboard-mode APIs |
| Tracking? | NO → `NSPrivacyTracking = false` | zero hits for `ATTrackingManager`, `AppTrackingTransparency`, `SKAdNetwork`, advertising code; no ATT usage string exists (none needed) |
| Data collected? | NONE → `NSPrivacyCollectedDataTypes = []`; App Store privacy label = **Data Not Collected** | zero `URLSession`/`https`/WebSocket code (the one `URLComponents` use parses local `kpd://` deep links in DeepLink.swift); `packages: {}` — zero third-party SDKs |
| Encryption / export compliance? | No non-exempt encryption → `ITSAppUsesNonExemptEncryption = false` in `Support/Info.plist` | no networking, no custom crypto — only Apple's built-in (exempt) TLS when the OS provides it |

## What ships

1. **`Support/PrivacyInfo.xcprivacy`** — declares
   `NSPrivacyAccessedAPICategoryUserDefaults = [CA92.1]`,
   `NSPrivacyTracking = false`, `NSPrivacyCollectedDataTypes = []`,
   `NSPrivacyTrackingDomains = []`.
   The app reads and writes its own `UserDefaults` (profile, streak, settings,
   journal-lock preference) in nine files: AppLanguage, SharedDefaults,
   AppShortcuts, Notifications, Store, Theme, AppStore, ContentView, AudioEngine.
2. **`project.yml` wiring** — the manifest is a listed resource of the app,
   widget and watch targets. Each bundle that uses a required-reason API must
   carry its own copy; App Store Connect validates per bundle. Verified in the
   built product, not just in the project file.
3. **`ITSAppUsesNonExemptEncryption: false`** — in the app target's
   `info.properties`, generated into `Support/Info.plist`. Settles App Store
   Connect's encryption question for every upload instead of re-asking it.
4. **`Tools/check_privacy.sh`** — CI gate (content-gates job) that fails when
   the manifest, its three-target wiring, the encryption key, or the generated
   project's embedding drifts. The script itself is the regression test for
   this audit.

## Usage-description strings (all six present, in project.yml → Info.plist)

| String | Used by | Active? |
|---|---|---|
| `NSMotionUsageDescription` | `ParallaxMotion` — gentle wallpaper parallax | yes |
| `NSPhotoLibraryAddUsageDescription` | `WallpaperMaker` — saves verse wallpapers (add-only) | yes |
| `NSFaceIDUsageDescription` | `JournalLock` — optional Face ID/passcode lock | yes (opt-in setting) |
| `NSHealthShareUsageDescription` | `HealthKitManager` — Mindful Minutes, save-only | **inert**: `HEALTHKIT_ENABLED` off, entitlement commented out; string ships in advance of the capability |
| `NSHealthUpdateUsageDescription` | same as above | same |
| `NSAlarmKitUsageDescription` | `GitaAlarmManager` — optional Morning Gita wake alarm that opens the day's verse | yes (opt-in setting, off until switched on) |

## Permission sweep (what was checked and found absent)

- **Camera, microphone, location, contacts, Bluetooth, calendar, NFC**:
  no `AVCaptureDevice`, no `AVAudioRecorder`, no `CLLocationManager`, no
  `CNContactStore`, no `CBCentralManager` — and no usage strings for them, which
  is correct: a string without the API is dead weight, an API without the string
  is a crash.
- **Photos**: add-only via `PHPhotoLibrary` in WallpaperMaker; string present.
- **Health**: `HKHealthStore` exists but is compiled out behind
  `HEALTHKIT_ENABLED` (see HEALTHKIT.md); save-only by design when enabled —
  nothing is ever read back.
- **Alarms**: `AlarmManager` (AlarmKit) is touched only when the user switches the
  Morning Gita alarm on. Alarm access is its own system authorisation, not a
  notification permission: the card requests it in place, reports a denial on the
  same card, and offers a button into iPhone Settings. Nothing schedules an alarm
  on a device where that authorisation was refused.
- **App Group**: `PracticeSnapshotStore.isEnabled` is false without the
  capability; widgets degrade honestly rather than reading shared defaults.
- **Microphone note**: `AVAudioSession` is used for *playback* only
  (`.playback`/`.ambient` categories) — playback never triggers the mic prompt.

## Still done by hand at submission (not code)

- App Store Connect → App Privacy: answer **"Data Not Collected"** (the code
  guarantees it; the console still needs the selection).
- Privacy policy URL: publish `PRIVACY_POLICY.md` somewhere linkable.
- Age rating questionnaire and export-compliance **document** on first upload —
  the `ITSAppUsesNonExemptEncryption` key makes the binary-side answer automatic.
