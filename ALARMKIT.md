# ALARMKIT.md — the Gita Sunrise Alarm (spec + build status)
Source of the wave: *Rise in Grace: Bible Alarm* (Fireflow / thesunrise.org) researched via its App
Store listing, plus the verse-layer model of the leading Gita apps. Facts about the platform below
come from Apple's WWDC25-230 session, the AlarmKit reference pages and Apple dev forums — verified
November 2026. When this ships, anything contradicting `RELEASE_FACTS.md` is a bug in this file.

## Status (November 2026)

Built: the free Morning Gita alarm (`GitaAlarmManager`) is a real AlarmKit alarm whose button opens
the day's verse. Pro adds further alarms, each scheduled as its own AlarmKit alarm with its own id
(`GitaAlarmScheduler`); the app-side model mirrors the platform instead of inventing state, and a
denied permission is reported as "reminders, not an alarm" rather than as an alarm that will ring.
`AppStore.alarmPlatformState(isDenied:)` is the one place that decision is made, and it is tested.

Manual, still required on a device build: add the `com.apple.developer.alarmkit` entitlement and
`NSAlarmKitUsageDescription` (an empty string blocks scheduling entirely), then walk
`Docs/ALARMKIT_DEVICE_CHECKLIST.md` — the exact procedure, with pass criteria and a record table
to paste into the commit. No code change can grant either of these.

**Device verification: NOT RUN.** `AlarmVerification.isDeviceVerified` is `false`, the alarm
screen says the ring is unproven, and `Tools/check_alarm_kit.py` fails the build if this status,
the usage string, the entitlement file and the code's claim ever disagree. The opt-in entitlement
file is `Support/AlarmKit.entitlements`, deliberately not wired for signing yet.

Not built: the pre-rendered wake track (narrator over a bed, soft-start envelope inside the file).
Until `Tools/Audio/generate_audio.py` produces it, the alarm rings the system tone.

---
## The feature

Wake up to scripture. A real alarm — through Silent mode and Focus, on the Lock Screen — that plays
a pre-rendered verse-over-music track, then hands the morning to the app's verse card.

| # | Piece | Free / Pro |
|---|-------|-----------|
| 1 | One daily alarm | Free |
| 2 | Unlimited alarms + weekly recurrence | Pro |
| 3 | Wake-track choice (verse + music bed + voice) | Pro; the verse text itself is never gated |

Non-negotiables carried over: no networking, no ads, never paywall scripture. The alarm is the
wellness layer.

---
## What AlarmKit gives us (verified)

Scheduling
- `AlarmManager.shared.schedule(id:configuration:)`, config `AlarmManager.AlarmConfiguration<Metadata>`.
- Daily wake = `Alarm.Schedule.relative(time: .init(hour:minute:), repeats: .weekly([...]))`
  (wall-clock, timezone-aware). One-shot = `repeats: .never`. Absolute = `.fixed(Date)`.
- Presentation: `AlarmPresentation.Alert(title:stopButton:secondaryButton:secondaryButtonBehavior:)`.
  Secondary behavior `.countdown` = snooze (re-rings after `postAlert` seconds); `.custom` = runs an
  App Intent (set `openAppWhenRun = true` on "Open the app"); or nil.

Authorization
- `NSAlarmKitUsageDescription` in Info.plist is mandatory — missing/empty blocks scheduling entirely.
- Separate permission from notifications: `AlarmManager.shared.requestAuthorization()`, observe
  `authorizationUpdates`. If denied: no alarms, and Settings must say so plainly, never scold.

Audio
- One alarm tone, played by the system: `AlertSound.named("Track")` resolves **only** from the app
  bundle or `Library/Sounds`. No live narration at fire time, no multi-stream playback.

UI on wake
- The system draws the alert from our `AlarmPresentation`: short title, app name, tint color, stop +
  secondary buttons. Compact banner when unlocked; large presentation on the Lock Screen, StandBy and
  a paired Apple Watch. There is **no full-screen custom view API**.

Lifecycle
- Stop / snooze taps are handled automatically by `AlarmManager`; `stop(id:)` for programmatic stop.
  One-shot alarms are deleted on stop; repeating ones reschedule themselves.
- App code does not run at fire time (Apple forums #847732). Only button App Intents run, and only
  after first unlock.

---
## Design consequences

1. The whole wake experience is a **pre-rendered file**: the narrator reading the chosen shloka over
   a music bed, with the "begins softly and grows" feel baked in by `Tools/Audio/generate_audio.py`
   as an internal gain envelope. AlarmKit has no ramp API, and loudness follows the ringer volume.
2. The verse moment lives after the ring: Stop (or the "Open" custom intent) leads to the app's
   wake card — Sanskrit + Hindi + English over the sunrise wallpaper, `Theme.swift` palette — with
   the Gita Library, saved verses and journal one tap away.
3. No-repeat rotation: the scheduled alarm must never showcase the verse the app already showed that
   day; rotation state lives in the App Group and is reconciled on every app open from
   `AlarmManager.alarms` / `alarmUpdates` (the only source of truth about what is still scheduled).
4. Learned from Rise in Grace's reviews: no ghost alarms after deletion, repeated alarms must not
   re-ring the same verse, and dismissal must actually dismiss.

---
## Gating

- `StoreKit 2` Pro already exists. Gate **quantity and taste** (alarm count, recurrence, track
  choice), never the verse text — including on the wake card.

---
## Asset pipeline

- `Tools/Audio/generate_audio.py` authors the wake tracks at the same standard as everything else:
  stereo 48 kHz, measured LUFS, −1.5 dBTP ceiling, asserted durations, `check_audio.sh` gate.
- A wake track = narration + gentle bed + soft-start envelope, mixed down to a single file.
  Curated pairings, manageable bundle size; exact per-file specs land in `RELEASE_FACTS.md`.

---
## Entitlements & Info.plist

- App ID gains `com.apple.developer.alarmkit` (mirror the APPLE_POLICY_AUDIT.md procedure for
  HealthKit).
- Info.plist gains `NSAlarmKitUsageDescription` with an honest string.
- Countdown snooze needs the Live Activity entitlement + widget `ActivityConfiguration` for
  `AlarmAttributes<Metadata>`; v1 ships scheduled alarms first, snooze second, to keep the first
  build small.

---
## Testing (AlarmKit does not fire in the Simulator)

- Flows must never expect a real alarm; gate any AlarmKit expectation behind a device check.
- Physical-device checklist: authorization grant → schedule → fires with our sound + Open intent →
  snooze behaves → stop dismisses → app deleted leaves no ghost alarm → repeating alarm rings a
  different verse than the daily pool showed.
- Verify `AlertSound.named` on device at each iOS point release (iOS 26.0 had custom-sound
  fallback-to-beep reports).

---
## Open questions to verify on first device build

- Any duration cap on the alarm sound (community rumor: ~30 s) and accepted container (CAF vs M4A).
- Behavior after force-quit from the app switcher.

---
## Sources

- WWDC25 session 230, "Wake up to the AlarmKit API": https://developer.apple.com/videos/play/wwdc2025/230/
- Sample article: https://developer.apple.com/documentation/alarmkit/scheduling-an-alarm-with-alarmkit
- `AlarmManager` / `AlarmConfiguration` / `stop(id:)` reference pages; `AlertSound.named(_:)` docs
  (bundle or Library/Sounds constraint)
- Apple forums thread 847732 (no background code at fire time); AlarmKit entitlement/simulator
  reports (flutter_alarmkit issue #3)
- Feature research: App Store listing id6791267235 (Rise in Grace); JKYog's Gita apps for the
  word-by-word verse-layer model
