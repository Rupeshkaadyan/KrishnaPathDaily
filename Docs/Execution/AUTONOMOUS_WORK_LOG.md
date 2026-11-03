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
| 1 | Competitive research documented with sources | done | see below |
| 2 | Life Situation Finder (data + screen + deep link + tests) | done | see below |
| 3 | Word-by-word coverage tooling + verified glosses | done | see below |
| 4 | Docs: ROADMAP, CHANGELOG, this log | done | see below |

## Blockers (human-only)

- **Licensed recitation audio** — no recording exists; `RecitationView` stays on its
  honest empty state. Requires the owner to license recordings.
- **AlarmKit device verification** — entitlement `com.apple.developer.alarmkit` and
  `NSAlarmKitUsageDescription` are Xcode/App-ID steps, and ringing only happens on
  hardware. See ALARMKIT.md for the checklist.
- **Bulk gloss expansion** — sandhi-joined shlokas (e.g. 2.62) cannot be split into
  single-word chips without a chunk-level gloss format; the coverage API now measures
  the gap so the work is trackable rather than guessed.
