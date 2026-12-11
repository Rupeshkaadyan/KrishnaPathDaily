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
| 6 | Accessibility pass (Dynamic Type, VoiceOver, Reduce Motion) | ✅ | Ongoing; revisited each wave. Now 678 call sites scale (589 `scaledFont` + 89 Georgia `scaledCustomFont`, HTML/serif voice included); remaining 36 fixed sizes are all deliberate and itemised in `Docs/ACCESSIBILITY.md`; icon-only VoiceOver allowlist is empty; `Tools/check_a11y.py` and `Tools/check_strings.sh` gate both |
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
## v5 — Hindi, Depth & iOS 26 (this wave)
The trigger was three reports: no Hindi in the Wisdom Jar, a card that looked flat,
and a widget whose text never changed after a day. Two of those turned out to be
real defects rather than missing features.
### The Wisdom Jar × Hindi
| # | Item | Status | Notes |
|---|------|--------|-------|
| 1 | Why there was no Hindi | ✅ | Two causes. The card's own text was simply switched off by the app language. The scripture block was the real defect: it renders a `GitaLibraryVerse`, and that type has no Hindi field at all |
| 2 | Reuse what already existed | ✅ | 14 of the 20 Jar verses already had Hindi sitting in the daily pool, unreachable. `GitaHindi` derives its table from the pool rather than duplicating it |
| 3 | Author the gap | ✅ | 6 verses the pool never covered (2.20, 3.19, 3.35, 6.40, 16.2, 17.16) |
| 4 | Show both, never either | ✅ | Hindi sits under the English in the card and in the Gita Library, so meaning is never missing whatever the app language is |
| 5 | Library search | ✅ | Hindi is now searchable, so a Hindi speaker can find a verse by the words they actually know |
| 6 | Fix a false claim in the code | ✅ | `GitaLibraryViews` labelled a Latin transliteration as "हिन्दी" on share cards. The comment claiming no licensed Hindi existed is corrected: this is our own wording, on the same footing as the English edition |
### The Wisdom Jar × depth
| # | Item | Status | Notes |
|---|------|--------|-------|
| 7 | `PhysicalCard` treatment | ✅ | Extruded edge, rim light, tilt-tracked specular sheen — the card reads as an object, not a panel |
| 8 | A real deck | ✅ | 3 staggered cards behind the top one, each moving a little more with the hand |
| 9 | One tilt value | ✅ | Device motion blended with drag, routed through a single `cardTilt` — so Reduce Motion turns every depth effect off at once |
### Widgets that don't go stale
| # | Item | Status | Notes |
|---|------|--------|-------|
| 10 | The stale-text bug | ✅ | `getTimeline` built **one** entry and used `policy: .after(midnight)`. `.after` is a request WidgetKit can ignore, so yesterday's verse could sit there for days |
| 11 | Pre-built week | ✅ | 7 dated entries + `policy: .atEnd`. Rollover is now deterministic and independent of refresh budget |
| 12 | Your Practice widget | ✅ | Streak ring + time invested. Never a scold for a missed day |
| 13 | Today's Small Step widget | ✅ | Works with no App Group at all — pure date + bundled content |
| 14 | Progress control | ✅ | Third Control Center control |
### Retention, built from research
Published work on this category is blunt: streak mechanics *backfire* on a wellness
app. Headspace found users who missed a single day often quit outright rather than
restart, because "don't break your streak" is the opposite of calm. So:
| # | Item | Status | Notes |
|---|------|--------|-------|
| 15 | Lifetime narrative | ✅ | "You have spent 4h 12m sitting with your own mind. You have shown up on 62 days." Leads the Progress screen; the streak is demoted to one tile |
| 16 | Record real duration | ✅ | Previously no duration was stored anywhere — only session counts. Minutes now come from the session's own measured length |
| 17 | Distinct days practised | ✅ | `practiceDays` is a list of day keys, so "was today counted?" is answerable and a practice calendar is possible later |
| 18 | Re-entry flow | ✅ | 7/14/30 days of genuine absence, scheduled forward from the last practice so they can only fire after a real gap. Never day 1 |
| 19 | No-shame copy | ✅ | Never mentions the streak, a missed number, or anything owed |
| 20 | App Group (opt-in) | ✅ | Same flag-gated pattern as HealthKit, so it can never block a build. Without it the widgets show a start-here state, never a fake zero. See APPGROUP.md |
### iOS 26
| # | Item | Status | Notes |
|---|------|--------|-------|
| 21 | Deployment target 26.0 | ✅ | Was 18.0. **Drops iOS 18/25 devices** — this is the lever to reverse if that matters |
| 22 | Liquid Glass | ✅ | The 9 surfaces the app painted itself now use real glass instead of `.ultraThinMaterial`, which read as a grey scrim beside it |
| 23 | Modern Live Activity API | ✅ | The `contentState:` family was deprecated in 16.2; now uses `ActivityContent` with `staleDate` set to the session end |
| 24 | Remove dead availability gates | ✅ | Five `@available(iOS 18.0, *)` checks that the new target made noise |
| 25 | Morning Gita wake alarm | ✅ | An AlarmKit alarm whose own button opens the day's verse. Its authorisation is separate from reminders, so the reminder card's silence never implies a broken alarm. Ringing is device-only, so it cannot be simulator-verified |

### Studied, not copied (Oct 2026)

The wake alarm took its shape from two other apps in this category. Deliberately left
out: their recorded verse video (authored content, not scripture), their translations
and commentary, and their visual design. The guided-study half needs no new surface —
`DailyVerseView` already walks shloka → meaning → why it matters → one small step, with
the 701-verse library and the lessons behind it.

---
## v6 — Wake Up to Scripture (in progress — screens shipped, assets pending)
Borrowed by request from two real apps: *Rise in Grace: Bible Alarm* (the alarm experience) and the
leading Gita apps (the verse layers). The full alarm design — AlarmKit facts, entitlements, the
pre-rendered wake track, the Pro gating line and the on-device checklist — lives in **ALARMKIT.md**;
the verse-gloss seed data and its fixed format live in `Docs/Reference/word-by-word-starter.json`.
| # | Item | Status | Notes |
|---|------|--------|-------|
| 1 | Gita Sunrise Alarm (AlarmKit) | ◐ | The free Morning Gita alarm is a real AlarmKit alarm whose own button opens the day's verse; Pro adds further alarms, each scheduled as its own system alarm (`GitaAlarmScheduler`), and a denied permission is shown as reminder-fallback, never as an alarm. Still missing: the pre-rendered wake track, and the entitlement + `NSAlarmKitUsageDescription` remain manual device steps (ALARMKIT.md) |
| 2 | Word-by-word Sanskrit glosses | ✅ | Devanagari + IAST + our own Hindi and English meaning, no licensed commentary text. **All 80 mood-pool verses are glossed**, and chapters 1-9 read end to end (395 verses total: all 47 of chapter 1, 72 of chapter 2, 43 of chapter 3, 42 of chapter 4, 29 of chapter 5, 47 of chapter 6, 30 of chapter 7, 28 of chapter 8 and 34 of chapter 9, plus the 23 mood-pool verses drawn from chapters 10-18) and every entry is `shlokaVerified`: its chunks rebuild the shloka exactly, enforced by a test over the whole set. Devanagari and sandhi grouping are generated from `GitaLibrary.swift` by `Tools/gloss_build.py`; only the two meanings are authored, in `Tools/gloss/pool.tsv`. `WordByWordSection` appears on the daily-verse cover, the library and verse detail, and inside the situation finder. Chips are legible by kind: a printed chunk that covers several words wears a visible tag (`phrase · 2 words` / `पद · 2 शब्द`) and a stronger border, a single word wears none; Devanagari, IAST and meaning each wrap inside the width the chip is given, so nothing clips on a small screen, and at accessibility text sizes the wrap degrades to one full-width column by a named, tested rule. Tapping a chunk opens a line with **both** the English and the Hindi gloss tagged, so the two can be compared, and an empty Hindi gloss closes its row instead of printing a blank. Previous/Next controls step through the verse chunk by chunk, stopping at both ends, and the selected chunk's English and Hindi rows scroll themselves clear of the floating tab bar the moment a chunk is tapped — so a chunk at the bottom of the grid never hands back a meaning that is off-screen. Every chip is one VoiceOver element naming the Devanagari, the IAST, the chunk's word count when it is a phrase, its gloss as the value (or `meaning hidden` in study mode) and the action as the hint; decorative tags and chevrons are hidden. All of this — glosses, both languages, stepping — is free (`WordByWordAccess`); study mode's recall practice is the only Pro part. The screen is also driven on a real simulator by `KrishnaPathDailyUITests` (own scheme, out of CI's default test action): it walks Home → More → Library → verse and captures screenshots plus accessibility-hierarchy dumps at default, AX3 and AX5 type on a 375pt iPhone SE, asserting chip counts, tag versus word styling, both gloss rows, the step endpoints and counter, full-width chips at accessibility sizes, that no chip crosses the screen edge or overlaps a neighbour, and the chip accessibility contract for both kinds — a phrase naming itself and its word count, a single word never claiming to be a phrase, each chip exposing its gloss as the value, and the revealed gloss matching what the chip announced. Basic meanings stay free; Pro study mode is recall practice on the same checked data. A verse **without** a gloss is no longer a dead end: `LemmaGlossIndex` derives a lookup from the verified chunks (exact printed Devanagari, phrases never split, unverified or empty glosses never cited), so the section lists the shloka's words that are already translated elsewhere and a tap shows that meaning under the verse it was checked in — derived, not invented. Chapter 11.32 is the worked case: no gloss, four citable words. Chapters 1-9 are fully glossed (47/47, 72/72, 43/43, 42/42, 29/29, 47/47, 30/30, 28/28, 34/34), so the next corpus work is chapter 10 and beyond |
| 3 | Daily verse trivia | ✅ | `DailyChallengeView`: three of twelve documented verses chosen by day key, options shuffled per day, streak + XP free, Pro practice pack drawn from the questions the daily set left out, and a Wordle-style share block (`ChallengeShare`) whose exact output, square count and score clamping are tested |
| 4 | Chapter recitation | ◐ | `RecitationView` plays only what `RecitationAvailability` can find (`Resources/Audio/Recitation/recitation_ch<N>.m4a`). No recording is licensed in yet, so the screen shows an honest empty state and nothing plays — ambient audio is never relabelled as recitation |
| 5 | Device-verify custom alarm sounds | ☐ | iOS 26.0 had custom-sound fallback-to-beep reports; verify `AlertSound.named` per point release on a physical device and record the outcome (and any duration cap) in RELEASE_FACTS.md |
Order inside the wave: the alarm leads (it is the reason the wave exists), glosses second,
trivia third, recitation last. Nothing here payswalls scripture, ever.
---
## Next
| # | Item | Why it matters |
|---|------|----------------|
| 0 | Ship the v6 wave above first | While it is in flight its items supersede the order below; ALARMKIT.md is the spec, the starter JSON is the data seed |
| 1 | Finish Hindi body copy | The String Catalog now ships (`Resources/Localizable.xcstrings` → `en.lproj`/`hi.lproj`) and tests keep it complete. What remains is body copy in the secondary screens, which still uses inline bilingual ternaries rather than catalog keys |
| 2 | Hindi for the other 681 verses | `GitaHindi` covers 20 of 701. The library can grow into it a chapter at a time |
| 3 | ~~Ground the Krishna Guide in scripture~~ | **Done** — scored matching, Hindi keywords, and replies that cite the verse they drew (see KrishnaGuide.swift) |
| 4 | Bespoke artwork for three sounds | Singing Bowls, Veena and Himalayan Wind reuse the app's own AI-generated art. Documented in CONTENT_RIGHTS_AUDIT.md as internal reuse — no third-party claim; bespoke art is a polish item only |
| 5 | Swift Charts | Progress and insights still use hand-rolled bars |
| 6 | TipKit | Replace the bespoke `coachMoodTipSeen` flag with real, discoverable tips |
| 7 | On-device semantic verse search | `NaturalLanguage` over the 701-verse library so "how I feel" finds fitting verses — no backend, no API cost |
| 8 | iCloud sync | CloudKit, journal only. Now needs only the CloudKit container on top of the App Group this wave added |
| 9 | App Store submission | Needs the HealthKit and App Groups capabilities enabled on the App ID to match the entitlements that are currently commented out |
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

---
## v7 — Guidance, coverage, honesty (in progress, Nov 2026)
Next cycle's work, chosen from `Docs/Research/COMPETITIVE_RESEARCH.md` rather than from a
feature list. The research finding that decided the order: the category's best-reviewed
scripture apps are the lean, sourced, offline ones, and its worst reviews are about invented
or drifted content — so coverage and citation beat new content types.
| # | Item | Status | Notes |
|---|------|--------|-------|
| 1 | Life Situation Finder | ✅ | `SituationFinderView` — 13 circumstances (direction, failure, anger, attachment, focus, duty, grief, comparison, work, relationships, discipline, purpose, change), each a curated path through 2–3 verses drawn from the shipped 701-verse library plus one step. Our framing is labelled "Our reading" and no verse text is authored here. Free; deep link `krishnapath://situation` |
| 2 | Word-by-word coverage, measured | ◐ | `WordByWordCoverage` reports glossed vs the 80 mood-pool refs; coverage is now **395 verses — 80 of the 80 mood-pool refs (100%), plus all 47 of chapter 1, all 72 of chapter 2, all 43 of chapter 3, all 42 of chapter 4, all 29 of chapter 5, all 47 of chapter 6, all 30 of chapter 7, all 28 of chapter 8 and all 34 of chapter 9** and `isComplete`. Tests require every ref to resolve to a real `GitaLibrary` verse, every gloss to rebuild its shloka, every multi-word chunk to declare itself a phrase (and no single-word chunk to claim it), every IAST to rebuild the library's transliteration, every chunk to sit in its shloka in printed order, no empty field, no duplicate id or verse, and a Hindi gloss that is not the English string copied across. The 80 mood-pool refs were re-audited verse by verse against `GitaLibrary.swift` in this cycle and all pass, so the Ref. 80/80 row is confirmed rather than assumed. The 12 legacy word-level glosses were rebuilt in the chunk format, so nothing in the dataset claims Devanagari it cannot reproduce. Remaining: glossing the rest of chapters 10-18 beyond the mood pool (~306 verses of a 701-verse library) |
| 3 | Device-verify the alarm | ☐ | Unchanged from v6 row 5; needs a physical device and the AlarmKit entitlement |
| 4 | Licensed recitation | ☐ | Blocked on licensed recordings; the screen stays honest until then |

## Accessibility track (3.0.0, build 6)

- [x] Scalable typography for every screen specified in points (`scaledFont`,
      575 call sites, app + watch + widgets).
- [x] VoiceOver labels for icon-only controls; allowlist at zero.
- [x] 44 pt minimum touch targets on small chrome.
- [x] `AccessibilityTests` guarding the scaling curve.
- [ ] Manual pass at AX4/AX5 on a small iPhone in English and Hindi: daily verse,
      word-by-word chips, situation finder results, alarm rows — wrapping, not
      clipping.
- [ ] Landscape check for the verse reader and the wallpaper canvas.

### Corpus verification (build 6)

- [x] 80 of 80 mood-pool verses glossed, 395 verses total, every entry
      `shlokaVerified`.
- [x] Exact reconstruction enforced over the whole set, not a sample.
- [x] Corpus reproducible from `GitaLibrary.swift` + `Tools/gloss/pool.tsv`
      (`Tools/check_gloss.sh`, wired into preflight; byte-identical today).
- [x] Phrase chunks exact in both directions (109 phrases, none mislabelled), all
      tokens pure Devanagari, English and Hindi present for all 80 refs.
- [ ] Gloss chapters beyond the mood pool (chapters 1-9 done in full; ~306 of the 701 verses remain).

