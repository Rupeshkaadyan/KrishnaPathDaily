# Krishna Path Daily — Roadmap

**Status legend:** ☐ todo · 🔄 in progress · ✅ done

---

## v1 — Core product (current)

**Goal: complete daily loop + first revenue. Ship in stages.**

| # | Item | Status | Notes |
|---|------|--------|-------|
| 1 | Expand verses to **8+ real Gita verses per mood** (80+ total, zero repeats) | ✅ | Authentic shlokas only — Sanskrit + Hindi bhavarth + English + real chapter/verse refs |
| 2 | **Free daily-verse widget** (WidgetKit, small + medium + large) | ✅ | Basic widget free for everyone; premium themes/sizes paid (DECIDED) |
| 3 | **Onboarding** — notification permission moment + daily reminder toggle | ✅ | Ties to Settings reminder toggle |
| 4 | **Paywall + StoreKit 2** | ✅ | Free forever: verses. Paid: ambient soundscapes, saved-reflection history. $4.99/mo · $29.99/yr · lifetime (~$49.99 / ₹2,499). INR pricing: ₹99/mo · ₹499/yr |
| 5 | **Ambient audio** — calm loops (AVFoundation) | ✅ | ambient loops + verse narration (deep voice) shipped in v3 |
| 6 | Accessibility pass (Dynamic Type, VoiceOver) | ✅ | Before TestFlight |

**Dropped from v1 (decided):**
- Krishna AI chat — API cost per query, no backend in v1. Revisit after launch (v2).
- Journal — SHIPPED (v1): entries, mood tags, undo-delete, export.
- iCloud sync — after launch.

**Ship order:** verses → widget → onboarding/reminder → paywall → audio → accessibility. Stage by stage, not all at once.

---

## v2 — Depth + retention (after launch)

| # | Item | Notes |
|---|------|-------|
| 1 | Journal — save reflections + mood history | SwiftData |
| 2 | Full 700 verses, all mood-tagged | 64 → 700 |
| 3 | Chanting / narration audio | Hardest AVFoundation piece: 2 independent layers, separate volumes |
| 4 | Hindi UI localization | Full app in Hindi |
| 5 | Paid widget themes | Unlock premium designs |
| 6 | Krishna AI chat | Paid, usage-limited, backend required |
| 7 | iCloud sync (optional, opt-in) | CloudKit — journal only |

---

## v3 — Reach + growth

| # | Item | Notes |
|---|------|-------|
| 1 | Android version | Kotlin/Compose, same design |
| 2 | Apple Watch app + complication | Verse on the wrist |
| 3 | iPad layout + macOS (Catalyst) | |
| 4 | Streaks + mood insights | "You felt anxious 12 days this month" patterns |
| 5 | Share cards | Beautiful verse images for WhatsApp/Instagram — every share = free marketing |
| 6 | Meditation timer with ambient sound | |

---

## Launch checklist (before App Store)

- ☐ Translation wording is our own / public domain — NOT Prabhupada "As It Is" or other copyrighted commentary
- ☐ No verse repeats across the 8 moods
- ☐ Free-vs-paid split locked (verses + widget basic free; sound/audio/history paid)
- ☐ WidgetKit verse-of-day widget (small + medium)
- ☐ Paywall + StoreKit 2 subscription flow
- ☐ Notification-permission moment in onboarding
- ☐ Dynamic Type + VoiceOver labels
- ☐ Privacy policy (fully on-device, no networking in v1)
- ☐ Apple Developer account ($99/yr)
- ☐ Re-verify App Store name "Krishna Path Daily" is free
- ☐ 5–10 TestFlight testers lined up
- ☐ Position: "Calm/Headspace for the Gita" — NOT another Gita reading app
- ☐ Never paywall scripture — the category punishes it; paywall the wellness layer

---

## Design decisions locked (do not change without Rupesh)

- Palette: cream `#F7F4EE` · charcoal `#2C2825` · taupe `#8C827A` · gold `#C5A059`
- Light mode forced, Georgia serif headings, SF Pro body
- Mood grid 4×2, SF Symbol icons, Hindi + English labels
- Verse screen: parchment background, glowing cream card, lotus divider
- NO ads — ever. Ads break the calm.
