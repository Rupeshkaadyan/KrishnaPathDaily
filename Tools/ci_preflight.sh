#!/usr/bin/env bash
#
# Run CI's gates, builds and tests locally, in the same order, calling the same
# scripts. The `flows` job is deliberately NOT mirrored here: it needs mobai-ci
# plus a booted simulator, so run it with the loop from .github/workflows/ci.yml.
#
# Why: CI went red on its first run while this machine built cleanly. The cause
# was a toolchain gap (CI pinned to Xcode 26.6, local Xcode 27.0) and it was
# invisible until the push. This script removes that blind spot by running CI's
# own steps — including the pinned Xcode selection, which says out loud when the
# local version differs from the one CI uses.
#
# Usage:
#   Tools/ci_preflight.sh             # gates + regenerate + build + tests
#   Tools/ci_preflight.sh --archive   # also the nightly unsigned archive check
#   Tools/ci_preflight.sh --quick     # gates only (seconds, no build)

set -uo pipefail
cd "$(dirname "$0")/.."

do_archive=0
quick=0
for arg in "$@"; do
    case "$arg" in
        --archive) do_archive=1 ;;
        --quick) quick=1 ;;
        *) echo "unknown flag: $arg" >&2; exit 2 ;;
    esac
done

failures=()

run() {
    local name="$1"
    shift
    printf '\n== %s ==\n' "$name"
    if "$@"; then
        printf '  PASS  %s\n' "$name"
    else
        printf '  FAIL  %s\n' "$name"
        failures+=("$name")
    fi
}

# --- pinned toolchain -------------------------------------------------------
# Fatal if it fails: every later step would be meaningless.
printf '== Pinned toolchain ==\n'
if ! developer=$(Tools/ci/select_xcode.sh --print --allow-newest); then
    echo "FAIL — could not select an Xcode."
    exit 1
fi
export DEVELOPER_DIR="$developer"
echo "  DEVELOPER_DIR=$DEVELOPER_DIR"
"$DEVELOPER_DIR/usr/bin/xcodebuild" -version | sed 's/^/  /'

if ! xgbindir=$(Tools/ci/install_xcodegen.sh --allow-path-fallback); then
    echo "FAIL — could not install xcodegen."
    exit 1
fi
export PATH="$xgbindir:$PATH"

# --- the project is generated ----------------------------------------------
# Fatal too: the enforcement check is only meaningful on freshly generated
# output, and everything after this compiles what generation produced.
printf '\n== Regenerate from project.yml ==\n'
if ! xcodegen generate; then
    echo "FAIL — xcodegen generate failed."
    exit 1
fi

if ! Tools/check_project.py; then
    echo "FAIL — project.yml is not the source of truth."
    exit 1
fi

# --- content gates ----------------------------------------------------------
run "Hindi coverage gate" Tools/check_strings.sh
run "entitlement guard" Tools/check_entitlements.sh
run "privacy manifest gate" Tools/check_privacy.sh
run "audio gate" Tools/check_audio.sh

if [ "$quick" = 1 ]; then
    printf '\n== Summary ==\n'
    if [ "${#failures[@]}" -eq 0 ]; then
        echo "  all gates passed (--quick: no build, no tests)"
        exit 0
    fi
    printf '  failed: %s\n' "${failures[*]}"
    exit 1
fi

# --- builds and tests -------------------------------------------------------
sim=$(Tools/ci/select_simulator.sh) || exit 1
echo "  SIM_UDID=$sim"

build() {  # build <scheme> <destination>
    xcodebuild -project KrishnaPathDaily.xcodeproj -scheme "$1" \
        -destination "$2" CODE_SIGNING_ALLOWED=NO -quiet build
}

run "build: app scheme" build KrishnaPathDaily "platform=iOS Simulator,id=$sim"
run "build: widget extension" build KrishnaPathWidgets "generic/platform=iOS Simulator"
run "build: watch scheme" build KrishnaPathWatch "generic/platform=watchOS Simulator"

run "tests" xcodebuild -project KrishnaPathDaily.xcodeproj -scheme KrishnaPathDaily \
    -destination "platform=iOS Simulator,id=$sim" \
    CODE_SIGNING_ALLOWED=NO -quiet test

# --- nightly shape ----------------------------------------------------------
if [ "$do_archive" = 1 ]; then
    out="${TMPDIR:-/tmp}/KrishnaPathDaily-preflight.xcarchive"
    archive_build() {
        rm -rf "$out"
        xcodebuild -project KrishnaPathDaily.xcodeproj -scheme KrishnaPathDaily \
            -destination 'generic/platform=iOS' -archivePath "$out" \
            CODE_SIGNING_ALLOWED=NO -quiet archive
    }
    run "nightly archive (unsigned)" archive_build
    run "archive payload" Tools/ci/check_archive.sh "$out"
fi

# --- summary ----------------------------------------------------------------
printf '\n== Summary ==\n'
if [ "${#failures[@]}" -eq 0 ]; then
    echo "  everything CI runs, green here. Safe to push."
    exit 0
fi
printf '  failed: %s\n' "${failures[*]}"
echo "  CI will fail the same way. Fix these before pushing."
exit 1
