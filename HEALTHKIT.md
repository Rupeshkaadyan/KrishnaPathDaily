# Apple Health (Mindful Minutes) — why it's off, and how to turn it on

## The short version

The app can write completed practices to Apple Health as Mindful Minutes. **This is
switched off by default**, because it is the only feature in the app that can make the
build fail to sign.

Turning it on is two uncommented lines in `project.yml` — but *only* after the
HealthKit capability exists on your App ID. Do them in that order.

| | Default (off) | Enabled |
|---|---|---|
| `CODE_SIGN_ENTITLEMENTS` | not set | `Support/KrishnaPathDaily.entitlements` |
| `SWIFT_ACTIVE_COMPILATION_CONDITIONS` | not set | `$(inherited) HEALTHKIT_ENABLED` |
| `HealthKitManager` | no-op stub | real implementation |
| Signing requirements | none | HealthKit capability on App ID + profile |

## Why it's off

HealthKit is the one thing here that needs a provisioning profile change, not just code.
The `com.apple.developer.healthkit` entitlement has to be present on the App ID *and*
included in the provisioning profile.

With automatic signing, Xcode tries to add that capability to the App ID for you. When it
can't — most commonly because the developer account has spent its App ID quota for the
week — you get:

```
Communication with Apple failed.
Your maximum App ID limit has been reached. You may create up to 10 App IDs every 7 days.

Provisioning profile "iOS Team Provisioning Profile:
com.krishnapathensemble.krishnapathendaily" doesn't include the HealthKit capability.
```

That second line is the fatal one: the profile no longer matches the entitlement you asked
for, so **every** build fails — device, simulator, archive, CI — for a feature most people
would never have noticed. A nice-to-have should never be able to block a build, so the
default is off and the code compiles to a no-op.

## Turning it on

### 1. Fix the App ID first (in the browser, not in Xcode)

Go to [developer.apple.com](https://developer.apple.com/account/resources/identifiers/list) →
**Certificates, Identifiers & Profiles** → **Identifiers** → `com.krishnapathensemble.krishnapathendaily`.

- **If it's already listed:** open it, tick **HealthKit**, save. *This is an edit, not a
  creation — it does not consume one of your ten App ID slots for the week.*
- **If it isn't listed:** you have to create it, which does cost a slot. If you've hit the
  limit, wait for the 7-day window to roll over. Restrain Xcode from retrying in the
  meantime: every failed automatic-signing attempt can register an App ID and burn another
  slot, which is how a single missing capability turns into a locked account.

While you're there, check for stray App IDs from those failed attempts
(`com.krishnapathensemble.*` that you don't recognise). They're safe to delete.

### 2. Refresh the profile

In Xcode → target **KrishnaPathDaily** → **Signing & Capabilities**. Xcode should regenerate
the managed profile with the capability now included. If it doesn't, delete the local copy:

```bash
rm -rf ~/Library/MobileDevice/Provisioning\ Profiles
```

…then let Xcode download it again.

### 3. Flip the switch

Uncomment both lines in `project.yml` (target `KrishnaPathDaily` → `settings` → `base`):

```yaml
        CODE_SIGN_ENTITLEMENTS: Support/KrishnaPathDaily.entitlements
        SWIFT_ACTIVE_COMPILATION_CONDITIONS: $(inherited) HEALTHKIT_ENABLED
```

Then regenerate and build:

```bash
xcodegen generate
xcodebuild -scheme KrishnaPathDaily -destination 'generic/platform=iOS Simulator' build
```

### 4. Verify on a device, not a simulator

`HKHealthStore.isHealthDataAvailable()` returns **false** in the simulator and Health has no
app there to inspect, so the simulator can't tell you whether this works. The real check:

- Build to a physical iPhone.
- Complete a meditation — the permission prompt should appear *then*, not at launch.
- Health app → Browse → **Mindful Minutes** → confirm the session is listed and attributed
  to Krishna Path Daily.

**One caveat worth knowing:** simulator builds are signed ad-hoc with *empty* entitlements,
so a simulator run will look like it works even if the entitlement is missing. Only hardware
proves it.

## What the feature does and doesn't do

- **Writes only.** Permission is requested for `toShare` and nothing else. The app asks to
  save Mindful Minutes and never to read anything back.
- The weekly practice total shown in the app is computed from the app's own local records,
  not from Health — so the "all of this stays on your device" promise stays literally true.
- Duration is guarded to between 0.5 and 180 minutes. A backgrounded timer or a clock change
  can't write a nonsense sample.
- The prompt is deferred to the moment a practice actually finishes. A permission dialog
  before the user has seen the app work is how you get a reflexive "Don't Allow".

## Where it's wired in

| Call site | Practice |
|---|---|
| `Features.swift` — `complete()` | timed meditation / breathing session |
| `JapaMalaView.swift` — `tapBead()` | a completed 108-bead mala round |
| `DiyaRitualView.swift` | the morning diya ritual |

All three call `HealthKitManager.shared`, which is the same symbol whether the flag is on or
off — the stub exists so no call site has to be conditional.

## If you decide to leave it off permanently

Nothing breaks. The feature is simply absent, and the two `NSHealth*UsageDescription` strings
in `project.yml` sit unused in the built `Info.plist` — inert, and harmless to App Review.
If you'd rather remove them too, delete both keys from the `info.properties` block; they are
only meaningful when `HEALTHKIT_ENABLED` is on.
