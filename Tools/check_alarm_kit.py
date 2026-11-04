#!/usr/bin/env python3
"""Alarm gate — the alarm may not claim more than the build can back.

Checks, in order:
  * NSAlarmKitUsageDescription exists and is not empty (an empty string blocks
    scheduling entirely, which is a silent failure at runtime).
  * project.yml mirrors that string, so the generated Info.plist cannot drift.
  * Support/AlarmKit.entitlements carries com.apple.developer.alarmkit.
  * The entitlement is either wired for signing or documented as opt-in; it may
    never be wired while the device checklist says the alarm is untested.
  * Docs/ALARMKIT_DEVICE_CHECKLIST.md carries exactly one
    `DEVICE VERIFICATION: NOT RUN | PASS | FAIL` line, and the code's
    `AlarmVerification.isDeviceVerified` constant agrees with it.
  * No shipping doc claims a verified/working alarm unless the checklist passed.

Exit 1 on any disagreement. Run from anywhere: paths resolve from the repo root.
"""
import pathlib
import plistlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
problems = []
notes = []


def read(path):
    return (ROOT / path).read_text(encoding="utf-8")


def main():
    info = plistlib.load(open(ROOT / "Support/Info.plist", "rb"))
    desc = (info.get("NSAlarmKitUsageDescription") or "").strip()
    if not desc:
        problems.append("Support/Info.plist: NSAlarmKitUsageDescription is missing or empty")
    elif len(desc) < 20:
        problems.append("Support/Info.plist: NSAlarmKitUsageDescription is too short to be honest")

    project = read("project.yml")
    mirror = re.search(r"^\s*NSAlarmKitUsageDescription:\s*(.+)$", project, re.M)
    if not mirror:
        problems.append("project.yml: NSAlarmKitUsageDescription missing")
    elif desc and mirror.group(1).strip().strip('"') != desc:
        problems.append("project.yml and Support/Info.plist disagree on NSAlarmKitUsageDescription")

    ent_path = ROOT / "Support/AlarmKit.entitlements"
    ent = {}
    if not ent_path.exists():
        problems.append("Support/AlarmKit.entitlements missing")
    else:
        ent = plistlib.load(open(ent_path, "rb"))
        if ent.get("com.apple.developer.alarmkit") is not True:
            problems.append("Support/AlarmKit.entitlements does not declare com.apple.developer.alarmkit")

    signed = plistlib.load(open(ROOT / "Support/KrishnaPathDaily.entitlements", "rb"))
    wired = signed.get("com.apple.developer.alarmkit") is True
    project_wired = bool(re.search(
        r"^\s*CODE_SIGN_ENTITLEMENTS:\s*Support/AlarmKit\.entitlements\s*$", project, re.M))

    checklist_path = ROOT / "Docs/ALARMKIT_DEVICE_CHECKLIST.md"
    if not checklist_path.exists():
        print("Docs/ALARMKIT_DEVICE_CHECKLIST.md missing")
        return 1
    checklist = checklist_path.read_text(encoding="utf-8")
    # The line is written as `**DEVICE VERIFICATION: NOT RUN**` in the doc, so the
    # parser tolerates markdown emphasis around it.
    statuses = re.findall(r"^\**\s*DEVICE VERIFICATION:\s*([A-Z]+(?:\s+[A-Z]+)?)", checklist, re.M)
    if len(statuses) != 1:
        problems.append("checklist must carry exactly one `DEVICE VERIFICATION:` line, "
                        f"found {len(statuses)}")
        status = "UNKNOWN"
    else:
        status = statuses[0]
        if status not in {"NOT RUN", "PASS", "FAIL"}:
            problems.append(f"checklist status {status!r} is not NOT RUN / PASS / FAIL")

    source = read("Sources/KrishnaPathDaily/Wave6Alarms.swift")
    code_verified = bool(re.search(r"static let isDeviceVerified\s*=\s*true", source))
    code_unverified = bool(re.search(r"static let isDeviceVerified\s*=\s*false", source))
    if not (code_verified or code_unverified):
        problems.append("Sources/KrishnaPathDaily/Wave6Alarms.swift: AlarmVerification.isDeviceVerified missing")

    if status == "NOT RUN" and code_verified:
        problems.append("code claims isDeviceVerified = true while the checklist says NOT RUN")
    if status == "PASS" and not code_verified:
        problems.append("checklist says PASS but the code still reports unverified")
    if status == "PASS" and not (wired and project_wired):
        problems.append("checklist says PASS but the alarm entitlement is not wired for signing")
    if status == "NOT RUN" and (wired or project_wired):
        problems.append("alarm entitlement is wired for signing before device verification — "
                        "signing will need a portal capability nobody has confirmed")

    # A shipping doc may not claim a working alarm before the device run.
    claims = [
        ("ALARMKIT.md", r"alarm works|verified on (?:a |the )?(?:real |physical )?(?:iphone|device)"),
        ("RELEASE_FACTS.md", r"alarm works|verified on (?:a |the )?(?:real |physical )?(?:iphone|device)"),
        ("APP_STORE_LISTING.md", r"alarm works|reliably wakes|guaranteed wake"),
    ]
    for doc, pattern in claims:
        path = ROOT / doc
        if not path.exists():
            continue
        text = path.read_text(encoding="utf-8")
        if re.search(pattern, text, re.I) and status != "PASS":
            problems.append(f"{doc}: claims a working/verified alarm while status is {status}")

    notes.append(f"usage string: {len(desc)} chars")
    notes.append(f"entitlement file: {'present' if ent else 'missing'} · wired: {wired or project_wired}")
    notes.append(f"device verification: {status} · code says verified: {code_verified}")

    print("== Alarm gate ==")
    for n in notes:
        print(f"  ok   {n}")
    for p in problems:
        print(f"  FAIL {p}")
    if not problems:
        print("  alarm claims and configuration agree")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
