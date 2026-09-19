#!/usr/bin/env bash
#
# Install the exact xcodegen version that generated the committed .xcodeproj.
#
# The project file is generated and the project.yml enforcement check compares
# the committed project byte for byte against a fresh generation, so the
# generator version is part of the build contract: a different xcodegen emits
# different output, which would make that check fail for reasons that have
# nothing to do with the change under test. Homebrew's version drifts, so CI
# downloads the pinned release instead.
#
# Prints the bin directory on stdout (progress goes to stderr), and appends it
# to $GITHUB_PATH when running on a runner.
#
# Usage:
#   Tools/ci/install_xcodegen.sh                      # CI: pinned only, hard fail
#   Tools/ci/install_xcodegen.sh --allow-path-fallback # local: fall back, warn

set -euo pipefail

want="${XCODEGEN_VERSION:-2.46.0}"
allow_fallback=0
[ "${1:-}" = "--allow-path-fallback" ] && allow_fallback=1

cache="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/xcodegen-$want"
bin_dir="$cache/xcodegen/bin"
bin="$bin_dir/xcodegen"

if [ -x "$bin" ]; then
    echo "Using cached xcodegen $want" >&2
else
    url="https://github.com/yonaskolb/XcodeGen/releases/download/$want/xcodegen.zip"
    echo "Installing xcodegen $want" >&2
    mkdir -p "$cache"
    if curl -fsSL -o "$cache.zip" "$url" 2>/dev/null && unzip -qo "$cache.zip" -d "$cache"; then
        chmod +x "$bin" 2>/dev/null || true
    else
        if [ "$allow_fallback" = 1 ] && command -v xcodegen >/dev/null 2>&1; then
            echo "WARNING: could not download pinned xcodegen $want; using $(xcodegen --version 2>&1) from PATH." >&2
            echo "  A different generator version may report drift in the project.yml check." >&2
            dirname "$(command -v xcodegen)"
            exit 0
        fi
        echo "FAIL — could not install pinned xcodegen $want from $url" >&2
        echo "  The generator version is pinned because the project file it writes is" >&2
        echo "  committed and compared byte for byte. Refusing to fall back silently." >&2
        exit 1
    fi
fi

echo "xcodegen: $("$bin" --version 2>&1 | tr -d '\r')" >&2
if [ -n "${GITHUB_PATH:-}" ]; then
    echo "$bin_dir" >> "$GITHUB_PATH"
fi
echo "$bin_dir"
