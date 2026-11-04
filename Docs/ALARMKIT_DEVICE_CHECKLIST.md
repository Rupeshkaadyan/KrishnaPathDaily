# AlarmKit device checklist — physical iPhone only

AlarmKit does not fire in the Simulator, and no part of this checklist can be automated or
inferred from a green build. Until every pass criterion below is recorded on hardware, the app
reports the alarm as unverified (`AlarmVerification.isDeviceVerified == false`) and no doc may say
it works. `Tools/check_alarm_kit.py` fails the build if this status line and the code disagree.

**DEVICE VERIFICATION: NOT RUN**

Change that line to `PASS` only when every row of the record table is filled from one device run, and
flip `AlarmVerification.isDeviceVerified` in the same commit. `FAIL` is a valid, useful state: record
which row failed and keep the status at `FAIL` until a rerun passes.

## 0. Prerequisites (human-only, one time)

| # | Step | Done when |
|---|------|-----------|
| 0.1 | Apple Developer portal → Identifiers → the app's App ID → Additional Capabilities → enable **AlarmKit** | The capability shows enabled on the App ID |
| 0.2 | Regenerate/download the provisioning profile so the capability is in it (Xcode → Settings → Accounts → Download Manual Profiles, or let automatic signing re-issue) | Profile lists AlarmKit |
| 0.3 | Uncomment `CODE_SIGN_ENTITLEMENTS: Support/AlarmKit.entitlements` in `project.yml` under the `KrishnaPathDaily` target settings, then `xcodegen` | `git diff` shows only that line + the generated project |
| 0.4 | Confirm `NSAlarmKitUsageDescription` is non-empty in the built app (`plutil -p .../KrishnaPathDaily.app/Info.plist`) | The honest sentence from `Support/Info.plist` is present |
| 0.5 | Build **Release** for the physical device, install fresh (delete the app first) | App launches, notification permission prompt appears where expected |

If 0.1–0.2 cannot be done, stop: the entitlement is not available and the alarm cannot ring. That is
an owner-only blocker, not a code bug.

## 1. Authorization

1. Open **More → Sunrise Alarm**. Expect a request for alarm authorization, not a notification request.
2. Deny it. Expect the screen to say the wake-up arrives as a reminder, and **no** alarm row to look enabled.
3. Re-enable in iOS Settings → Krishna Path Daily → Alarms. Return to the screen.
   **Pass:** the toggle reflects the platform state without a relaunch.

## 2. Free alarm schedules and fires

1. Set the free alarm 2 minutes ahead, every day, save.
2. Lock the phone, enable Silent mode **and** a Sleep Focus.
   **Pass:** the alarm still fires at the set minute, on the Lock Screen, with the app's title and the
   "Open today's verse" secondary button.
3. Tap **Open**. **Pass:** the app opens on the day's verse card (not the home screen behind it).
4. Repeat from a force-quit state (swipe the app away before the fire time). **Pass:** it still fires.
   This is the row Apple's forums leave open; record what actually happens.

## 3. Sound

1. With the wake track absent from this build (expected today), the alarm uses the system tone.
   **Pass:** audible with the ringer at ~50%; record whether it respects Silent mode.
2. Once a licensed wake track exists (`Docs/AUDIO_LICENSING.md`), repeat and record:
   duration actually played, whether it was truncated (community reports a ~30 s cap), and whether
   `.m4a` or `.caf` was accepted. Update `ALARMKIT.md` open questions with the measured answer.

## 4. Stop, snooze, no ghosts

1. Tap **Stop**. **Pass:** the sound stops, the alarm disappears from the Lock Screen, and it is gone
   from `AlarmManager` (relaunch the app; the row shows off).
2. Schedule an alarm, then delete the app before it fires. **Pass:** no ghost alarm fires and nothing
   appears in Settings → Alarms.
3. If a snooze/countdown presentation ships, tap snooze. **Pass:** it re-rings after the stated interval
   and the second ring can be stopped.

## 5. Pro alarms

1. Purchase/unlock Pro (sandbox is fine). Add 3 alarms at different times and weekdays.
2. **Pass:** each rings on its own days; deleting one leaves the others scheduled (check Settings → Alarms).
3. Add a 10th alarm. **Pass:** refused with a plain explanation, nothing half-scheduled.
4. Turn the phone's time zone / clock forward across a scheduled alarm. **Pass:** behaviour matches the
   wall-clock schedule (record what happened; `Alarm.Schedule.relative` is timezone-aware).

## 6. Rotation and honesty

1. Note the verse shown in the app today. Let a repeating alarm fire the next morning.
   **Pass:** the wake card does not repeat the same verse as the daily pool showed that day.
2. Revoke alarm permission in Settings while an alarm is scheduled.
   **Pass:** the app stops claiming an alarm will ring and says reminders are what remain.

## Record table (fill from one run, paste into the PR/commit)

| Row | iOS version | Device | Result (PASS/FAIL) | Notes |
|-----|-------------|--------|--------------------|-------|
| 0.4 usage string present | | | | |
| 1.2 denied → reminder wording | | | | |
| 1.3 settings re-enable | | | | |
| 2.2 silent + Focus fire | | | | |
| 2.3 Open intent → verse | | | | |
| 2.4 force-quit fire | | | | |
| 3.1 system tone audible | | | | |
| 4.1 stop dismisses | | | | |
| 4.2 no ghost after delete | | | | |
| 5.2 three alarms independent | | | | |
| 5.3 cap refusal | | | | |
| 6.1 verse rotation | | | | |
| 6.2 permission revoked | | | | |

## What "done" means

`DEVICE VERIFICATION: PASS` plus a filled table in the commit message. Anything less stays `NOT RUN`
or `FAIL`, the app keeps its unverified wording, and the release notes describe the alarm as a beta
that has not been tested on hardware.
