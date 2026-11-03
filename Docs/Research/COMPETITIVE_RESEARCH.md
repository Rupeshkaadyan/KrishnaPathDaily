# Competitive research — Bhagavad Gita and daily-practice apps

Research window: November 2026. Everything below comes from store listings, published
review pages and public community threads read during this window. Where a claim could
not be checked against a primary source it is marked **unverified** and is not used to
justify a feature.

---

## 1. Direct competitors

| App | Model | Rating evidence | AI / chat | Notable |
|---|---|---|---|---|
| **10 Minute Gita** (Anish Moonka, iOS) | Free, no ads, no IAP | 4.8★ / 80 ratings (US) | No chat; reviewers say commentary and audio are AI-generated | 239 daily readings covering all 700 verses; English + Hindi; Android still closed beta |
| **Srimad Gita** (Neeta Belthan) | Free + IAP, ads on free tier | 3.4★ / 5 ratings (US) | "Ask Krishna" behind Premium | Marketing numbers do not reconcile with store listings (see §5) |
| **JKYog — Bhagavad Gita (Song of God)** | Free, no ads | 4.9★ / 314 (Play), 10K+ installs | No | Deliberately lean; offline; English + Hindi |
| **JKYog — Krishna Bhakti** | Free, no ads | 4.9★ / 4.87K (Play), 100K+ installs; 4.9★ / 799 iOS | "Ask Swamiji" (ChatGPT-based) | 8 languages, bhajans, temple, quizzes, courses, AI voice/video |
| **BBT — Bhagavad Gita As It Is** | $4.99 one-time, iOS | — | No | Named translator (Prabhupada); the credibility baseline |

### What reviewers praise

- **A daily structure that is genuinely daily.** 10 Minute Gita's strongest reviews are about the ritual, not the feature list: "I have never looked forward to have my mornings in such a meaningful way… shlokas in sanskrit… followed by a splendid commentary."
- **Layered reading** (shloka → transliteration → translation → commentary → reflection) is repeatedly named as the reason people stay.
- **Lean beats stacked.** One JKYog Song of God review: "This app is a no-nonsense app… very good explanations (without propaganda)."
- **Named commentary the reader can trust.** bhagavadgita.com's comparison makes attribution its thesis: apps that will not name whose translation they ship cannot be trusted with scripture.

### What reviewers complain about

1. **AI seams in scripture products.** 10 Minute Gita: "text commentary being out of sync with the verses, AI generated audio is terrible"; "the Sanskrit narration by the automated reader is completely off and distracting." The developer's own reply concedes early content-quality problems.
2. **Bugs in progress tracking.** Srimad Gita: "the chapters refuse to recognize completion. I'm stuck on chapter one which causes the very feelings this app seeks to dispel."
3. **Reliability and forced updates.** Krishna Bhakti: "The app functions work intermittently"; "Please avoid daily mandatory updates." AI chat that does not save queries was called out by name.
4. **Generic AI answers instead of verse references.** Vedapath's comparison of Srimad Gita: "The AI sometimes gives generic spiritual advice rather than precise verse references."
5. **Paywall and ad friction.** Category-wide reputational fault line: reviewers and indie launches alike position "no ads, no subscription" as the differentiator.

### What reviewers repeatedly request

- **Share a verse as an image or text** (JKYog Song of God review asks for exactly this; 10 Minute Gita markets it as a feature).
- **Inline word meanings for beginners**, and more Indian languages including Hinglish.
- **Human Sanskrit audio, not TTS.**
- **Offline reliability** and updates on the user's schedule.

---

## 2. Adjacent competitors (meditation, journaling, daily practice)

- Insight Timer wins on a large free library and a usable timer; its own community complains it has become "too commercialized" as paid tiers expanded.
- Headspace and Calm draw the opposite complaint: too much content, too many choices, hard to find the thing you came for ("almost stressful at first trying to find what you're looking for to calm down").
- A frequently cited (but **unverified** for this document) community claim is that a large share of meditation-app installs are abandoned within 30 days; the durable signal is the *reason*: apps that ask for a new decision every day lose people, apps with one obvious daily action keep them.
- Structural takeaway for us: the winning shape is **one obvious daily action plus depth on demand**, not a content catalogue.

---

## 3. Cross-cutting findings

1. **Trust is the product.** In a scripture app, an invented or misattributed line is not a bug, it is a betrayal. Competitors' worst reviews are about exactly that (AI commentary drift, generic AI advice, unnamed translations).
2. **The daily loop is the retention engine.** Everyone who stays describes a ritual; everyone who leaves describes a catalogue.
3. **Depth is requested, not breadth.** Word meanings, verse references and named sources are requested far more often than new content types.
4. **Sharing is organic growth that costs nothing.** Verse-as-image is the single most repeated feature request in the category.
5. **Free is a feature in this category.** The apps with the best sentiment are free or one-time; the apps with the most installs are ad-supported and the worst reviewed.

---

## 4. Where KrishnaPathDaily already differentiates

Verified in the codebase, not from marketing:

- **701 verses shipped offline**, all 18 chapters, with English and Hindi.
- **Named, public-domain sourcing** for the scripture text, and our own plain-English glosses rather than licensed commentary.
- **Word-by-word layer that refuses to guess**: a verse without a checked gloss shows an honest empty state, and a test rebuilds each new gloss from the app's own shloka.
- **Alarm that is a real AlarmKit alarm** with an honest fallback story when permission is denied.
- **Recitation that stays silent** until a licensed recording exists.
- **A daily challenge that is free**, with a deterministic share block.
- **No analytics, no ads, no account.**

## 5. Credibility note (why this matters for our positioning)

Public comparisons disagree with Srimad Gita's own marketing: its site claims a 4.8 rating from 2,450 reviews and 1M+ downloads, while store listings read 3.4★/5 ratings (US App Store) and 5K+ Play installs. A vendor-run comparison (bhagavadgita.com) states it could not reconcile those numbers and declined to rank the app. We do not repeat competitor claims we cannot verify, and we will not make claims about ourselves that a reviewer cannot check in the store.

---

## 6. Opportunity assessment against the existing app

| Candidate | Demand evidence | Differentiation | Cost | Verdict |
|---|---|---|---|---|
| **Life Situation Finder** — pick what you are in the middle of, get a short curated path of real verses plus one step | Mood picker exists but answers "how do you feel"; reviewers ask for guidance tied to *specific* verses; competitors' AI answers are criticised for being generic | High — no competitor ships a curated, offline, non-AI situation index | Low (data + one screen, no API) | **Build now** |
| Personal Gita Guide (chat) | Strong demand, but the category's worst reviews are AI drift and generic answers | Low if it is another chatbot | High — per-query inference cost, privacy surface, hallucination risk in scripture | **Not now.** `KrishnaGuideEngine` already answers from a local topic index; a paid LLM needs the owner's approval (external cost) and a citation guarantee we cannot make |
| Sanskrit learning academy | Requested (word meanings, pronunciation) | Medium | High (audio licensing, SRS engine) | Next, after gloss coverage |
| Personalised daily sadhana | Retention evidence strong | Medium — Sadhana Path already exists | Medium | Extend existing path, not a new surface |
| Personal wisdom journal | Journal exists | Low-medium | Low-medium | Fold into next wave |
| iOS experience (widgets, Siri, StandBy) | Expected, not differentiating | Medium | Low-medium | Incremental; ship one at a time |

**Selected for this cycle:** Life Situation Finder (feature), word-by-word coverage tooling and
additional verified glosses (quality), and honest documentation of what remains blocked
(licensed audio, device-only alarm steps).

## 7. Sources read

- 10 Minute Gita — App Store listing and reviews: https://apps.apple.com/us/app/10-minute-gita/id6758332047
- 10 Minute Gita — Android status page: https://tenminutegita.com/android.html
- Srimad Gita — App Store: https://apps.apple.com/us/app/srimad-gita/id6751432151
- Srimad Gita — Google Play: https://play.google.com/store/apps/details?id=com.gitachat.app.gita_chat
- Srimad Gita — own feature/marketing pages: https://www.srimadgita.com/app/features
- JKYog — Bhagavad Gita (Song of God), Play: https://play.google.com/store/apps/details?id=in.jkyog.bhagavadgita
- JKYog — Krishna Bhakti, Play: https://play.google.com/store/apps/details?id=org.jkyog.radhakrishnabhakti
- JKYog — Krishna Bhakti, App Store: https://apps.apple.com/us/app/bhagavad-gita-krishna-bhakti/id6463116386
- Independent comparison (vendor-run, factual claims checked): https://bhagavadgita.com/best-bhagavad-gita-apps
- Vedapath comparison: https://vedapath.app/blog/best-bhagavad-gita-apps-in-2026-complete-comparison-guide
- r/Meditation — "Meditation apps are overwhelming me": https://www.reddit.com/r/Meditation/comments/1ngjqay/
- r/InsightTimer — "Too commercialized?": https://www.reddit.com/r/InsightTimer/comments/1q3ubyc/
- Wirecutter, best meditation apps (Apr 2026): https://www.nytimes.com/wirecutter/reviews/best-meditation-apps/

Reddit bodies were only partially readable (login walls); Reddit is used for theme-level
signal only, never for numbers.
