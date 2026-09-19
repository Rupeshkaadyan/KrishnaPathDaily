#!/usr/bin/env bash
#
# Entitlement guard. Run before a release, or wire into CI (it is).
#
# Why this exists: adding the HealthKit entitlement once put a hard signing wall
# in front of every build. The capability cannot exist without a provisioning
# profile that carries it, and when Xcode's automatic signing fails to create one
# it regenerates the profile WITHOUT the capability — so the entitlement no
# longer matches the profile and EVERY build fails: device, simulator, archive.
#
# HealthKit and App Groups are therefore opt-in and commented out in project.yml.
# This script fails if an entitlement file is ever wired up unconditionally, so
# the wall cannot come back silently.
#
# Usage: Tools/check_entitlements.sh

set -euo pipefail
cd "$(dirname "$0")/.."

PBX="KrishnaPathDaily.xcodeproj/project.pbxproj"

if [ ! -f "$PBX" ]; then
    echo "FAIL — $PBX not found. Run: xcodegen generate"
    exit 1
fi

echo "== Entitlements referenced by the generated project =="
# CODE_SIGN_ENTITLEMENTS is how a target acquires an entitlement file.
matches=$(grep -n "CODE_SIGN_ENTITLEMENTS" "$PBX" || true)

if [ -n "$matches" ]; then
    echo "$matches"
    echo
    echo "FAIL — the project requires entitlements, which need portal capabilities."
    echo "  HealthKit and App Groups are deliberately opt-in: enable one in project.yml"
    echo "  ONLY after the capability exists on the App ID in the developer portal."
    echo "  See HEALTHKIT.md and APPGROUP.md."
    exit 1
fi

# Belt and braces: an entitlements file that exists but is unwired is fine, but
# one that MENTIONS a portal capability is worth naming so the intent is visible.
echo "(none — builds sign without portal capabilities)"
for f in Support/*.entitlements; do
    [ -f "$f" ] || continue
    caps=$(grep -oE "com\.apple\.developer\.[a-z.]+" "$f" | sort -u | paste -sd ' ' - || true)
    [ -n "$caps" ] && echo "  note: $f present but unwired, declaring: $caps"
done

echo
echo "OK — no entitlement wiring, so any machine and any team can build."
