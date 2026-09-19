#!/usr/bin/env bash
#
# Resolve a simulator UDID to build and test against. Prints the UDID on stdout.
#
# Two runner realities this handles, both learned the hard way:
#
#   1. Runner images have shipped Xcode WITHOUT its matching iOS simulator
#      runtime (actions/runner-images#13853, #14146). Checking here makes that
#      failure say what it is instead of surfacing as xcodebuild's cryptic
#      "Unable to find a destination matching...".
#   2. A device NAME is ambiguous when the same name exists in several runtimes,
#      which is the default on a developer machine with more than one iOS
#      runtime installed. Resolving a UDID avoids it entirely.
#
# Usage: Tools/ci/select_simulator.sh

set -euo pipefail

if ! xcrun simctl list runtimes | grep -q "iOS"; then
    echo "FAIL — this Xcode has no iOS simulator runtime installed." >&2
    echo "  xcodebuild would fail later with 'Unable to find a destination matching...'." >&2
    echo "  On a runner image, either install a runtime or pin a different Xcode." >&2
    exit 1
fi

line=$(xcrun simctl list devices available | grep "iPhone" | head -1 || true)
udid=$(echo "$line" \
    | grep -oE '[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}' | head -1 || true)

if [ -z "$udid" ]; then
    echo "FAIL — no iPhone simulator device is available." >&2
    echo "  Available devices:" >&2
    xcrun simctl list devices available | sed 's/^/    /' >&2
    exit 1
fi

echo "Selected simulator: $(echo "$line" | sed 's/^ *//')" >&2
echo "$udid"
