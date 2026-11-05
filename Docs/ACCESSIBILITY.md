# Accessibility

Krishna Path Daily is read by people who need large text, VoiceOver and clear tap
targets. This file records what is guaranteed, what is deliberate, and what is
still unverified. `Tools/check_a11y.py` enforces the parts that can be checked
mechanically.

## Dynamic Type

The visual language was specified in points, and `Font.system(size:)` ignores the
reader's text-size setting completely: a 13 pt caption stayed 13 pt for someone
who needs 30 pt. `Sources/Shared/ScaledFont.swift` adds
`.scaledFont(_:weight:design:)`, which renders the design's exact point size at
the default setting and multiplies it by the reader's setting.

- 586 call sites now scale, across the app, watch app and widgets.
- The curve is a table (`DynamicTypeScale.factor`), not `UIFontMetrics`, because
  the file compiles into the watch app. 1.00 at `.large`, 1.35 at `.xxxLarge`,
  3.12 at `.accessibility5` — monotonic, asserted in `AccessibilityTests`.
- Because the factor is exactly 1.00 at the default setting, the design is
  pixel-identical for anyone who has not changed their text size. That is why this
  pass did not restyle a single screen.

### Deliberate fixed sizes

Sizes at or above 32 pt are display numerals (jar counters, hero figures, the
wordmark). Scaling them would push content off screen, so
`DynamicTypeScale.displayThreshold` keeps them fixed:

- `Sources/KrishnaPathDaily/JournalLock.swift:112`
- `Sources/KrishnaPathDaily/JournalLock.swift:152`
- `Sources/KrishnaPathDaily/JapaMalaView.swift:59`
- `Sources/KrishnaPathDaily/VerseShareSheet.swift:40`
- `Sources/KrishnaPathDaily/GitaLibraryViews.swift:280`
- `Sources/KrishnaPathDaily/VerseView.swift:252`
- `Sources/KrishnaPathDaily/VerseView.swift:269`
- `Sources/KrishnaPathDaily/DiyaRitualView.swift:195`
- `Sources/KrishnaPathDaily/Features.swift:1155`
- `Sources/KrishnaPathDaily/ContentView.swift:306`
- `Sources/KrishnaPathDaily/ContentView.swift:640`
- `Sources/KrishnaPathDaily/WallpaperMaker.swift:34`
- `Sources/KrishnaPathDaily/PrivacyPolicyView.swift:22`

These multiply by the reader's in-app text-size preference already, so passing
them through `scaledFont` would count that choice twice:

- `Sources/Shared/ScaledFont.swift:53`
- `Sources/KrishnaPathDaily/GitaLibraryViews.swift:253`
- `Sources/KrishnaPathDaily/GitaLibraryViews.swift:280`
- `Sources/KrishnaPathDaily/VerseView.swift:209`
- `Sources/KrishnaPathDaily/VerseView.swift:228`
- `Sources/KrishnaPathDaily/VerseView.swift:252`
- `Sources/KrishnaPathDaily/VerseView.swift:269`

## Georgia typography (second pass)

The first pass converted the system-font call sites. A re-audit then found the
design's second voice — `Font.custom("Georgia", …)` section headlines, the
journal-keeper's serif, verse commentary — which does not scale either:
`Font.custom(size:)` is fixed like `Font.system(size:)`. The same modifier now
exists for it:

- `.scaledCustomFont("Georgia", size, weight:italic:)` renders Georgia at the
  design size and multiplies by `DynamicTypeScale.factor`, so 89 call sites
  across 25 screen files (Home, Daily Verse, Library, Situation Finder,
  Challenge, Journal, Japa, Sadhana, Settings and the rest) now follow the
  reader's text size. English and Hindi at `.accessibility5` grow to 3.12× the
  design size with the same curve.
- The checker counts Georgia sites too. Remaining debt is **36 fixed sizes in
  16 files, every one deliberate**: display numerals (40 pt challenge score,
  64 pt streak hero, 30 pt jar-totals) which would crowd out content at
  accessibility sizes; share-card and wallpaper canvases that render at a fixed
  pixel size; the jar seal wordmark; widget faces (no reader text-size
  setting); two natively scaling `relativeTo: .body` verses that multiply by
  the user's own in-app scale; and the system engine site. `Tools/check_a11y.py`
  reports this stable total, so any new fixed-size site shows up as growth.

## VoiceOver

`Tools/check_a11y.py` fails when an icon-only button has neither visible text nor
an `accessibilityLabel`. The allowlist is now empty; the nineteen admitted
controls were audited one by one:

- Buttons that already carried a label *after* their closure (restart, end
  session, export journal, clear search, close, stop sound, pause/play) were
  false positives of the checker, which now reads trailing modifiers as part of
  the control.
- Controls that really were silent got a real label: back and close chrome,
  dismiss weekly insight, clear search, remove alarm, stop rain sound, send to
  Krishna Guide, add to the gratitude jar — each in English and Hindi, describing
  the action rather than the glyph.
- Icon-only controls smaller than 44 pt also carry `.frame(minWidth: 44,
  minHeight: 44)` and `.contentShape(Rectangle())`, so the touch target meets the
  platform minimum without moving the artwork.

## Localization and layout

- New labels are bilingual: the view's existing `isHi` where it exists, the
  string catalog (`loc(.back)`, `loc(.guideSend)`) where the control is shared.
  `Tools/check_strings.sh` stays green.
- Converted text keeps its natural height inside content-sized stacks, so growth
  pushes content down instead of clipping it. Fixed frames that could clip at
  accessibility sizes were left for the manual pass rather than guessed at.

## What is not verified

No simulator or device pass at AX4/AX5 was run in this cycle, so layout at the
largest sizes is reasoned from the constraints, not observed.
`Docs/QA_RELEASE_CHECKLIST.md` records that as an open manual check, not a pass.
