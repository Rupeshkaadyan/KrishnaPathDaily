#!/usr/bin/env bash
#
# Run CI's gates, builds and tests locally, in the same order, calling the same
# scripts. `--flows` also runs the CI `flows` job's own loop: every .mob flow
# through mobai-ci, one invocation per flow, container wiped in between. That
# half needs mobai-ci (on PATH, or via MOBAI_CI=...) and a booted simulator, so
# it is opted into rather than part of every run.
#
# Why: CI went red on its first run while this machine built cleanly. The cause
# was a toolchain gap (CI pinned to Xcode 26.6, local Xcode 27.0) and it was
# invisible until the push. This script removes that blind spot by running CI's
# own steps — including the pinned Xcode selection, which says out loud when the
# local version differs from the one CI uses.
#
# Usage:
#   Tools/ci_preflight.sh             # gates + regenerate + build + tests
#   Tools/ci_preflight.sh --flows     # also run every .mob UI flow (slow)
#   Tools/ci_preflight.sh --archive   # also the nightly unsigned archive check
#   Tools/ci_preflight.sh --quick     # gates only (seconds, no build)
#
# MOBAI_CI=/path/to/mobai-ci overrides the flow runner.
# KPD_FLOWS_GLOB (space-separated globs or paths, e.g. 'flows/v9*.mob') runs a
# subset while iterating on one behaviour; it defaults to every flow, the way
# CI runs them.

set -uo pipefail
cd "$(dirname "$0")/.."

do_archive=0
do_flows=0
quick=0
for arg in "$@"; do
    case "$arg" in
        --archive) do_archive=1 ;;
        --flows) do_flows=1 ;;
        --quick) quick=1 ;;
        *) echo "unknown flag: $arg" >&2; exit 2 ;;
    esac
done

# --quick stops before the build the flow suite needs, so asking for both is a
# typo rather than a request: say so instead of silently skipping the flows.
if [ "$quick" = 1 ] && [ "$do_flows" = 1 ]; then
    echo "--quick and --flows contradict each other: --quick exits before the build." >&2
    exit 2
fi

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
run "audio gate" python3 Tools/check_alarm_kit.py || fail=1

Tools/check_audio.sh

if [ "$quick" = 1 ]; then
    printf '\n== Summary ==\n'
    if [ "${#failures[@]}" -eq 0 ]; then
        echo "  all gates passed (--quick: no build, no tests)"
        exit 0
    fi
    printf '  failed: %s\n' "${failures[*]}"
    exit 1
fi

run "gloss corpus reproducible" bash Tools/check_gloss.sh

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

# --- UI flows (opt-in) ------------------------------------------------------
# The CI `flows` job, mirrored locally. One mobai-ci invocation PER FLOW with the
# container wiped in between — inside a single invocation mobai-ci shares
# UserDefaults across tests, and the on-device `fresh` reinstalls the binary
# WITHOUT clearing them, so a batched run dies on the first flow's onboarding
# leftovers. The wipe also removes the app's TCC entries, which is why the Photos
# grant happens after it rather than once before the loop: a grant that predates
# the wipe leaves fix-wallpaper-save raising the system alert, and an unanswered
# alert covers every flow after it (four flows died that way in one local pass).
# The grant names `photos-add`, not `photos`: the app requests .addOnly, which is
# its own TCC record (kTCCServicePhotosAdd), so a plain `photos` grant records
# full-library access instead and the add-only prompt still appears — exactly how
# this loop failed the first time it ran.
# Notifications are not settable via simctl (Operation not permitted); v5 answers
# that alert in-flow with an exact selector instead.
flows_suite() {
    local mobai=${MOBAI_CI:-}
    if [ -z "$mobai" ] && command -v mobai-ci >/dev/null 2>&1; then mobai=mobai-ci; fi
    if [ -z "$mobai" ] && [ -x "$HOME/.mobai/bin/mobai-ci" ]; then mobai="$HOME/.mobai/bin/mobai-ci"; fi
    if [ -z "$mobai" ]; then
        echo "  SKIP — mobai-ci not found. Install it, or set MOBAI_CI=/path/to/mobai-ci."
        return 1
    fi

    local app
    app=$(xcodebuild -project KrishnaPathDaily.xcodeproj -scheme KrishnaPathDaily \
            -destination "platform=iOS Simulator,id=$sim" CODE_SIGNING_ALLOWED=NO \
            -showBuildSettings 2>/dev/null \
          | awk -F' = ' '/ BUILT_PRODUCTS_DIR /{gsub(/ $/,"",$2); print $2; exit}')
    if [ -z "$app" ] || [ ! -d "$app/KrishnaPathDaily.app" ]; then
        echo "  SKIP — no built app at ${app:-<unresolved BUILT_PRODUCTS_DIR>}; build first."
        return 1
    fi
    app="$app/KrishnaPathDaily.app"

    xcrun simctl boot "$sim" >/dev/null 2>&1 || true
    xcrun simctl bootstatus "$sim" -b >/dev/null 2>&1 || true

    local glob=${KPD_FLOWS_GLOB:-flows/*.mob}

    # Parse before running: a DSL typo should read as a typo, not as a UI failure.
    if ! "$mobai" validate $glob; then
        return 1
    fi

    local out="$PWD/mobai-ci-out"   # gitignored — the same directory CI uploads
    rm -rf "$out"
    mkdir -p "$out"

    local n=0 f name failed=0 grant_ok=1
    for f in $glob; do
        name=$(basename "$f" .mob)
        n=$((n + 1))
        printf '  [%2d] %-30s' "$n" "$name"
        xcrun simctl uninstall "$sim" com.krishnapathensemble.krishnapathendaily >/dev/null 2>&1 || true
        xcrun simctl install "$sim" "$app" >/dev/null 2>&1 || true
        xcrun simctl privacy "$sim" grant photos-add com.krishnapathensemble.krishnapathendaily >/dev/null 2>&1 || grant_ok=0
        if "$mobai" test "$f" --app "$app" --device "$sim" --output "$out/$name" \
             >"$out/$name.log" 2>&1; then
            printf 'PASS\n'
        else
            printf 'FAIL — %s\n' "$out/$name.log"
            failed=$((failed + 1))
        fi
    done
    [ "$grant_ok" = 1 ] || printf '  note: a Photos (add-only) pre-grant did not apply — a flow may answer the alert itself\n'
    printf '  %d/%d flows passed · logs + screenshots: %s\n' "$((n - failed))" "$n" "$out"
    [ "$failed" -eq 0 ]
}

if [ "$do_flows" = 1 ]; then
    run "UI flows (mobai-ci, wiped container per flow)" flows_suite
fi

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
