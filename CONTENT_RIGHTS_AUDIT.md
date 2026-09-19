# CONTENT RIGHTS AUDIT — Krishna Path Daily v3.0
Inventory of every bundled asset with source + permission status. Created 2026-09-16.
Rule: scripture itself is public domain; modern renderings, art, and audio need documented permission.

## 1. Verse text (scripture)
| Asset | Source | Status |
|---|---|---|
| Sanskrit shlokas (701 library + 80 mood pools) | Ancient public-domain scripture | Public domain |
| English translations (library) | Public-domain rendering (Telang-style prose) | Public domain — VERIFY wording is not copied from a modern copyrighted translation (e.g., Easwaran, Prabhupada, Sivananda editions still in copyright) |
| Hindi meanings (mood pools, 80-verse daily pool) | Original writing for this app | NEEDS HUMAN CONFIRMATION — owner must confirm wording is original, not lifted from a copyrighted Hindi edition |
| Hindi meanings (Wisdom Jar — 6 verses outside the pool: 2.20, 3.19, 3.35, 6.40, 16.2, 17.16) | Original writing for this app, authored against the public-domain Sanskrit (`Sources/Shared/GitaHindi.swift`) | Original — owned by the app. Plain-word meaning, labelled in-app as Krishna Path's own, never presented as a licensed translation |
| "Why this matters" commentary | Original writing (app-specific) | Original — owned by the app |
| "One small step" actions | Original writing (app-specific) | Original |
| Guided-meditation scripts | Original writing (app-specific) | Original |
| Krishna Guide topics | Original writing | Original |
| Learn & Grow lessons | Original writing | Original |
| Krishna Guide replies (scored matching + per-verse grounding) | Original code + the app's own `why`/`action` text, quoting the public-domain Sanskrit/English already audited above; every reply names the verse it drew | Original — no external text introduced |
| UI strings, English and Hindi (String Catalog) | Original writing for this app (`Resources/Localizable.xcstrings`) | Original — owned by the app |

## 2. Audio (Resources/Audio/ — 57 files)
| Asset | Source | Status |
|---|---|---|
| All 57 assets — 19 ambiences, 12 mood beds, 26 effects | **Generated from scratch by `Tools/Audio/generate_audio.py`**, which synthesises every sample from mathematical primitives in ffmpeg (oscillators, filtered noise, envelope expressions) | **No third-party rights at all.** No samples, no loops, no library, no generation tool with terms to review. The output is copyright of the app owner, produced by a script committed to this repository |

### Why this section changed

The previous pack was assembled via external audio tools, which is why it carried a
`NEEDS HUMAN CONFIRMATION` flag asking the owner to check that the tooling permitted
commercial redistribution. That question no longer exists: the audio is now
generated deterministically by a script in this repo, so the provenance is the
repository itself.

### Artwork shown with three sounds

`Singing Bowls`, `Veena` and `Himalayan Wind` (added with the second audio wave) display
artwork that already existed in the app rather than bespoke images — see `ROADMAP.md`.
This is *internal reuse*: the images are the same AI-generated art already listed in
section 3, so it adds **no new third-party claim** and no new permission to obtain. The
existing "confirm the generating tool's commercial terms" item covers them.

Regenerate and verify at any time:

```bash
python3 Tools/Audio/generate_audio.py     # re-render the whole library
Tools/check_audio.sh                      # assert levels + that every referenced asset exists
```

Requirements: `ffmpeg` + `ffprobe`. Nothing is downloaded.

### Quality standard (enforced by the script, not by review)

| Category | Target | Format |
|---|---|---|
| Ambience | −20 LUFS, seamless 76 s loop | stereo 48 kHz AAC 128 kbps |
| Mood beds | −26 LUFS, seamless 64 s loop | stereo 48 kHz AAC 112 kbps |
| Effects | −3.0 dBTP one-shot | stereo 48 kHz AAC 128 kbps |

Loops are made seamless by equal-power crossfading the material *after* the loop
point over the material at the start, and `--check` asserts the rendered duration
matches the authored loop length exactly, which is what proves the seam is right.

For reference, the pack this replaced was mono throughout, spanned −8.4 to −48.5
LUFS (a 40 dB spread, so some sounds were inaudible and others blared), and fell to
7.5 kbps at its worst.

## 3. Images (Resources/Assets.xcassets)
| Asset | Source | Status |
|---|---|---|
| Wallpapers (home day/night, verse, meditation, splash, onboarding) | AI-generated concept art provided by owner | NEEDS HUMAN CONFIRMATION — confirm generation tool's commercial terms; no third-party stock watermarks present (spot-checked) |
| App icons (day/night variants), LogoMark, mood illustrations | AI-generated for this app | Same confirmation needed |
| SF Symbols (all UI icons) | Apple-provided, licensed with app development | Apple standard license |
| Wisdom Jar butterflies + dust motes | **Drawn in code** (`Sources/KrishnaPathDaily/JarParticles.swift`) — vector shapes in a SwiftUI Canvas, no image assets | Original — no external rights |
| Practice heatmap, 3D card surfaces | **Drawn in code** — shapes and gradients, no assets | Original — no external rights |

## 4. Fonts
| Asset | Source | Status |
|---|---|---|
| Georgia (system-bundled) | iOS system font | Apple standard license |
| Devanagari rendering | iOS system stack | Apple standard license |

## 5. Third-party code
| Package | Status |
|---|---|
| None. Zero SPM/CocoaPods dependencies (audited from project.yml + no Package.resolved) | Clean |

## Open items before submission (all NEEDS HUMAN)
1. Confirm English translation wording is public-domain or original (spot-check 10 verses against copyrighted editions).
2. Confirm Hindi mood-verse wording is original (the 80-verse pool). The 6 Wisdom Jar
   meanings authored for this app are already this app's own writing and need no check.
3. Keep generation receipts for all AI images as proof of permission chain — this now
   also covers the three sounds that reuse that artwork. Audio needs no receipt: it is
   reproducible from `Tools/Audio/generate_audio.py`.
