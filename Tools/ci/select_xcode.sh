#!/usr/bin/env bash
#
# Choose the Xcode that CI builds with.
#
# Why pinned, and not "the newest on the image": the very first CI run failed on
# a line that compiled fine on the developer's machine. CI had Xcode 26.6, the
# local machine had Xcode 27.0, and 26.6 rejects a nil-yielding ternary in a Void
# context ('nil' cannot be used in context expecting type 'Void'). "Newest" also
# changes under you whenever GitHub refreshes the runner image, so a build could
# go red with no commit behind it. Pinning makes CI reproducible; moving it is a
# deliberate one-line change to XCODE_VERSION in the workflow.
#
# Usage:
#   Tools/ci/select_xcode.sh --print                     # CI: print the Developer dir
#   Tools/ci/select_xcode.sh --print --allow-newest      # local: tolerate drift, warn

set -euo pipefail

want="${XCODE_VERSION:-26.6}"
print_only=0
allow_newest=0
for arg in "$@"; do
    case "$arg" in
        --print) print_only=1 ;;
        --allow-newest) allow_newest=1 ;;
        *) echo "unknown flag: $arg" >&2; exit 2 ;;
    esac
done

log() { if [ "$print_only" = 1 ]; then echo "$@" >&2; else echo "$@"; fi; }

entries=()
for app in /Applications/Xcode*.app; do
    [ -d "$app" ] || continue
    version=$(/usr/libexec/PlistBuddy \
        -c "Print :CFBundleShortVersionString" "$app/Contents/Info.plist" 2>/dev/null || echo "?")
    entries+=("$version|$app")
done

if [ "${#entries[@]}" -eq 0 ]; then
    echo "::error::No Xcode installations found in /Applications" >&2
    exit 1
fi

exact=""
for entry in "${entries[@]}"; do
    if [ "${entry%%|*}" = "$want" ]; then
        exact="${entry#*|}"
        break
    fi
done

if [ -n "$exact" ]; then
    log "Selecting Xcode $want at $exact (pinned by XCODE_VERSION)"
    developer="$exact/Contents/Developer"
else
    available=$(printf '%s\n' "${entries[@]}" | cut -d'|' -f1 | sort -V | paste -sd ', ' -)
    if [ "$allow_newest" = 1 ]; then
        newest=$(printf '%s\n' "${entries[@]}" | sort -V | tail -1)
        developer="${newest#*|}/Contents/Developer"
        log "WARNING: Xcode $want (the version CI is pinned to) is not installed here."
        log "  Installed: $available — using ${newest%%|*} instead."
        log "  A newer Xcode accepts code that the pinned one rejects: that is exactly"
        log "  how CI run #1 failed while building cleanly on this machine. If this"
        log "  preflight is green and CI is red, suspect this gap first."
    else
        echo "::error::Xcode $want is not installed. Available on this image: $available" >&2
        echo "  CI pins XCODE_VERSION=$want on purpose (see Tools/ci/select_xcode.sh)." >&2
        echo "  If the runner image dropped it, bump XCODE_VERSION in .github/workflows/ci.yml" >&2
        echo "  as a deliberate, reviewed change." >&2
        exit 1
    fi
fi

if [ "$print_only" = 1 ]; then
    echo "$developer"
else
    DEVELOPER_DIR="$developer" xcodebuild -version
    DEVELOPER_DIR="$developer" swift --version
    echo "$developer"
fi
