# Changelog

Releases are recorded here by version. Dates are the date the work landed on `main`.

## Unreleased

### Added
- **Chunked word-by-word glosses** — sandhi-joined shlokas are glossed chunk by chunk
  rather than with an invented word split; 24 verses now carry glosses (20 of the 80
  reachable mood-pool verses), and every chunked entry is re-checked against the shloka.
- **Save a situation path to the journal** — the circumstance, the step and the verse
  references become a private on-device entry.
- **Life Situation Finder** — choose what you are actually in the middle of (fear of
  failing, anger, grief, comparison, work, discipline, purpose) and read a short curated
  path of real verses with one practical step. Every verse is resolved from the shipped
  701-verse library; the framing line is our own and is labelled as such.
- `krishnapath://situation` deep link.
- Word-by-word coverage API and tests measuring gloss coverage against the 80 mood-pool
  verses, plus further verified glosses.

### Changed
- Daily-verse cover now shows the word-by-word section (previous cycle).
- Daily challenge result can be shared as a deterministic Wordle-style block.

### Fixed
- Word-by-word chips are keyed by position, so repeated words ("yuge yuge") reveal
  independently.

## 2026-11

### Added
- Wave 6: word-by-word glosses (free meanings, Pro study mode), Gita Sunrise alarm Pro
  layer on real AlarmKit alarms, Daily Gita Challenge with streaks and a Pro practice
  pack, chapter recitation screen with an honest availability gate, path/reset deep
  links.
