# CONTENT RIGHTS AUDIT — Krishna Path Daily v3.0
Inventory of every bundled asset with source + permission status. Created 2026-09-16.
Rule: scripture itself is public domain; modern renderings, art, and audio need documented permission.

## 1. Verse text (scripture)
| Asset | Source | Status |
|---|---|---|
| Sanskrit shlokas (701 library + 80 mood pools) | Ancient public-domain scripture | Public domain |
| English translations (library) | Public-domain rendering (Telang-style prose) | Public domain — VERIFY wording is not copied from a modern copyrighted translation (e.g., Easwaran, Prabhupada, Sivananda editions still in copyright) |
| Hindi meanings (mood pools) | Original writing for this app | NEEDS HUMAN CONFIRMATION — owner must confirm wording is original, not lifted from a copyrighted Hindi edition |
| "Why this matters" commentary | Original writing (app-specific) | Original — owned by the app |
| "One small step" actions | Original writing (app-specific) | Original |
| Guided-meditation scripts | Original writing (app-specific) | Original |
| Krishna Guide topics | Original writing | Original |
| Learn & Grow lessons | Original writing | Original |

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
2. Confirm Hindi mood-verse wording is original.
3. Keep generation receipts for all AI audio + images as proof of permission chain.
