# Autonomous work log

Resumable record of the autonomous product cycle. If this file is read after an
interruption: check `git log --oneline -12`, `git status`, then continue from the first
item marked **open**.

## Baseline

- Branch `main`, start commit `c7f34ca`, clean tree, `origin/main` in sync.
- 214 tests green; three targets (iOS, widgets, watchOS) building.

## Milestones

| # | Item | State | Commit |
|---|---|---|---|
| 1 | Competitive research documented with sources | done | `1fe6916` |
| 2 | Life Situation Finder (data + screen + deep link + tests) | done | `9cd712c` |
| 3 | Word-by-word coverage tooling + verified glosses | done | `5d6c831` |
| 4 | Docs: ROADMAP v7, CHANGELOG, this log | done | `1fe6916`, `5d6c831` |
| 5 | Situation deep-link routing test | done | `897e4bf` |

## End state of this cycle

- `main` at `897e4bf`, `origin/main` in sync, working tree clean.
- 223 tests, 0 failures (`xcodebuild test`, full rebuild).
- Products built: `KrishnaPathDaily.app`, `KrishnaPathWidgets.appex`,
  `KrishnaPathWatch.app` (watchOS 26.5 simulator).
- Gloss coverage: 18 glossed verses, 14 of the 80 mood-pool refs (17.5%), measured by
  `WordByWordCoverage` and enforced by a floor test.

## Follow-up cycle (same session)

| # | Item | State | Commit |
|---|---|---|---|
| 6 | Chunk gloss format + 6 more verified verses (24 total, 20/80 reachable) | done | see `git log` |
| 7 | Save a situation path into the journal | done | see `git log` |

## Notes for the next cycle

1. Gloss expansion is blocked by the data format, not by effort: sandhi-joined shlokas
   need a chunk-level token (printed word → phrase gloss) before they can ship without
   inventing a word split. Design that, then batch the remaining 66 mood-pool verses.
2. Situation Finder could take a second pass: a "save this path" action into the journal
   and a Home affordance, once we know which situations people choose first. No analytics
   exist, so that decision needs either a neutral in-app counter the user can see, or a
   local-only tally shown in Progress.
3. Do not add an LLM guide without the owner's approval of per-query cost and an explicit
   citation guarantee; the research shows generic AI answers are the category's reputational
   weakness.

## Blockers (human-only)

- **Licensed recitation audio** — no recording exists; `RecitationView` stays on its
  honest empty state. Requires the owner to license recordings.
- **AlarmKit device verification** — entitlement `com.apple.developer.alarmkit` and
  `NSAlarmKitUsageDescription` are Xcode/App-ID steps, and ringing only happens on
  hardware. See ALARMKIT.md for the checklist.
- **Bulk gloss expansion** — sandhi-joined shlokas (e.g. 2.62) cannot be split into
  single-word chips without a chunk-level gloss format; the coverage API now measures
  the gap so the work is trackable rather than guessed.

## Cycle — complete 80-verse learning corpus

- Source of truth split: `Tools/gloss/pool.tsv` holds only the Hindi and English
  meanings per printed chunk; `Tools/gloss_build.py` derives the Devanagari, IAST and
  sandhi grouping from `GitaLibrary.swift` and writes
  `Resources/Data/word-by-word-starter.json`. A chunk that does not rejoin to its
  shloka fails the build, so a mistyped verse cannot ship.
- Coverage: 72 verses added this cycle (60 missing mood-pool refs + the 12 legacy
  word-level glosses rebuilt as chunks) plus Hindi for the 12 earlier library extras.
  Result: 84 glossed verses, 80 of 80 mood-pool refs.
- `2.64` is the only shloka whose library text carries an editor's alternative reading
  in brackets; the parenthetical is dropped from both scripts and is not glossed as a
  word the verse does not contain.
- Model: `WordByWordToken.hindi` (optional, English fallback) with `meaning(in:)`;
  `WordByWordCoverage.isComplete`.
- UI: Hindi/English following the app language, Dynamic Type text styles, scaled chip
  widths, and a tap-to-read line for chunks too long to read inside a chip.
- Tests rewritten: all 84 rebuild their shlokas, all 80 pool refs resolve to real
  `GitaLibrary` verses and glosses, phrase flags, dataset hygiene (no empty field, no
  duplicate id/verse), Hindi rendering and fallback, the 2.64 editorial case.
