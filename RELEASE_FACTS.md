# RELEASE FACTS — Single Source of Truth
Derived from the shipped code/build (not from any doc). Update HERE first; every other doc must match.
Audited: 2026-09-16, against commit ce98aa6 + this wave.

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
| Guided meditations | SHIPPED (5/10/15 min, 10/15 Pro) | code |
| Ambient audio | 39 bundled audio files (16+ sounds) | Resources/Audio/ |
| Widget | SHIPPED (system + lock styles) | Sources/Widget |
| Watch app | SHIPPED (watchOS 9) | Sources/Watch |
| Siri/Shortcuts | SHIPPED (AppShortcuts + Info.plist items) | code |
| Languages | English + Hindi full UI | AppLanguage.swift |
| Pricing | Pro: monthly + yearly + lifetime (StoreKit 2). Scripture, journal, moods, library free | Store.swift |
| Privacy | 100% on-device. Zero third-party packages. Zero networking code. No analytics/ads/tracking. Journal stored with complete file protection | grep audit of Sources/ + project.yml |
| iOS target | 16.1 · watchOS 9 · iPhone + iPad | project.yml |
| Category | Health & Fitness | project.yml |
| Age rating | Complete Apple's current questionnaire at submission; content = wellness/spiritual guidance, no UGC, no medical claims | — |
| Tests | 51 unit tests (incl. journal-migration suite) + 23 UI flows | Tests/, flows/ |
| Journal lock | Face ID/passcode opt-in; honestly reports when no device passcode exists | JournalLock.swift |
| Rights | CONTENT_RIGHTS_AUDIT.md — per-asset inventory; 3 items flagged NEEDS HUMAN | CONTENT_RIGHTS_AUDIT.md |

## Verdicts on old contradictions
- "8 moods" -> WRONG, 12 shipped.
- "60+/80+ verses" -> 80 curated mood verses + 701-verse library.
- "Version 3.0 / 2.0 / 2.1" -> unified to 3.0.0 (build 4) across app + widget.
- "Journal is v2" -> WRONG, shipped since v1.
- "Narration is v2" -> WRONG, shipped (Pro-gated).
- "Lifestyle category" -> WRONG, Health & Fitness.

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


## Cleanup & Optimization Wave
- **Removed**: Guided Meditations section (no natural human voice available; system TTS harmed the calm). Deep link, paywall reason, More-menu row all removed. Restore path documented when licensed VO budget exists.
- **Removed dead assets**: 9 unused imagesets + 5 orphan audio files + 9 duplicate asset children (unassigned 2k wallpapers, extra logos/icons) - smaller bundle, zero behavior change (verified by grep before deletion).
- **Fixed all 16 Swift build warnings**: MainActor isolation in meditation timer + journal-lock callbacks + sound-effect player storage, nonisolated UI reads in AppLanguage/AppStore. Zero warnings on clean build now.
- **More menu redesigned**: calm gold-circle card rows in PRACTICE / GROW / FOR YOU sections (bilingual), proper 44pt+ touch targets, a11y labels on every row.
- Tests: 60 unit green. 9 UI flows green on fresh installs.
