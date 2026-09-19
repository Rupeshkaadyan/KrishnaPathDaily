#!/usr/bin/env bash
#
# String coverage gate. Run before a release, or wire into CI (it is).
#
#   1. Every key in Resources/Localizable.xcstrings carries an English AND a
#      Hindi value marked translated — a key with no Hindi is a blank label
#      waiting to happen.
#   2. No NEW user-facing literal in the app target is English-only. Strings are
#      exempt when they are bilingual by construction (inline `isHi`/`loc(`),
#      catalog-backed, or explicitly admitted in Tools/strings-allowlist.txt.
#
# The admitted count is printed on every run, so known debt stays visible
# instead of hiding behind a green check.
#
# Usage: Tools/check_strings.sh
#        Tools/check_strings.py --write-allowlist    (admit current findings)

set -euo pipefail
cd "$(dirname "$0")/.."

exec python3 Tools/check_strings.py "$@"
