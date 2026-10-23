# RELEASE FACTS — Single Source of Truth
Derived from the shipped code/build (not from any doc). Update HERE first; every other doc must match.
Audited: 2026-09-19, against commit 762d6d0 + the Sound & Polish wave.

| Fact | Value | Verified from |
|---|---|---|
| App name | Krishna Path Daily (20 chars — under Apple's 30 limit) | project.yml |
| Subtitle | A calmer you | README |
| Marketing version | 3.0.0 (this release) | project.yml |
| Build number | 4 | project.yml |
| Moods | 12 | MoodPickerView.swift |
| Mood verses (curated pools) | 80 across 12 pools | Sources/Shared/GitaVerses.swift |
| Gita library | 701 verses, 18 chapters | Sources/Shared/GitaLibrary.swift |
| Journal | SHIPPED (Features.swift JournalView) | code |
| Verse narration | SHIPPED (NarrationEngine, Pro) | code |
| Krishna Breathing | SHIPPED (3/5/10/15 free · 20/30 Pro) | Features.swift MeditationView |
| Ambient audio | 57 authored assets — 19 ambiences, 12 mood beds, 26 effects. Stereo 48 kHz, mastered to −20/−26 LUFS and −3 dBTP | Resources/Audio/ |
| Audio provenance | Generated from scratch by Tools/Audio/generate_audio.py — no third-party samples, no licence to verify | Tools/Audio/ |
| Haptics | SHIPPED (Core Haptics vocabulary with a named feel per moment; system-generator fallback) | Haptics.swift |
| Apple Health | SHIPPED, save-only — completed practices write Mindful Minutes; nothing is read back | HealthKitManager.swift |
| Control Center | SHIPPED — Breathe, Today's Verse and Today's Small Step controls | Sources/Widget/KrishnaPathControls.swift |
| Hindi verse meanings | SHIPPED — every Wisdom Jar card resolves a Hindi meaning; the pool's own strings are reused, and 6 verses outside the pool are authored. Also surfaced in the Gita Library and its search | Sources/Shared/GitaHindi.swift |
| Sleep timer | SHIPPED — ambience fades out over 8 s instead of stopping dead | AudioEngine.swift |
| Lock Screen audio | SHIPPED — Now Playing info + remote play/pause/stop | AudioEngine.swift |
| Widgets | 4 SHIPPED — Daily Verse (small/medium/large + Lock Screen), Your Practice (streak + time invested), Today's Small Step, plus the meditation Live Activity. All use a 7-day pre-built timeline, so rollover never depends on WidgetKit's refresh budget | Sources/Widget |
| App Group | OFF by default, flag-gated like HealthKit. When enabled, the two practice widgets show real numbers; without it they show a start-here state rather than a fabricated zero. See APPGROUP.md | SharedDefaults.swift |
| Practice narrative | SHIPPED — lifetime time invested, distinct days practised, sessions, mala rounds. Every figure measured; nothing estimated | Progress.swift |
| Test suite | 130 tests, 0 failures — including catalog completeness, deep-link routing for every `kpd://` URL the widgets emit, heatmap grid math, and Guide matching/citation | Tests/ |
| Continuous integration | SHIPPED — GitHub Actions on every push: regenerates the project from `project.yml`, builds all three schemes (app, widgets, watch), runs the full test suite, runs the content gates (Hindi coverage, entitlement guard, privacy manifest, audio mastering), and runs **every .mob UI flow** on a simulator via mobai-ci — one invocation per flow with the container wiped between them, because a single batched run shares UserDefaults and the second flow's onboarding asserts die on the first flow's leftovers. A failing flow fails the job; uitrees + screenshots upload as an artifact | .github/workflows/ci.yml |
| CI toolchain pin | SHIPPED — CI compiles with Xcode 26.6 and xcodegen 2.46.0, pinned in the workflow. Run #1 failed on a line that compiled locally: CI had Xcode 26.6, the dev machine Xcode 27.0, and 26.6 rejects a nil-yielding ternary in a Void context. `Tools/ci_preflight.sh` runs CI's exact steps locally and warns when the local Xcode differs from the pin | Tools/ci/select_xcode.sh |
| project.yml enforcement | SHIPPED — `Tools/check_project.py` fails when a tracked file is not referenced by the generated project (the way the Hindi catalog once sat inert) or the committed project drifts from project.yml. Deliberate non-shipped files are admitted in `Tools/project-allowlist.txt` | Tools/check_project.py |
| Nightly archive check | SHIPPED — nightly scheduled job archives unsigned and asserts the bundle really contains the widget extension, English + Hindi strings, 50+ audio files and the kpd:// URL scheme; evidence manifest uploaded as an artifact. `Tools/ci/check_archive.sh` reports (does not fail on) the watch app not being embedded in the iOS archive — a known open decision | Tools/ci/check_archive.sh |
| String coverage gate | SHIPPED — `Tools/check_strings.sh` fails the build on new English-only user-facing text and on catalog keys missing a Hindi value; existing debt is admitted in `Tools/strings-allowlist.txt` and its count is printed on every run | Tools/check_strings.py |
| Re-entry reminders | SHIPPED — scheduled *forward* from the last practice at 7/14/30 days, so they can only fire after a real absence. Never fires on day 1; copy never mentions the streak | Notifications.swift |
| Watch app | SHIPPED (watchOS 9) | Sources/Watch |
| Siri/Shortcuts | SHIPPED (AppShortcuts + Info.plist items) | code |
| Languages | English complete. Hindi ships as a real String Catalog: `Resources/Localizable.xcstrings` compiles into `en.lproj`/`hi.lproj` in the bundle, and every key is cross-checked against the `L10n` resolver by tests (catalog ↔ table parity, no orphans, no missing Hindi). Covers navigation, verse screens, sounds, settings, the ritual surfaces, the Krishna Guide UI, the mood picker and the practice heatmap. Body copy in some secondary screens remains English-only — see ROADMAP | Localizable.xcstrings + AppLanguage.swift |
| String Catalog | SHIPPED — `Resources/Localizable.xcstrings` (en + hi). Verified in the built product: `KrishnaPathDaily.app/hi.lproj/Localizable.strings` | Resources/ |
| Wisdom Jar butterflies | SHIPPED — 12 glowing butterflies rise from the jar in the drawn card's colour, plus 3 ambient residents while the jar waits. Drawn in code in one Canvas layer (no assets); disabled under Reduce Motion | JarParticles.swift |
| Wisdom Jar depth | SHIPPED — extruded card edge, tilt-tracked rim light and sheen, 3-deep deck, parallax dust at two depths, idle scene float | WisdomJarView.swift + JarParticles.swift |
| Practice heatmap | SHIPPED — 35 days coloured by minutes practised, streak-free by design (rest renders as rest, never as a miss); tap a day for its detail | Progress.swift |
| Krishna Guide grounding | SHIPPED — scored topic matching (not first-match), Hindi keywords, and every reply names the verse it drew and applies that verse's own authored meaning. Unlisted topics match against verse text before falling back | KrishnaGuide.swift |
| Pricing | Pro: monthly + yearly + lifetime (StoreKit 2). Scripture, journal, moods, library free | Store.swift |
| Privacy | 100% on-device. Zero third-party packages. Zero networking code. No analytics/ads/tracking. Journal stored with complete file protection | grep audit of Sources/ + APPLE_POLICY_AUDIT.md |
| Privacy manifest | SHIPPED — `Support/PrivacyInfo.xcprivacy` (UserDefaults reason CA92.1; tracking false; no collected data types) embedded by the app, the widget AND the watch bundle; enforced by `Tools/check_privacy.sh` in the content-gates job | Support/PrivacyInfo.xcprivacy + Tools/check_privacy.sh |
| Export compliance | SHIPPED — `ITSAppUsesNonExemptEncryption = false` (zero networking code, no non-exempt encryption), so App Store Connect's encryption question is answered by the bundle itself | Support/Info.plist + APPLE_POLICY_AUDIT.md |
| iOS target | 26.0 · watchOS 9 · iPhone + iPad | project.yml |
| Liquid Glass | SHIPPED — hand-drawn floating surfaces (the 9 places the app painted its own `.ultraThinMaterial`) now use real glass; system bars adopt it automatically at iOS 26 | Glass.swift |
| Category | Health & Fitness | project.yml |
| Age rating | Complete Apple's current questionnaire at submission; content = wellness/spiritual guidance, no UGC, no medical claims | — |
| Tests | 147 unit tests + 34 UI flows | Tests/, flows/ |
| Journal lock | Face ID/passcode opt-in; honestly reports when no device passcode exists | JournalLock.swift |
| Rights | CONTENT_RIGHTS_AUDIT.md — per-asset inventory. The audio is no longer flagged: it is generated by our own script. Art and Hindi verse wording still need the owner's confirmation | CONTENT_RIGHTS_AUDIT.md |

## Verdicts on old contradictions
- "8 moods" -> WRONG, 12 shipped.
- "60+/80+ verses" -> 80 curated mood verses + 701-verse library.
- "Version 3.0 / 2.0 / 2.1" -> unified to 3.0.0 (build 4) across app + widget.
- "Journal is v2" -> WRONG, shipped since v1.
- "Narration is v2" -> WRONG, shipped (Pro-gated).
- "Lifestyle category" -> WRONG, Health & Fitness.
- "Guided meditations shipped" -> WRONG, they were removed in 762d6d0; the timer screen is Krishna Breathing (3–30 min).
- "Hindi full UI" -> OVERSTATED, around 70 keys are translated, not the whole UI.
- "39 bundled audio files" -> superseded: 57 authored assets, all regenerated to one mastering standard.
- "iOS 18 deployment target" -> superseded: now 26.0, which is what Liquid Glass requires. iOS 18/25 devices are no longer supported.
- "Hindi is navigation-only" -> partly closed: every Wisdom Jar card now has Hindi scripture as well as Hindi card text. Body copy elsewhere is still English-only — see ROADMAP.

## Soul Wave (this release)
- **Morning Diya Ritual**: once per day (04:00–21:00), skippable, no voice — bell → breath → light the diya → blessing. Replaces the welcome-back card (merged into the blessing).
- **"Lit for N days"**: continues when lit daily; a gap honestly starts a new flame (never resets to shame). Shown at N≥2 (chip on Home + blessing line).
- **Arjuna reframe**: mood ask is now "What weighs on your heart today?" (EN) / "आज आपके मन पर क्या है?" (HI); verse header "What He said to that feeling"; footer "Arjuna asked in doubt. Krishna answered in love."
- **Krishna notices**: weekly top-mood insight card, ≥3 weekly picks, dismiss cooldown 7 days.
- Tests: 60 unit (9 new diya/insight tests) · flows incl. new `diya-lighting.mob`.
- DEBUG only: `--seed-onboarded` launch-arg (forces shell + ritual due) for visual QA.


## Soul Wave (this release)
- **Morning Diya Ritual**: once per day (04:00-21:00), skippable, no voice - bell, breath, light the diya, blessing. Replaces the welcome-back card (merged into the blessing).
- **"Lit for N days"**: continues when lit daily; a gap honestly starts a new flame (never resets to shame). Shown at N>=2 (chip on Home + blessing line).
- **Arjuna reframe**: mood ask is now "What weighs on your heart today?" (EN) / Hindi equivalent; verse header "What He said to that feeling"; footer "Arjuna asked in doubt. Krishna answered in love."
- **Krishna notices**: weekly top-mood insight card, >=3 weekly picks, dismiss cooldown 7 days.
- Tests: 60 unit (9 new diya/insight tests) - flows include the new diya-lighting flow.
- DEBUG only: --seed-onboarded launch-arg (forces shell + ritual due) for visual QA.


## Growth & Debt Wave (Sep 2026)
- **Hindi Siri**: all five App Shortcuts carry Hindi phrases ("आज का श्लोक", "श्वास शुरू करो", "ताशीया निकालो"…); new intents: draw a wisdom card (`kpd://jar`), open the japa mala.
- **Interactive Japa widget**: taps count a bead on the Home Screen when the App Group exists; until then it opens the real mala (honest degradation, never a fake zero). Lock Screen accessory ring included.
- **Watch app ships**: embedded at `Watch/KrishnaPathWatch.app` with `WKCompanionAppBundleIdentifier`; nightly archive asserts it (hard failure if lost).
- **Hindi debt closed**: strings gate now reports 0 new + 5 permanent exemptions (brands, specimen glyph, share-card citation); allow-list went 77 → 5. Onboarding, notifications, wallpaper, library, Guide, mood picker, store, diya, journal, bookmarks and settings are fully bilingual, visible text and a11y.
- **Fixed**: `testTodayIsAlwaysLast` was date-dependent (passed only when run on Sep 20). CI caught the class; the suite now pins every date assertion.
- Tests: 132 unit green; all three schemes build; archive contract: widget + en/hi strings (927 Devanagari) + 57 audio + kpd:// + watch, all asserted.

## Daily-Return Wave (Sep 2026)
- **Wisdom Jar back button, root-caused and hardened**: all five entry points already passed correct closures — the real exposure was the ritual's three iOS 26 `glassEffect(.interactive())` controls (chevron, Save, Share; a documented tap-swallowing hazard inside full-screen covers) and closure-based dismissal that can go stale when SwiftUI re-creates a cover's body. The ritual now dismisses through the presenter's own binding (`WisdomJarView(isPresented:)`, preferred over `onClose`), the three controls use plain translucent fills, and two fail-safe exits (edge-swipe back / swipe down, header-strip tap) mean the ritual can never dead-end again.
- **Continue where you left off**: every genuine ritual completion (mood check-in, Jar card, diya lit, breathing sit, verse saved, mala round) is recorded on the profile; when the next day opens without practice, Home offers yesterday's ritual back with one tap. The card exists only before today's practice — the loop closes itself and never asks a practised user to practise.
- **Evening reminder** (20:30): scheduled only when the day is still open — decided by the same gate as the continue card — and cancelled the moment anything is practised. Own toggle in Settings → Notifications. Copy never mentions the streak.
- **New-day streak acknowledgment**: once per day (and again if the count grows the same day), Home shows a quiet "N-day streak" chip — the daily open itself is seen. Stays silent below 2 days; milestone celebrations unchanged.
- **Jar back-chevron locked at the XCUITest layer**: `flows/v11-jar-back-chevron.mob` covers the exact reported gesture with a real tap — jar door on Home, the cover, then the chevron by its accessibility label ("Close Wisdom Jar"), asserting the cover AND chevron are gone and Home is back. Green twice in ~12 s via mobai-ci on a wiped simulator container; the header documents the wipe step (on-device `fresh` keeps UserDefaults, so a warm container can surface Home in Hindi). The preamble reaches Get Started via Skip — one deterministic tap, clear of the three-arrow tour's page springs.
- **The jar's two fail-safe exits locked at the XCUITest layer**: `flows/v12-jar-edge-swipe.mob` and `flows/v13-jar-header-tap.mob` cover the insurance paths that sit behind the chevron — the left-edge drag (start inside 44pt, travel >60pt right) and the wide header strip beside the chevron. Both are real gestures (XCUITest drag / coordinate tap) and both carry a negative control first: a +116pt rightward drag starting mid-screen must leave the jar open, and a tap on the "Wisdom Jar" title must leave it open — so what closes the jar is the *edge rule* and the *strip*, not "a drag" or "a header tap". Green twice each (14.0s / 12.0s) via mobai-ci on a wiped simulator container. Positions come from the cover's accessibility tree on a 402x874pt iPhone 17 Pro (chevron `(15,145 41x41)`, title `(241,170 96x20)`, strip band x≈118...179). Runner note recorded in the flow header: in this mobai-ci version a drag between bare coordinates is delivered as a scroll — it moves the Profile screen but never reaches a SwiftUI `DragGesture` — so the drags name their end points, while coordinate *taps* work as taps.
- **Flow suite made load-proof**: on a loaded machine `diya-lighting`, `v11-jar-back-chevron` and `v13-jar-header-tap` went red in the suite while passing 6/6 in isolation. Cause was timing, not the app: a full-screen cover's presentation drains slowly enough that a tap 0.6 s after the copy appears is dropped by UIKit, and its dismissal drains slowly enough that Home only becomes exposed after the 8 s the flows allowed. The jar flows now wait 1.5 s for the cover before touching it and hold Home to 20 s — the same window their own chevron comment already documents ("~11 s worst case") — and `diya-lighting` reaches Get Started via Skip instead of three "Next page" taps that race the tour's page springs, as the jar flows already did. `mobai-ci validate` accepts `delay <ms>`. Re-run on that same machine: **29/29 flows**, 147 unit tests, three schemes and four content gates green.
- Tests: 147 unit green (9 new: jar deep-link routing, continue-suggestion rules incl. unknown-kind decode, ack once-per-day-per-value, ack quiet below day 2). All three schemes build; archive contract re-asserted.

## Cleanup & Optimization Wave
- **Removed**: Guided Meditations section (no natural human voice available; system TTS harmed the calm). Deep link, paywall reason, More-menu row all removed. Restore path documented when licensed VO budget exists.
- **Removed dead assets**: 9 unused imagesets + 5 orphan audio files + 9 duplicate asset children (unassigned 2k wallpapers, extra logos/icons) - smaller bundle, zero behavior change (verified by grep before deletion).
- **Fixed all 16 Swift build warnings**: MainActor isolation in meditation timer + journal-lock callbacks + sound-effect player storage, nonisolated UI reads in AppLanguage/AppStore. Zero warnings on clean build now.
- **More menu redesigned**: calm gold-circle card rows in PRACTICE / GROW / FOR YOU sections (bilingual), proper 44pt+ touch targets, a11y labels on every row.
- Tests: 60 unit green. 9 UI flows green on fresh installs.

## Apple Policy Wave (Oct 2026)
- **Privacy manifest**: `Support/PrivacyInfo.xcprivacy` — UserDefaults required-reason API claimed with `CA92.1` (the only required-reason API the code uses; a grep sweep found no file-timestamp, boot-time, disk-space or keyboard-mode APIs), `NSPrivacyTracking = false`, `NSPrivacyCollectedDataTypes = []`. Attached in `project.yml` to all three shipped bundles — the built product was checked: the manifest sits inside the app, the widget appex and the watch app.
- **Export compliance**: `ITSAppUsesNonExemptEncryption: false` generated into `Support/Info.plist` — true because the app has zero networking code (the one `URLComponents` use parses local `kpd://` deep links).
- **Gate**: `Tools/check_privacy.sh` fails CI when the manifest, its wiring on all three targets, the encryption key, or the generated project's embedding drifts. Wired into `content-gates`.
- **Sweep**: no ATT/tracking/advertising code; mic, camera, location, contacts and Bluetooth are absent (no usage strings needed); photos = add-only (wallpaper save); Face ID = journal lock; HealthKit + App Group remain inert behind their opt-in flags — all usage strings present. Full findings and the remaining human-at-submission checklist: `APPLE_POLICY_AUDIT.md`.

## Ritual Coverage Wave (Oct 2026)
- **Three flows added where the jar had none**: `flows/v15-jar-save-verse.mob`, `flows/v16-jar-one-card-exit.mob`, `flows/v17-jar-share-card.mob`. Before this wave "Save this verse", "Share this verse", "Not really" and "Done for today" were only asserted to *exist* (v9) and never pressed — all four could have been inert and the suite would have stayed green.
- **Save proved through the shelf, in both directions**: the empty Bookmarks shelf is asserted first ("Browse the Gita"); one hand taps Save twice and must leave it empty again, a second hand taps it once and must produce the "Saved Verses" section. A no-op button fails phase three, a save that cannot be undone fails phase two.
- **Share proved to answer**: the system sheet is found by its own controls, and a "Save Image" action can only be offered if `VerseShareCard.render` produced a real 1080x1350 image — so the card rendering is pinned too. The jar's chevron is asserted absent while the sheet covers the screen (a full-screen presentation replaces the accessibility tree, so absence is what proves the sheet took the screen), and dismissing it leaves the message intact. Anchors come from the sheet's tree on iOS 26 (`#ActivityListView`, `Close`).
- **Defect found and fixed — the toast was invisible inside the jar**: the save/remove confirmation was drawn by `ToastOverlay` on the root ContentView while the jar is a fullScreenCover above it, so inside the ritual the toast rendered *behind* the cover — a screenshot 400 ms after a successful tap showed no toast anywhere. `WisdomJarView` now mounts its own `ToastOverlay` mirroring the same `ToastCenter` state (root instance untouched), and the overlay takes a `bottomPad` so the jar seats it under the action buttons — never intercepting them while visible. Verified by screenshot: "Verse saved 🔖" now renders inside the ritual. v15 asserts the toast after every Save tap (within its 2.2 s lifetime), so the confirmation cannot silently disappear again.
- **Stale-snapshot flake root-caused and fixed in the flows**: v11 and v13 failed in two consecutive suite runs while passing in isolation. The failure screenshots show Home fully rendered, so the app had dismissed correctly — the runner was still serving the pre-dismissal accessibility hierarchy, and no amount of waiting cleared it (20 s windows failed). Reproduced deterministically by running the suite with six CPU burners alive, then fixed by landing one raw touch after the dismissal (a status-bar tap at `200,20`, which cannot change app state). Every flow that asserts after a cover dismissal now does this: v11, v12, v13, v15, v16. Verified green individually under the same six-burner load before re-running the suite.
+- **v11 additionally tolerates one dropped tap delivery**: full-suite load can also drop the chevron *touch* outright (SwiftUI fires nothing, no error, jar stays open) — v11 re-sends the same labelled chevron tap exactly once, only when the cover copy is unequivocally still on screen. A chevron that needed two taps to close, or the original stale-dismissal bug, still fails the retry-less absence assert.
- Tests: 147 unit green; 32/32 flows; four content gates and all three schemes build.

## Learning Coverage Wave (Oct 2026)
- **Two flows where the suite had one static screen**: `flows/v18-learn-filters.mob`, `flows/v19-learn-lesson-back.mob`. `v3-lessons` only ever asserted the first card and three section headers on one lesson, so the Learn & Grow filter chips and the lesson detail's back button had never been pressed, and no lesson body text had ever been checked.
- **The chips filter, proved in both directions**: each category is checked for the lessons it must show *and* the lessons from other categories it must hide. Presence alone would pass a chip that does nothing, because the default All list contains everything. `~"Mind"` is substring matching and collides with the "Mindful Living" card, so chips are tapped with the exact selector `"Mind"`.
- **The lesson body renders, on the second card**: v19 opens "Detachment in Daily Life" — not the card every other flow opens — and asserts one real sentence from each of Story, Teaching and Reflect, plus the closing line. Section headers alone would still pass a lesson with empty or mangled data.
- **The detail back button leaves**: `LessonDetailView` hides the system back button and installs its own `NavigationBackButton` (label "Back"); v19 presses it and asserts the list is back and the lesson text is gone. This also pins that the custom control is not inert.
- Tests: 147 unit green; 34/34 flows; four content gates and all three schemes build.
