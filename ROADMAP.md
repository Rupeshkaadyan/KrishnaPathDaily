# Krishna Path Daily — Roadmap

**Status legend:** ☐ todo · 🔄 partial · ✅ done · ✖ dropped

Facts live in `RELEASE_FACTS.md`, which is derived from the shipped code. Anything
here that contradicts it is a bug in this file.

---

## v1 — Core product ✅ shipped

| # | Item | Status | Notes |
|---|------|--------|-------|
| 1 | 80+ real Gita verses across 12 mood pools, zero repeats | ✅ | Sanskrit + Hindi + English, real chapter/verse refs |
| 2 | Free daily-verse widget (WidgetKit) | ✅ | Small / medium / large + Lock Screen accessory styles |
| 3 | Onboarding with a notification-permission moment | ✅ | Ties to the Settings reminder toggle |
| 4 | Paywall + StoreKit 2 | ✅ | Free forever: scripture, moods, journal, library. Paid: ambience, narration, history |
| 5 | Ambient audio + verse narration | ✅ | Re-authored in v4 — see the audio section below |
| 6 | Accessibility pass (Dynamic Type, VoiceOver, Reduce Motion) | ✅ | Ongoing; revisited each wave |

**Dropped from v1 (decided):** Krishna AI chat as a hosted feature — per-query API
cost with no backend in v1. Partially addressed on-device in v4 (see below).

---

## v2 — Depth + retention

| # | Item | Status | Notes |
|---|------|--------|-------|
| 1 | Journal — reflections + mood history | ✅ | Shipped, with a coalesced writer and complete file protection |
| 2 | Full Gita library | ✅ | 701 verses, 18 chapters |
| 3 | Narration audio | ✅ | `NarrationEngine`, Pro-gated, prefers installed premium voices |
| 4 | Hindi UI localisation | 🔄 | ~70 keys translated (navigation, verse screens, sounds, settings, rituals). Body copy in secondary screens is still English-only |
| 5 | Paid widget themes | ☐ | Themes exist in code; not yet gated as a Pro unlock |
| 6 | Krishna AI chat | ✖ | Deliberately not a hosted chat. The Guide is verse-grounded and on-device |
| 7 | iCloud sync (opt-in) | ☐ | CloudKit, journal only. Needs an app group + CloudKit container |

---

## v3 — Reach + growth

| # | Item | Status | Notes |
|---|------|--------|-------|
| 1 | Android version | ☐ | Kotlin/Compose, same design language |
| 2 | Apple Watch app + complication | ✅ | watchOS target ships |
| 3 | iPad layout | ✅ | `NavigationSplitView` sidebar; phone keeps the tab bar |
| 4 | Streaks + mood insights | ✅ | Milestones, weekly report, monthly insight, Sankalpa |
| 5 | Share cards | ✅ | `VerseShareCard` + wallpaper maker |
| 6 | Meditation timer with ambient sound | ✅ | Krishna Breathing, 3–30 min, Live Activity on the Lock Screen |

---

## v4 — Sound & Polish (this wave)

The trigger was a straightforward complaint: the sound felt cheap. Investigating it
turned up three features that had been **silently dead since they shipped**, plus a
library that measured badly.

### Correctness first

| # | Item | Status | Notes |
|---|------|--------|-------|
| 1 | Fix the `Audio/` folder-reference lookup in `SoundEffects` | ✅ | 11 call sites — every tap, mood select, save and milestone — had never made a sound. `guard … else { return }` swallowed it |
| 2 | Fix the same bug in `startMoodBed` | ✅ | All 12 mood beds were mute |
| 3 | Fix the mood-bed mapping | ✅ | Only 8 of 12 moods were mapped; Lonely, Hopeful, Overwhelmed and Excited silently played the Peaceful bed |
| 4 | Observers for `kpd.resumeAmbient` | ✅ | Narration posted it, nothing listened, so ambient never resumed |
| 5 | Replace the completion "chime" | ✅ | It played a 30-second ambience *loop* as a one-shot and was deallocated mid-phrase |
| 6 | Regression tests | ✅ | `AudioAssetTests` asserts every declared asset resolves — this failure now breaks the build |

### The library, re-authored

| # | Item | Status | Notes |
|---|------|--------|-------|
| 7 | Reproducible generator | ✅ | `Tools/Audio/generate_audio.py` authors all 57 assets from mathematical primitives — licence-clean by construction |
| 8 | Real mastering | ✅ | Stereo 48 kHz everywhere; −20/−26 LUFS for loops, −3 dBTP for effects, −1.5 dBTP ceiling |
| 9 | Genuinely seamless loops | ✅ | Equal-power crossfade of the post-loop material over the head; duration asserted exactly |
| 10 | More sounds | ✅ | 19 ambiences, 12 beds, 26 effects (was 8 mono mp3s + 14 beds-worth of mixed files) |
| 11 | CI gate | ✅ | `Tools/check_audio.sh` — levels, asset presence, and the bundle contract |

**Before:** mono throughout, 7.5–45 kbps, loudness spanning −8.4 to −48.5 LUFS.
**After:** stereo 48 kHz, 112–128 kbps, a 7.5 dB spread with every effect peak-matched.

### Polish

| # | Item | Status | Notes |
|---|------|--------|-------|
| 12 | Crossfades everywhere | ✅ | Switching sounds no longer clicks; pause and stop fade |
| 13 | Sleep timer | ✅ | 8-second fade-out, so falling asleep to it is possible |
| 14 | Lock Screen / Control Center audio | ✅ | Now Playing info + remote play/pause/stop |
| 15 | Core Haptics vocabulary | ✅ | 9 named feels replacing ~70 flat `.light` taps; graceful fallback |
| 16 | Effects volume + haptics toggles | ✅ | Two new Settings controls |
| 17 | iOS 18 deployment target | ✅ | Was 16.1 while building against the iOS 27 SDK |
| 18 | Modern `Tab` API | ✅ | Replaces `.tabItem`; one description per destination |
| 19 | Localised iPad sidebar | ✅ | Section headers and three rows were hardcoded English |
| 20 | Widget Tinted / Clear modes | ✅ | iOS 18 rendering modes were unhandled — widgets looked broken in them |
| 21 | Control Center controls | ✅ | Breathe and Today's Verse, iOS 18 |
| 22 | Apple Health (save-only) | ✅ | Completing a practice writes Mindful Minutes; nothing is read back |
| 23 | Zero build warnings | ✅ | Including 13 `onChange` deprecations |

### Honesty

| # | Item | Status | Notes |
|---|------|--------|-------|
| 24 | Replace "Satsang Community" | ✅ | It was three posts attributed to invented people with no backend — fabricated social proof and a review risk. Now `ReflectionsView`, built only from the user's own journal, gratitude and saved verses |
| 25 | Remove `NSSpeechRecognitionUsageDescription: Not used.` | ✅ | A review smell for a permission the app never uses |
| 26 | Correct overstated docs | ✅ | "Guided meditations shipped" and "Hindi full UI" were both untrue |

---

## Next

| # | Item | Why it matters |
|---|------|----------------|
| 1 | Finish Hindi | The single biggest untapped win for this app's actual market. Needs a `Localizable.xcstrings` migration and translation of all body copy |
| 2 | Artwork for the new sounds | Singing Bowls, Veena and Himalayan Wind currently borrow existing artwork |
| 3 | Swift Charts | Progress and insights still use hand-rolled bars |
| 4 | TipKit | Replace the bespoke `coachMoodTipSeen` flag with real, discoverable tips |
| 5 | On-device semantic verse search | `NaturalLanguage` over the 701-verse library so "how I feel" finds fitting verses — no backend, no API cost |
| 6 | App group + iCloud sync | Also unlocks a shared channel between app and widget |
| 7 | App Store submission | Needs the HealthKit capability enabled on the App ID to match the entitlement |

---

## Design decisions

**Palette** (adaptive — these are the light-mode values; dark mode is a separate
warm-navy set in `Theme.swift`):

| Token | Light | Dark |
|---|---|---|
| Background | `#F2ECDD` deep cream | `#101218` |
| Card | `#FAF4E6` warm parchment | `#1E2028` |
| Text | warm charcoal | `#EBE5D7` |
| Secondary | `#6B6154` | `#A8A094` |
| Gold | `#9E7329` (AA on cream) | `#E0B86E` |
| Hairline | warm tint @ 55% | white @ 10% |

**Theme:** Auto (follow the system) / Day / Night, chosen by the user. Earlier
revisions forced light mode; that decision is superseded.

**Type:** Georgia serif for headings and verse; SF Pro for body.

**Audio:** every asset is authored by `Tools/Audio/generate_audio.py` to one
standard. Never hand-place an audio file in `Resources/Audio` — add it to the
catalogue in the script so it gets mastered and covered by the gate.

**Navigation:** the More menu is the single directory. Anything not on a tab must
be reachable from there.

**Non-negotiables:**
- Never paywall scripture. The wellness layer is the product.
- No ads, ever. They break the calm.
- No networking in the core app. Privacy claims must stay literally true.
