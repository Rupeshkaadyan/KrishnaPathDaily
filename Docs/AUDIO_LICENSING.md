# Audio licensing and attribution

Two audio libraries ship in this app, and they have completely different provenance. They are never
mixed, and a recording is never substituted with something that merely sounds similar.

## 1. Ambient, mood beds and effects — in-house, no third-party licence

57 assets (19 ambiences, 12 mood beds, 26 effects) are **generated from scratch** by
`Tools/Audio/generate_audio.py`: synthesised tones, filtered noise and code-drawn bells. No sample
packs, no field recordings, no purchased loops. No licence needs verification and no attribution is
required, which is why this library can ship today.

Standard they are held to (enforced by `Tools/check_audio.sh`): stereo, 48 kHz, −20/−26 LUFS,
−3 dBTP ceiling, exact loop lengths.

## 2. Chapter and verse recitation — licensed only, currently none

Recitation is scripture read by a human. It cannot be synthesised, generated or approximated, and
the app ships **zero** recordings today. That is not a bug: it is the honest state of an unlicensed
library, and every chapter screen says so instead of playing a placeholder.

The licence manifest is `Tools/Audio/recitation_manifest.json` — one row per chapter, all 18
`pending`. The gate `Tools/Audio/check_recitation.py` (wired into `Tools/check_audio.sh` and
`Tools/ci_preflight.sh`) fails the build when:

- a chapter number is missing, duplicated, or outside 1…18;
- a `pending` row is accompanied by a `recitation_ch<N>.*` file in `Resources/Audio/Recitation`;
- a `licensed` row lacks a file, narrator, licence, source URL, permission date, duration or sha256;
- the file's sha256 or measured duration does not match the manifest;
- a recording file exists that no licensed row claims.

That last rule is what stops a well-meaning "temporary" track from shipping. A file in the tree is a
claim of authenticity; the manifest is the only way to make that claim.

### Required fields for a licensed recording

| Field | Meaning |
|---|---|
| `chapter` | 1…18, exactly once per row |
| `status` | `pending` or `licensed` |
| `file` | `recitation_ch<chapter>.m4a` (or `.caf`), inside `Resources/Audio/Recitation/` |
| `narrator` | The person who can be credited in the app and the store listing |
| `license` | The licence as granted, e.g. "CC BY 4.0", "Perpetual, worldwide, all media — signed agreement dated 2026-11-04" |
| `source` | URL or contract reference the licence can be checked against |
| `licensedOn` | ISO date permission was confirmed in writing |
| `durationSeconds` | Measured duration; the gate re-measures and allows 2% |
| `sha256` | Digest of the exact file that was approved |

### Adding a recording (five steps)

1. Obtain **written** permission covering app distribution, worldwide, all media, including the
   narrator's name for credit. Verbal permission is not enough.
2. Master to the ambient standard: 48 kHz, stereo or mono, −20 LUFS integrated, −3 dBTP ceiling.
3. Name it `recitation_ch<N>.m4a` and place it in `Resources/Audio/Recitation/`.
4. Fill that chapter's row in `Tools/Audio/recitation_manifest.json`, including `sha256`
   (`shasum -a 256 <file>`) and the measured duration (`afinfo <file>`).
5. Run `Tools/Audio/check_recitation.py` and then the app: the chapter becomes playable the moment
   the file resolves, with no code change.

### Attribution to display when a recording ships

Show it on the chapter screen and repeat it in the store listing and privacy policy:

> Recitation of Chapter <N> by <Narrator>, used under <Licence>. <Source>.

Nothing in the app may describe a recitation as "traditional", "original" or "the app's own" — the
voice belongs to a person who granted permission.

## 3. What the app does while a chapter is unlicensed

- `RecitationAvailability` resolves a file by name; with no file, `hasAudio` is false.
- The list shows "no recording yet" per chapter and one honest line at the top explaining that
  ambient audio is never passed off as recitation.
- Pro is never sold on recitation that does not exist (`Store.swift` describes it as arriving with
  licensed recordings).

Ambient audio is not a substitute and is never relabelled. A silent chapter is the correct state
until a licence exists.
