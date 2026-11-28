# 3.0.0 release QA — journeys, offline, performance

This is the checklist for the release candidate. It separates what a machine proved from what a
person must still do, because a green test run is not a tested journey.

Automated coverage available today: `xcodebuild test` (230 tests) plus the CI gates
(`Tools/ci_preflight.sh`, which runs the string catalog, entitlement, privacy, audio, alarm and
accessibility gates). The `.mob` UI flows in `flows/` cover onboarding, Hindi toggle, mood variety,
the jar, journal write/reflection, learn filters, narration paywall and several regressions.

**Limitation of this pass:** `mobai-ci` is not installed on the release machine, so the flows were
not executed here. They run in CI. Anything marked *manual* below was NOT executed in this pass and
must not be reported as tested until someone runs it.

## Journeys

| Journey | Automated proof | Still manual | Notes |
|---|---|---|---|
| New-user onboarding | `flows/v2-onboarding-tour.mob`, `flows/diya-lighting.mob`; launch tests | Watch it once on a fresh install | Tour must be skippable from the first screen; no ceremony may block launch |
| Daily verse | Verse-card tests, deep-link routing tests, widget timeline tests | Read one verse in both languages | Sanskrit + Hindi + English + word-by-word render together, no clipping |
| Situation Finder | `SituationFinderTests` (refs, uniqueness, search, deep link, journal entry) | Open 3 situations, save one to the journal | Every verse must resolve; framing labelled "our reading" |
| Word-by-word learning | `Wave6WordByWordTests` — 395 glosses, all 80 mood-pool refs, rebuild, phrases, Hindi/English; `WordByWordUITests` drives the screen on an iPhone SE and attaches screenshots + hierarchy at default/AX3/AX5 | Run `-scheme KrishnaPathDailyUITests`; then tap a phrase chip at AX5 text size | UI run must pass; chips must be one full-width column, wrap not clip; tap line must show both the English and हिन्दी rows, and Previous/Next must reach the last chunk |
| Daily challenge + share | `ChallengeShare` tests, streak tests | Share to Messages once | Deterministic block, no spoilers |
| Journal saving | Journal tests + situation-journal test | Save, lock with Face ID, reopen | Entry survives relaunch; lock never blocks first open |
| Japa and Sadhana | Japa/sadhana tests, heatmap grid tests | Complete one round | Counter, haptics, Health write (if enabled) |
| Sunrise alarm | `AppStore.alarmPlatformState` tests only | **Full device checklist** — `Docs/ALARMKIT_DEVICE_CHECKLIST.md` | AlarmKit never fires in the Simulator; status is `NOT RUN` |
| Search and navigation | Gita library search tests, deep-link tests for every `kpd://` URL | Search Hindi + English, deep-link each | No dead ends; back always returns |
| Paywall and restore | Store/paywall tests | Sandbox purchase, delete app, reinstall, Restore | Restore must restore Pro without a purchase; cancellation leaves state unchanged |
| Recitation | `RecitationAvailability` + audio gate | None until a licence exists | Every chapter correctly says "no recording yet" |

## Offline, persistence, performance, battery

- **Offline:** the app makes no network calls for scripture, glosses, journal, japa or alarms. Only
  StoreKit and HealthKit touch the system. Verified by reading the sources; no networking client is
  linked. Test with Airplane Mode: today's verse, library search, situation finder and word-by-word
  must all work.
- **Persistence:** `AppStore` writes through `UserDefaults` on change, journal entries are per-day,
  and the gloss dataset is read-only from the bundle. Nothing is lost by relaunch; everything survives
  a cold start. A corrupt stored blob is treated as empty rather than crashing (decode failures fall
  back).
- **Performance:** the app ships 701 verses and 3,651 gloss chunks; the gloss store decodes once at
  launch from a ~500 KB JSON. No per-frame decoding. The heatmap and jar draw in a single Canvas
  layer. No measured frame drops were recorded in this pass; no Instruments run was performed, so no
  speed claim is made here.
- **Battery:** audio uses the shared engine with an 8 s fade on stop; no timers run in the
  background except scheduled notifications. The widgets use a 7-day pre-built timeline rather than
  frequent refreshes. Nothing in this pass changed those paths.

## Widgets and watch

- Widgets: four variants, 7-day timeline, App Group off by default (shows a start-here state rather
  than a fake zero). Verified by widget timeline tests and the widget target build.
- Watch: builds for watchOS; reads the same shared verse model. Not exercised on a physical watch in
  this pass.

## StoreKit / restore

The paywall uses StoreKit 2. Restore calls `AppStore.sync()` and then re-reads
`Transaction.currentEntitlements`; it never grants Pro from local flags outside `#if DEBUG`.
Manual test: buy in sandbox → delete app → reinstall → Restore → Pro returns. Then cancel a purchase
mid-flow and confirm nothing is unlocked.

## Sign-off rule

A row is only "tested" when its manual column was actually performed and the result recorded. This
document exists so that gap is visible rather than assumed.

## Accessibility (build 6)

| Check | Proof | State |
| --- | --- | --- |
| Icon-only controls labelled | `Tools/check_a11y.py` | pass — 0 admitted findings |
| Standard text scales | `AccessibilityTests` (4 tests) + `scaledFont` | pass |
| Display numerals stay fixed | `DynamicTypeScale.displayThreshold` | pass |
| Touch targets ≥ 44 pt | `.frame(minWidth: 44, minHeight: 44)` + `contentShape` | pass |
| Bilingual labels | `Tools/check_strings.sh` | pass |
| AX5 pass on a small iPhone, EN + HI | manual | **owed** |
| Landscape layout | manual | **owed** |

## Learning corpus (build 6)

| Check | Proof | State |
| --- | --- | --- |
| 80/80 mood-pool refs glossed | `testEveryMoodPoolVerseIsGlossed` | pass |
| Every gloss rebuilds its shloka | `testEveryGlossRebuildsItsShloka` (all 84) | pass |
| Every ref resolves to a real verse | `testEveryMoodPoolRefResolves` | pass |
| Phrase flag exact both ways (22) | `testPhraseFlagIsExact` | pass |
| Tokens pure Devanagari, clean | `testWordTokensAreDevanagariAndClean` | pass |
| English + Devanagari Hindi for all 80 | `testEveryMoodPoolVerseReadsInBothLanguages` | pass |
| Corpus reproducible from source | `Tools/check_gloss.sh` | pass — byte-identical |
| Chapter 1 complete (47/47) | dataset: 131 verses, all `shlokaVerified` | pass |
| Chapter 2 complete (72/72) | dataset: 181 verses, all `shlokaVerified`; 47 phrase chunks | pass |

