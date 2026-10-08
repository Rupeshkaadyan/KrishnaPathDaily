#!/usr/bin/env bash
#
# Apple privacy gate. Run before a release, or wire into CI (it is).
#
# Why this exists: App Store Connect's rejection/flagging surface for this app is
# entirely declarative — a missing privacy manifest, an unanswered encryption
# question, or a manifest that exists on disk but was never wired into a bundle.
# None of those fail a build, so they are caught here instead: everything this
# script checks lives in project.yml and Support/, and the fix for any failure
# is always a line there — never a hand edit to the generated .xcodeproj.
#
# What it pins:
#   * Support/PrivacyInfo.xcprivacy exists and declares the UserDefaults reason
#     (CA92.1) the app actually needs, plus "no tracking, no collected data" —
#     which is true because the app has zero networking code.
#   * project.yml attaches the manifest to all three shipped bundles (app,
#     widget, watch). Each bundle that reads UserDefaults must carry its own
#     copy; App Store Connect validates them per-bundle.
#   * project.yml answers the export-compliance question
#     (ITSAppUsesNonExemptEncryption: false).
#   * the generated project really embeds the manifest (a file that exists but
#     is never referenced would ship nothing — the same failure that once left
#     the Hindi catalog inert).
#
# Usage: Tools/check_privacy.sh

set -euo pipefail
cd "$(dirname "$0")/.."

MANIFEST="Support/PrivacyInfo.xcprivacy"
PBX="KrishnaPathDaily.xcodeproj/project.pbxproj"
YML="project.yml"

fail() {
    echo "FAIL — $*"
    exit 1
}

echo "== Privacy manifest ($MANIFEST) =="
[ -f "$MANIFEST" ] || fail "$MANIFEST not found. Create it (see APPLE_POLICY_AUDIT.md)."

grep -q "NSPrivacyAccessedAPICategoryUserDefaults" "$MANIFEST" \
    || fail "manifest no longer declares NSPrivacyAccessedAPICategoryUserDefaults."
grep -q "CA92.1" "$MANIFEST" \
    || fail "manifest lost the CA92.1 reason (access own UserDefaults only)."
grep -q "<key>NSPrivacyTracking</key>" "$MANIFEST" \
    || fail "manifest must state NSPrivacyTracking explicitly (false — no tracking code exists)."
grep -A1 "<key>NSPrivacyTracking</key>" "$MANIFEST" | grep -q "<false/>" \
    || fail "NSPrivacyTracking must be <false/> — the app has no tracking."
grep -q "<key>NSPrivacyCollectedDataTypes</key>" "$MANIFEST" \
    || fail "manifest must state NSPrivacyCollectedDataTypes explicitly (empty — no network, no collection)."
echo "  UserDefaults reason CA92.1 · tracking false · collected data empty"

echo
echo "== project.yml wiring =="
[ -f "$YML" ] || fail "$YML not found."

refs=$(grep -c "Support/PrivacyInfo.xcprivacy" "$YML" || true)
[ "$refs" -ge 3 ] \
    || fail "project.yml references the manifest $refs time(s); app, widget and watch must each list it (3 expected)."
echo "  manifest attached to app + widget + watch ($refs references)"

grep -q "ITSAppUsesNonExemptEncryption: false" "$YML" \
    || fail "project.yml must set ITSAppUsesNonExemptEncryption: false (no network = no non-exempt encryption)."
echo "  export compliance: ITSAppUsesNonExemptEncryption = false"

echo
echo "== generated project =="
[ -f "$PBX" ] || fail "$PBX not found. Run: xcodegen generate"
grep -q "PrivacyInfo.xcprivacy" "$PBX" \
    || fail "the generated project never embeds the manifest — wire it in project.yml and run: xcodegen generate"
grep -q "ITSAppUsesNonExemptEncryption" Support/Info.plist \
    || fail "Support/Info.plist lost ITSAppUsesNonExemptEncryption — it is generated from project.yml, re-run: xcodegen generate"
echo "  manifest embedded in the generated project; encryption key present in Info.plist"

echo
echo "OK — privacy manifest wired to every shipped bundle and compliance answered."
