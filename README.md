<div align="center">

<img src="assets/icon/icon-256.png" width="96" alt="Krishna Path Daily app icon"/>

# 🪷 Krishna Path Daily

**A calm iOS app that gives one Krishna/Gita reflection for how you feel today.**

*Open the app → choose your mood → receive one verse. A small honest step, every day.*

`SwiftUI` · `iOS 16.1+` · `iPhone + iPad + Apple Watch` · `Widgets` · `Day & Night`

</div>

---

## 📱 Screens

| Home | Mood Picker | Verse |
|:---:|:---:|:---:|
| ![Home](assets/screens/03-home.jpg) | ![Mood Picker](assets/screens/04-moodpicker.jpg) | ![Verse](assets/screens/05-verse.jpg) |

| Gita Library | Japa Mala | Guided Meditation |
|:---:|:---:|:---:|
| ![Library](assets/screens/06-library.jpg) | ![Mala](assets/screens/08-mala.jpg) | ![Guided](assets/screens/09-guided.jpg) |

| Meditation | Journal | Profile |
|:---:|:---:|:---:|
| ![Meditation](assets/screens/10-meditation.jpg) | ![Journal](assets/screens/11-journal.jpg) | ![Profile](assets/screens/12-profile.jpg) |

## ✨ The ritual

1. **Open the app** — a warm wallpaper, a greeting, today's intention. No clutter.
2. **Pick how you feel** — 12 moods, from Sad and Angry to Peaceful and Excited.
3. **Receive one reflection** — a real Gita verse in Sanskrit, Hindi + English, with a plain-life meaning and one practical step for the day.

No accounts. No ads. No endless scrolling. One calm moment.

## 🧘 What's inside

- **12 moods → 60+ curated verses** — each with Sanskrit shloka, Hindi, English, real-life meaning and a small daily action
- **Full Gita library** — all 18 chapters, 701 verses, searchable (Sanskrit, transliteration, English), with chapter intros and a journey map of what you've explored
- **Japa Mala** — a real 108-bead counter with haptics, daily and lifetime rounds
- **Guided meditations** — 5/10/15-minute narrated sessions over ambient sound
- **16 ambient sounds** — Krishna flute, temple bells, rain, river, tanpura and more, layerable with narration
- **Daily rituals** — verse of the day, daily intention (sankalpa), one small karma task, gratitude jar
- **Breathing + streaks** — paced breathing with Live Activity on the Lock Screen, streak milestones, streak freeze so one missed day never resets you
- **Journal** — free writing, mood tags, undo-delete, export
- **Home-screen widgets** — daily verse and mala counter, day & night styles
- **Apple Watch app** — today's verse and breathing from the wrist
- **Siri + quick actions** — "Hey Siri, I'm feeling sad", long-press shortcuts, Spotlight search
- **Hindi + English** — full interface in both languages
- **Day & Night themes** — follow the system, or choose manually; alternate day/night app icons
- **100% on-device** — no account, no analytics, no tracking. [Privacy policy](PRIVACY_POLICY.md)

## 🎨 Design language

- **Warm cream** day background `#F7F4EE` · deep warm **night**
- **Warm charcoal** text `#2C2825` · **accent gold** `#C5A059`
- Soft pastel mood-card tints, Georgia serif headings, SF Symbols
- One focal point per screen — if it doesn't add calm, it doesn't ship

## 🛠 Tech

- **SwiftUI** (iOS 16.1+), **WidgetKit** extension, **watchOS 9** companion app
- **AVFoundation** audio engine — independent narration + ambient layers
- **StoreKit 2** — verses and journal are free forever; Pro unlocks sound layering, long sessions, unlimited collections
- **StoreKit-free core** — all content ships in the bundle, fully offline
- **XcodeGen** for project generation, **XCTest** unit suite (45 tests) over verse data, mala, streaks and store logic

```bash
brew install xcodegen
xcodegen generate
open KrishnaPathDaily.xcodeproj   # ⌘U runs the test suite
```

## 🗺 Roadmap

See [ROADMAP.md](ROADMAP.md) — v1 complete. Next: App Store screenshots, launch checklist.

## ⚠️ License & permissions

**This is NOT open source.**

All rights reserved © 2026 Rupesh Kadyan.

You may **not** copy, modify, distribute, or use any part of this code, design, or content without **written permission** from the author.

Want to use something from here? **Ask first:** [rupeshjat5@gmail.com](mailto:rupeshjat5@gmail.com)

---

<div align="center">

*Built with patience, for calm.*

</div>
