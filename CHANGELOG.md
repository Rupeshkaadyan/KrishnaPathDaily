# Changelog

Releases are recorded here by version. Dates are the date the work landed on `main`.

## The learning screen's accessibility contract, driven on a device (3.0.0, build 9)

- The word-by-word screen was audited against the learning requirements and no
  gap needed a fix: chips use semantic text styles only (no fixed point sizes),
  every Devanagari, IAST and meaning line wraps with `fixedSize(horizontal:
  false, vertical: true)`, and at accessibility sizes the grid degrades to one
  full-width column by a tested rule. A phrase wears a printed tag
  ("phrase · 2 words") and a stronger border; a single word wears none.
- What was missing was proof in one place, so
  `testChipAccessibilityContractForWordsAndPhrases` now drives 9.23 on an
  iPhone SE and asserts: each of the two phrase chips names itself and its word
  count in the label, each of the six word chips never claims to be a phrase,
  both kinds expose their gloss as the value, both are buttons, and the gloss a
  chip announces is the exact text the tap reveals.
- Existing UI checks stay in the run and pass with it: phrase-vs-word styling and
  no clipping at default, AX3 and AX5 type; both language rows for the tapped
  chunk, tagged and in Devanagari; Previous/Next walking all eight chunks and
  stopping at both ends; a bottom chip revealing its gloss with no extra
  scrolling; the accessibility tree hiding decorative tags and chevrons; and the
  unglossed-verse shared-word card.
- Verified: 277 unit tests, 7 UI tests, all passing. iOS, watchOS and widget
  Release builds pass. Screenshots from the run show the two phrase tags, the
  plain word chips, and the English + Hindi rows under the tapped chunk.

## The 80-verse corpus audited against its own source (3.0.0, build 8)

- Re-ran the whole mood-pool corpus against `GitaLibrary.swift` verse by verse:
  all 80 refs resolve to a real verse, all 80 carry a gloss, every gloss is
  `shlokaVerified`, and every chunk rebuilds its shloka letter for letter. No
  missing verse, no leftover legacy gloss, no duplicate id and no empty meaning
  was found, so no corpus text changed.
- Closed the one gap the existing checks left: rebuilding the Devanagari proves
  the letters but not the transliteration, so a chunk could pair the right
  Devanagari with a neighbour's IAST and still pass. `testEveryGlossRebuildsItsTransliteration`
  now rebuilds the IAST of every gloss against the library's own transliteration
  (the documented editor's reading at 2.64 excluded by name, as the generator
  does). `testEveryMoodPoolTokenIsPrintedInOrder` proves each of the 80 verses'
  chunks sits in its shloka, in order, exactly as spelled — so a chunk cannot
  hide an invented sandhi split.
- Phrase flags hold in both directions over the corpus: 109 chunks span words and
  say so, and no single-word chunk claims to be a phrase. 21 of those phrases
  live in mood-pool verses.
- Suite: 277 unit tests, 0 failures. iOS, watchOS and widget Release builds
  succeed. `Tools/check_gloss.sh` confirms the shipped corpus is reproducible
  from `GitaLibrary.swift` + `Tools/gloss/pool.tsv`.

## A word in any verse finds the meaning it already has (3.0.0, build 7)

- An unglossed shloka used to be a dead end: 395 verses read word by word, and
  the rest said "not ready yet" even when the reader was looking at `कर्म` or
  `सर्वे`, words the app has already translated a hundred verses away. The
  section now offers those words for the verse in front of you — tap one and read
  the meaning it already carries, under the verse where that gloss was checked
  ("Seen in Chapter 2 · Verse 47").
- Nothing new is authored for this. `LemmaGlossIndex` is derived from the gloss
  tokens of shloka-verified verses only, keyed on the exact printed Devanagari:
  no sandhi is split, a phrase chunk is indexed whole, its inner "words" are not
  invented, empty glosses are skipped, and a verse is cited once per word.
  Normalisation forgives only presentation — dandas, spacing, zero-width
  joiners — never a letter.
- Chapter 11, verse 32 is the worked example: no gloss of its own, yet it prints
  `श्रीभगवानुवाच`, `त्वां`, `न` and `सर्वे`, each citable. The copy says these
  meanings come from elsewhere; it never claims the verse is glossed.
- Verified by 23 new unit tests (every entry must match a token of a verified
  verse exactly, every citation must resolve to a real GitaLibrary verse that
  prints that word, unverified and empty-meaning tokens can never be cited) and a
  UI test that opens 11.32, taps one of its known words and asserts the citation
  appears. Free, like the rest of basic word meanings.

## Tapping a chunk shows its meaning (3.0.0, build 6)

- Fixed on a compact device: the selected chunk's bilingual block opened below
  the chip grid, so tapping a chunk near the bottom of the screen asked for a
  meaning the reader had to scroll to find. The block now reveals itself: the
  English and Hindi rows are scrolled clear of the floating tab bar the moment a
  chunk is selected, and again on every Previous/Next step. Nothing else moved —
  same styling, same data, still free.
- The reveal is asked of whichever scroll view hosts the section (four screens
  do), so no call site changed: the block reports its own frame and asks to be
  brought into view, retrying briefly while a freshly inserted block settles —
  the largest text sizes lay out slower than one run loop.
- Verified on an iPhone SE (375×667) at default, AX3 and AX5: after tapping the
  last chip with no further scrolling, both gloss rows are on screen, inside the
  window and above the tab bar; stepping back keeps the previous chunk's rows on
  screen with the counter following. One UI test asserts this at all three sizes
  and attaches the screenshots plus accessibility dumps.

## Word-by-word verified on a device (3.0.0, build 6)

- The learning screen is now checked on a running app, not only in the unit
  suite. A new `KrishnaPathDailyUITests` target (its own scheme, deliberately out
  of CI's default test action) drives Home → More → Gita Library → search → verse
  detail on an iPhone SE simulator (375pt, the compact case) and captures
  screenshots plus accessibility-hierarchy dumps at default, AX3 and AX5 type.
  Evidence covers: word chips without a tag versus phrase chips tagged
  `phrase · 2 words` with a stronger border, all three lines inside the chip and
  no chip crossing the screen edge or overlapping another; the tapped-chunk block
  with **English and हिन्दी rows both present** for the same chunk, no empty row,
  and the "printed as one chunk" note; Previous/Next stepping 1 → 8 with the
  counter correct at every step and both ends disabled; and a single full-width
  column at accessibility sizes with every chip still complete.
- The device run found a real defect the unit tests could not see: each chip was
  exposed to assistive technology **twice** (a Button and a combined wrapper
  around it), which doubled the element count and read the whole chip again, and
  the decorative phrase tag leaked as a separate element. Fixed in
  `WordByWordView` by moving the accessibility element off the button wrapper and
  onto the chip's label content, so one chip is one element carrying its own
  label, value and hint. No visual change.
- The UI tests are contract tests: they find chips by their own accessibility
  labels, assert the phrase tag is inside the chip element rather than beside it,
  and fail on any chip outside the window or overlapping a neighbour.
  4 UI tests pass, 252 unit tests still pass, iOS Release, watchOS and the widget
  extension build.

## Word-by-word learning UX (3.0.0, build 6)

- Chips now say what they are. A chunk the shloka prints as several words wears a
  visible tag (`phrase · 2 words` / `पद · 2 शब्द`), a stronger border and a deeper
  fill; a single word carries no tag, so the difference is printed rather than
  inferred from chip width. Devanagari, IAST and the meaning all wrap inside the
  width each chip is given, so nothing is clipped on a small screen.
- The tapped-chunk line presents **both languages at once** — an `English` row and
  a `हिन्दी` row, each tagged — so the two glosses can be compared instead of
  being read one app-language at a time. A missing Hindi gloss closes its row
  rather than printing an empty one, and long meanings wrap.
- New free learning interaction: **Previous / Next** chunk controls walk the verse
  one printed chunk at a time, stopping at both ends, with an `n / total` counter.
  The counter, both language rows and the step controls are basic learning and
  remain ungated (`WordByWordAccess`); only study mode's recall practice is Pro.
- Accessibility: every chip is one element with a label naming the Devanagari, the
  IAST and — for a phrase — how many words it covers, a value carrying the gloss
  (or "meaning hidden"), and a hint naming the action. The decorative phrase tag
  and the chevron glyphs are hidden from assistive tech, and the selected chip is
  announced as selected.
- Dynamic Type: at accessibility text sizes the chip wrap degrades to one
  full-width column (`WordByWordChipsLayout`), a named and tested decision, so a
  chunk at 3x type keeps all three lines instead of colliding or clipping.
- Tests added: word-versus-phrase chips over the whole corpus (109 phrases), chip
  accessibility labels/values/hints, Hindi and English chip rendering plus a long
  gloss carried whole, bilingual rows with no orphaned Hindi row, step-through
  walking every chunk and stopping, layout degradation across all twelve text
  sizes, and the free/Pro boundary. 252 tests pass; no existing test weakened.

## Chapter 9 glossed (3.0.0, build 6)

- Raja Vidya Raja Guhya Yoga is glossed end to end: all **34 verses** of chapter 9
  read word by word, and the corpus grows from 367 to **395 verses**. Every entry
  is `shlokaVerified`; the chapter's **329 printed chunks** rebuild its shlokas
  exactly, and 9 of them are multi-word chunks glossed as phrases.
- 264 chunk meanings were authored for the 28 verses that were not already in the
  corpus; 9.22, 9.26, 9.27, 9.29, 9.31 and 9.34 already carried mood-pool glosses
  and were reused verbatim. Corpus totals: 3,651 chunks, 109 phrases.
- Two source defects were repaired rather than worked around. 9.23's
  transliteration welded `ye.apyanyadevatābhaktā` across the printed boundary
  `येऽप्यन्यदेवता भक्ता`, which left one fewer transliterated chunk than the shloka
  has; the missing space was restored. 9.20 split `सुरेन्द्रलोकम् अश्नन्ति` with a
  line-break hyphen that also swallowed the final `म्` (`सुरेन्द्रलोक-` /
  `मश्नन्ति`); the letters were restored and the hyphen dropped.
- Tests added: chapter-9 integrity (34 verses, verified, both languages, 329
  chunks, 9 phrases), corpus totals 395 and 109, chapter-9 token counts. The
  negative "unglossed verse" assertion moved to chapter 10. No gate was lowered.

## Chapter 8 glossed (3.0.0, build 6)

- Aksara Brahma Yoga is glossed end to end: all **28 verses** of chapter 8 read
  word by word, and the corpus grows from 340 to **367 verses**. Every entry is
  `shlokaVerified`; the chapter's **275 printed chunks** rebuild its shlokas
  exactly, and 11 of them are multi-word chunks glossed as phrases.
- 264 chunk meanings were authored for the 27 verses that were not already in
  the corpus; 8.14 already carried a mood-pool gloss and was reused verbatim.
  Corpus totals: 3,387 chunks, 102 phrases.
- Two source defects were repaired rather than worked around. 8.9's Devanagari
  was hyphenated across line breaks with the final `म्` missing
  (`पुराणमनुशासितार-`, `धातारमचिन्त्यरूप-`) while the transliteration carried the
  full words; the letters were restored and the hyphens dropped. 8.7's
  alternative reading `(orसंशयम्)` and the stray transliteration fragment
  `orsaṃśayama` that had leaked onto the start of 8.8 were removed, since that
  note is not shloka text.
- Tests added: chapter-8 integrity (28 verses, verified, both languages, 275
  chunks, 11 phrases), corpus totals 367 and 102, chapter-8 token counts. The
  negative "unglossed verse" assertion moved to chapter 9. No gate was lowered.

## Chapter 7 glossed (3.0.0, build 6)

- Jnana Vijnana Yoga is glossed end to end: all **30 verses** of chapter 7
  (the chapter's full length, not the 47 of chapter 6) read word by word, and the
  corpus grows from 311 to **340 verses**. Every entry is `shlokaVerified` and
  the chapter's **292 printed chunks** rebuild its shlokas exactly; 10 of them
  are sandhi-welded multi-word chunks and are glossed as phrases.
- 282 chunk meanings were authored for the 29 verses that were not already in
  the corpus; 7.16 already carried a mood-pool gloss and was reused verbatim.
  Devanagari, IAST and grouping still come from `GitaLibrary.swift` through
  `Tools/gloss_build.py`; only the Hindi and English are authored, in
  `Tools/gloss/pool.tsv`. Corpus totals: 3,123 chunks, 91 phrases.
- One source correction, forced by the generator's exact-reconstruction refusal:
  7.22's transliteration printed `kāmānmayaivavihitānhi` where the Devanagari
  prints two chunks (`कामान्मयैव विहितान्हि`). The space was restored so the
  transliteration matches the printed shloka, rather than relaxing the check.
- Tests added: chapter-7 integrity (30 verses, verified, both languages, 292
  chunks, 10 phrases), corpus totals 340 and 91, chapter-7 token counts. The
  negative "unglossed verse" assertion moved to chapter 8. No gate was lowered.

## Mood-pool corpus verified complete (3.0.0, build 6)

- This cycle was an audit, not an authoring pass: the reference list was
  enumerated from its source of truth, every `GitaVerse` literal in
  `Sources/Shared/GitaVerses.swift` (80 distinct verses across 16 chapters), and
  each ref was cross-checked against `Resources/Data/word-by-word-starter.json`.
  Zero are missing: all 80 resolve, all 80 are `shlokaVerified`, all carry
  non-empty Devanagari, Hindi and English, and together they hold 710 chunks and
  21 phrase chunks. The full corpus is 311 verses, 2,841 chunks, 82 phrases.
- The 12 legacy word-level glosses kept in `Docs/Reference/word-by-word-starter.json`
  all survive as verified chunk entries (18.66, 2.63, 2.47, 2.14, 6.5, 2.48,
  9.27, 18.65, 2.20, 3.19, 3.35, 6.40), so no shipped verse depends on the old
  format.
- Documentation corrected where it still quoted the pre-chapter-3 corpus (84
  verses, 758 chunks, 22 phrases): `RELEASE_FACTS.md`,
  `Docs/QA_RELEASE_CHECKLIST.md` and the roadmap checklist now state 311 verses,
  2,841 chunks and 82 phrases. No code, data, test or gate changed; every gate
  was re-run to confirm the shipped state.

## Chapter 6 glossed (3.0.0, build 6)

- Dhyana Yoga now reads word by word end to end: all **47 of 47** verses of
  chapter 6 are glossed, and the corpus grows from 281 to **311 verses**.
  Every chapter-6 entry is `shlokaVerified` — its 420 printed chunks
  rebuild the shloka exactly — with Devanagari, IAST and sandhi grouping derived
  from `GitaLibrary.swift` and only the Hindi and English meanings authored in
  `Tools/gloss/pool.tsv`.
- 266 chunk meanings were authored for the 30 verses that were not already in
  the corpus; the 17 chapter-6 verses the mood pool already carried were reused
  unchanged. 11 chapter-6 chunks are print-welded forms; each is
  glossed as the phrase it is. Corpus phrase total: 82.
- The degenerate-gloss gate is back at four chunks for the whole corpus, with
  5.17 named as the single verse-scoped exception because the source prints it
  as three long sandhi lines; its three chunks are still proven to rebuild its
  shloka by the corpus-wide reconstruction test. A chapter-6 integrity test
  walks all 47 verses — presence, verification, both languages, the
  420-chunk total and the 11 multi-word chunks.

## Chapter 5 glossed (3.0.0, build 6)

- Karma Sannyasa Yoga now reads word by word end to end: all **29 of 29**
  verses of chapter 5 are glossed, and the corpus grows from 256 to **281
  verses**. Every chapter-5 entry is `shlokaVerified` — its 260 printed chunks
  rebuild the shloka exactly — with Devanagari, IAST and sandhi grouping derived
  from `GitaLibrary.swift` and only the Hindi and English meanings authored in
  `Tools/gloss/pool.tsv`.
- 232 chunk meanings were authored for the 25 verses that were not already in
  the corpus; 5.8, 5.26, 5.28 and 5.29 already carried mood-pool glosses and were
  reused unchanged. 5.17 is printed as three long welded lines, so it is glossed
  as three phrase-ish chunks rather than split into words the verse does not
  print; the corpus phrase total is 75.
- `Tools/check_gloss.sh` still regenerates the whole file byte for byte, and a
  chapter-5 integrity test walks all 29 verses — presence, verification, both
  languages, the 260-chunk total and the 2 multi-word chunks. The negative
  unglossed-verse test moved from 5.1 to 6.1 rather than being dropped.

## Chapter 4 glossed (3.0.0, build 6)

- Jnana Karma Sannyasa Yoga now reads word by word end to end: all **42 of 42**
  verses of chapter 4 are glossed, and the corpus grows from 218 to **256
  verses**. Every chapter-4 entry is `shlokaVerified` — its 377 printed chunks
  rebuild the shloka exactly — with Devanagari, IAST and sandhi grouping derived
  from `GitaLibrary.swift` and only the Hindi and English meanings authored in
  `Tools/gloss/pool.tsv`.
- 342 chunk meanings were authored for the 38 verses that were not already in
  the corpus; 4.7, 4.8, 4.36 and 4.39 already carried mood-pool glosses and were
  reused unchanged. Seventeen chapter-4 chunks are print-welded forms
  (`प्रोक्तवानहमव्ययम्`, `भूतानामीश्वरोऽपि`, `विद्ध्यकर्तारमव्ययम्`); each is
  glossed as the phrase it is, so no word boundary is invented. Corpus phrase
  total: 73.
- `Tools/check_gloss.sh` still regenerates the whole file byte for byte, and a
  chapter-4 integrity test walks all 42 verses — presence, verification, both
  languages, the 377-chunk total and the 17 phrase chunks. The unglossed-verse
  negative test moved from 4.1 to 5.1 rather than being dropped.

## Chapter 3 glossed (3.0.0, build 6)

- Karma Yoga now reads word by word end to end: all **43 of 43** verses of
  chapter 3 are glossed, and the corpus grows from 181 to **218 verses**. Every
  chapter-3 entry is `shlokaVerified` — its 382 printed chunks rebuild the
  shloka exactly — with the Devanagari, IAST and sandhi grouping derived from
  `GitaLibrary.swift` and only the Hindi and English meanings authored in
  `Tools/gloss/pool.tsv`.
- 332 chunk meanings were authored for the 37 verses that were not already in
  the corpus; the six chapter-3 verses the mood pool already carried kept their
  existing glosses, so no meaning was written twice. Ten chapter-3 chunks are
  sandhi-welded forms the shloka prints as one (`कर्मणामनारम्भान्नैष्कर्म्यं`,
  `वर्त्मानुवर्तन्ते`); they are glossed as the phrases they are, never split
  into words the verse does not print. The corpus now carries 57 phrase chunks.
- `Tools/check_gloss.sh` still regenerates the whole file byte for byte, and a
  new test walks all 43 chapter-3 verses — each must be present, verified,
  glossed in both languages, and together they must total the 382 chunks the
  shlokas print.

## 80-verse learning corpus complete (3.0.0, build 6)

- The premise the free learning layer rests on is now true for every verse the
  mood picker can offer: all **80 of 80** mood-pool references read word by
  word, in Hindi and English, with the Devanagari chunk, the printed IAST and a
  meaning in our own words. The corpus is 181 verses and every entry is
  `shlokaVerified` — its chunks rebuild the shloka exactly — so there are no
  legacy glosses left to migrate.
- `Tools/check_gloss.sh` proves it rather than asserting it: the shipped JSON is
  regenerated from `GitaLibrary.swift` + `Tools/gloss/pool.tsv` and must match
  byte for byte. The tests make the same claims from the other side — all 80
  refs resolve to real verses with a gloss, the tokens rebuild each shloka, the
  phrase flag is exact in both directions (47 chunks), and Hindi renders in
  Devanagari, falling back to English only when a gloss has none.
- Chips came in for a readability pass: larger Devanagari, calmer IAST and
  meaning lines, a fourth meaning line before truncation, and a phrase chip now
  tells VoiceOver how many words it covers. The wrap layout measures each chip
  inside the width it is given, so at the largest text sizes a long chunk wraps
  instead of running off the edge of the screen.

## Chapter 2 glossed (3.0.0, build 6)

- Chapter 2 now reads word by word end to end: all **72 of 72** verses of
  Sankhya Yoga are glossed in the verified format, and the corpus grows from
  131 to **181 verses** (47 + 72 across the first two chapters plus the 62
  further glossed verses). Every chapter-2 entry is `shlokaVerified`; its
  chunks rebuild the shloka exactly, derived from `GitaLibrary.swift` by
  `Tools/gloss_build.py`, with only the Hindi and English meanings authored in
  `Tools/gloss/pool.tsv`.
- The phrase-chunk guard moves with the data: the corpus now carries 47 phrase
  chunks (10 chapter-1 + 25 chapter-2 + 12 other verses), each one re-verified
  against its shloka, and the store test states the new totals.

## Chapter 1 glossed (3.0.0, build 6)

- The corpus grows from 84 to **131 verses** — all 47 verses of chapter 1,
  Arjuna Vishada Yoga, now read word by word, authored directly from the same
  verified format. Every chapter-1 entry is `shlokaVerified` and rebuilds its
  shloka exactly; `Tools/check_gloss.sh` gates the whole corpus.
- Two real defects in the Gita text data were found on the way and fixed at the
  source, not around: 1.19's editor's note "(or लोव्यनु)" is now dropped from
  the transliteration like its Devanagari already was, and 1.21's
  transliteration no longer carries the line that belongs to 1.20
  ("hṛṣīkeśaṃ tadā vākyamidamāha mahīpate"), which the Devanagari of both
  verses always printed correctly.

## Corpus verification (3.0.0, build 6)

- The 80-verse learning corpus is proven reproducible, not just present.
  `Tools/check_gloss.sh` regenerates `Resources/Data/word-by-word-starter.json`
  from `GitaLibrary.swift` and `Tools/gloss/pool.tsv` and fails if a single byte
  differs, so a hand-edited gloss or a changed shloka cannot ship unverified.
  It runs in `Tools/ci_preflight.sh`. The shipped file regenerates byte-for-byte.
- Three new tests close the gaps in the corpus claims: the phrase flag is exact
  in both directions (22 phrase chunks, nothing else claims to be one), every
  token is pure Devanagari with no stray whitespace and a meaning that is not the
  word or its transliteration, and all 80 mood-pool refs carry non-empty English
  and Devanagari Hindi for every chunk.

## 3.0.0 — build 6 (accessibility and Dynamic Type)

- Text honours the reader's text size. `Sources/Shared/ScaledFont.swift` scales
  586 design point sizes through a monotonic curve — identical at the default
  setting, 3.12× at the largest accessibility size — across app, watch and
  widgets. Display numerals at 32 pt and above stay fixed by design.
- Six icon-only controls gained real VoiceOver labels (back, close, dismiss
  insight, clear search, remove alarm, stop rain, send, add gratitude) and
  sub-44 pt ones gained a 44 pt touch target. The accessibility allowlist went
  from nineteen admitted findings to zero.
- The icon-only audit no longer misses a label written after the button closure,
  and `AccessibilityTests` guard the curve: identity at the default, growth at
  every step, no shrinking.
- `Docs/ACCESSIBILITY.md` records the policy, the deliberate exceptions, and the
  one check still owed: an on-device pass at the largest text size.

## 3.0.0 — build 5 (release hardening)

### Added
- **Alarm verification gate** — `Tools/check_alarm_kit.py` cross-checks the usage string, the AlarmKit
  entitlement file, the device checklist status and the code's own claim, and fails when they
  disagree. The alarm screen now says plainly that the ring is unverified until hardware testing
  passes; `Docs/ALARMKIT_DEVICE_CHECKLIST.md` is the exact physical-iPhone procedure.
- **Recitation licensing gate** — `Tools/Audio/recitation_manifest.json` (all 18 chapters) plus
  `Tools/Audio/check_recitation.py`: a recording can only ship with a narrator, licence, source,
  permission date, duration and sha256, and an unlicensed file in the tree fails the build.
  `Docs/AUDIO_LICENSING.md` documents both audio libraries and the attribution format.
- **Accessibility gate** — `Tools/check_a11y.py` fails on an icon-only button without a VoiceOver
  label (debt admitted in `Tools/a11y-allowlist.txt`) and reports Dynamic Type debt per file.
- **Release QA checklist** — `Docs/QA_RELEASE_CHECKLIST.md` maps every journey to its automated
  proof and to the manual step a person still has to perform.

### Changed
- Sunrise alarm screen shows the unverified-on-device disclosure.
- The daily challenge share button now has a VoiceOver label.
- Build number 4 → 5.

## Unreleased

### Added
- **The 80-verse learning corpus is complete** — every verse the mood picker can
  surface now reads word by word, 84 glossed verses in all. Each one is verified: its
  chunks rebuild the shloka exactly, and a test now enforces that for the whole set
  rather than a sample. The 12 older word-level glosses were rebuilt in the chunk
  format, so nothing in the dataset claims Devanagari it cannot reproduce.
- **Hindi word meanings** — each chunk carries a Hindi gloss as well as an English
  one, and the section follows the app language instead of always showing English.
- **Tap a chunk to read it whole** — long phrases wrap inside a chip, so tapping one
  shows its transliteration and full meaning on one line, with a note when the chunk
  covers more than a single word. Free.
- **Chunked word-by-word glosses** — sandhi-joined shlokas are glossed chunk by chunk
  rather than with an invented word split. The format now carries the whole corpus
  (84 verses, every reachable mood-pool verse), and each entry is re-checked against
  the shloka.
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
- Word-by-word chips use Dynamic Type text styles and scale with the reader's text
  size; widths are `@ScaledMetric` instead of fixed points.
- Gloss data is now generated from the app's own Gita text by `Tools/gloss_build.py`
  from `Tools/gloss/pool.tsv`, so a mistyped shloka cannot ship.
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
