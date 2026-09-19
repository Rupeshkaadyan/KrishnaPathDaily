# App Group — why it's off, and how to turn on the practice widgets

## The short version

Two widgets — **Your Practice** (streak + time invested) and **Today's Small Step** — can
show real numbers. To do that they need an App Group. **It is switched off by default**, for
the same reason Apple Health is: a capability without a matching provisioning profile can make
the build fail to sign.

The `Daily Verse` and `Today's Small Step` widgets work fully **without** an App Group, because
their content is derived from the bundle and the date. Only the *numbers* need it.

| | Default (off) | Enabled |
|---|---|---|
| `CODE_SIGN_ENTITLEMENTS` | not set | `Support/AppGroup.entitlements` |
| `SWIFT_ACTIVE_COMPILATION_CONDITIONS` | not set | `$(inherited) APP_GROUP_ENABLED` |
| `PracticeSnapshotStore.read()` | always `nil` | reads the shared snapshot |
| Your Practice widget | "Begin" state | real streak and time invested |
| Signing requirements | none | App Groups on App ID **and** both targets |

## Why it's off

A widget runs in a separate process with a separate container. It cannot read the app's own
`UserDefaults` — that is an OS rule, not a limitation of the code. Anything shared has to go
through an App Group, and an App Group is an entitlement.

An entitlement needs a provisioning profile that carries it, and that is the exact failure mode
documented in `HEALTHKIT.md`: when Xcode can't add the capability, the profile is regenerated
*without* it, the entitlement no longer matches, and **every** build fails — device, simulator,
archive — over a widget that most users never add.

So the default is off, and `PracticeSnapshotStore` compiles to functions that do nothing.

## What the widgets do without it

This is the important part: **they degrade honestly rather than lying.**

- `PracticeSnapshotStore.read()` returns `nil`.
- The Your Practice widget shows a "Begin" state — *"Every practice starts with one day."* —
  instead of a `0` that might be false. A user with a 40-day streak who saw `0` would be
  correctly furious.
- Today's Small Step is unaffected: `todaysKarmaTask()` is a pure function of the date and the
  bundled content, so it works identically either way.
- The "done today" tick simply doesn't appear, because the widget cannot know.

## Turning it on

### 1. Fix the App ID first (in the browser, not in Xcode)

Go to [developer.apple.com](https://developer.apple.com/account/resources/identifiers/list) →
**Certificates, Identifiers & Profiles** → **Identifiers** → `com.krishnapathensemble.krishnapathendaily`.

- **If it's already listed:** open it, tick **App Groups**, save. *This is an edit, not a
  creation — it does not consume one of your ten App ID slots for the week.*
- **If it isn't listed:** creating it costs a slot. If you've hit the limit, wait for the 7-day
  window to roll over. Keep Xcode from retrying in the meantime: each failed automatic-signing
  attempt can register an App ID and burn another slot.

Then, under **Identifiers → App Groups**, make sure this group exists:

```
group.com.krishnapathensemble.krishnapathendaily
```

### 2. Refresh the profile

Xcode → target **KrishnaPathDaily** → **Signing & Capabilities** → confirm **App Groups** is
listed, then do the same for the **KrishnaPathWidgets** target. Both need it: the group is only
shared where both sides declare it. If Xcode won't regenerate cleanly:

```bash
rm -rf ~/Library/MobileDevice/Provisioning\ Profiles
```

…then let it download again.

### 3. Flip the switch

Uncomment both lines in `project.yml`. They must be set on **both** the app and the widget
target — each has its own commented block:

```yaml
        CODE_SIGN_ENTITLEMENTS: Support/AppGroup.entitlements
        SWIFT_ACTIVE_COMPILATION_CONDITIONS: $(inherited) APP_GROUP_ENABLED
```

Then:

```bash
xcodegen generate
xcodebuild -scheme KrishnaPathDaily -destination 'generic/platform=iOS Simulator' build
```

### 4. Verify on a device

Add the **Your Practice** widget to the Home Screen, complete a practice, and watch it update.
The app calls `WidgetCenter.shared.reloadAllTimelines()` on every recorded completion, so this
should be immediate rather than waiting for a refresh window.

**Caveats worth knowing:**

- Simulator builds are signed ad-hoc with *empty* entitlements, so a simulator run can look
  correct even if the capability is missing. Only hardware proves it.
- If you turn App Groups on for the app **but not the widget**, the widget's `read()` will
  return `nil` and it will silently keep showing the Begin state. That failure is quiet by
  design — but check both targets.

## What is shared, and what is not

`PracticeSnapshot` is deliberately tiny — a snapshot, not a second copy of the user's data:

| Field | Source |
|---|---|
| `streakDays` | `profile.streakDays` |
| `lifetimeMinutes` | `profile.practiceMinutesLifetime` |
| `japaRoundsLifetime` | `profile.malaRoundsLifetime` |
| `reflections` | `profile.reflections` |
| `savedVerses` | `savedVerses.count` |
| `practiceDays` | `profile.practiceDays.count` |
| `todayStepDone` | `profile.lastKarmaDoneDay == today` |

**No journal text, no mood logs, no verse selections, and nothing identifying ever crosses into
the shared container.** The journal in particular stays in its own file with Complete File
Protection and never enters a group that another process can read.

It is written by `AppStore.writeSharedSnapshot()`, called from `notePractice()` — which runs on
every genuine completion. It is never called from a settings change, so toggling a switch
cannot count as a day of practice.

A snapshot older than three days is treated as absent (`PracticeSnapshotStore.read()` checks
`updatedAt`). A widget claiming a streak from a fortnight ago is a lie the user can see, so
stale data is discarded rather than displayed.

## If you decide to leave it off permanently

Nothing breaks, and nothing is lost except the real numbers. `Support/AppGroup.entitlements`
sits unused, `PracticeSnapshotStore` compiles to no-ops, and every widget still works from
bundled content and the date. The app will build and sign on any machine, for any team, with no
capability configured at all.
