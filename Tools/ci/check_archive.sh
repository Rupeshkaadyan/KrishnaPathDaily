#!/usr/bin/env bash
#
# Assert what an archive actually contains, because "ARCHIVE SUCCEEDED" only
# means the compile finished — it says nothing about whether the widget, the
# Hindi strings or the audio are in the shipped bundle. That gap is real: the
# Hindi String Catalog once sat uncompiled for a whole build cycle while every
# build reported success.
#
# Runs unsigned, so it needs no certificate, profile or portal capability and
# can run on any machine and any fork. That also means it deliberately checks
# the non-signing half of the shipping contract.
#
# Usage: Tools/ci/check_archive.sh <path/to/Foo.xcarchive>
#
# The nightly CI job runs this; Tools/ci_preflight.sh --archive runs it locally.

set -uo pipefail

archive="${1:-}"
if [ -z "$archive" ]; then
    echo "usage: Tools/ci/check_archive.sh <path/to/Foo.xcarchive>" >&2
    exit 2
fi

fail=0
ok()   { printf '  ok    %s\n' "$*"; }
bad()  { printf '  FAIL  %s\n' "$*"; fail=1; }
note() { printf '  NOTE  %s\n' "$*"; }

if [ ! -d "$archive" ]; then
    bad "no archive at $archive"
    exit 1
fi

info="$archive/Info.plist"
if [ -f "$info" ]; then
    ok "archive $archive (version $(plutil -extract ApplicationProperties.CFBundleShortVersionString raw "$info" 2>/dev/null || echo '?'))"
else
    bad "archive has no Info.plist — this is not a usable archive"
fi

app=$(ls -d "$archive"/Products/Applications/*.app 2>/dev/null | head -1 || true)
if [ -z "$app" ]; then
    bad "no .app inside Products/Applications"
    echo
    echo "FAIL — archive payload is unusable."
    exit 1
fi
ok "app bundle: $(basename "$app")"

# --- the widget extension is embedded ---------------------------------------
# Without this the Home Screen widgets vanish from the shipped build, and the
# kpd:// links they emit route nowhere.
widget="$app/PlugIns/KrishnaPathWidgets.appex"
if [ -d "$widget" ]; then
    ext=$(plutil -extract NSExtension.NSExtensionPointIdentifier raw "$widget/Info.plist" 2>/dev/null || echo "")
    if [ "$ext" = "com.apple.widgetkit-extension" ]; then
        ok "widget extension embedded, extension point $ext"
    else
        bad "widget extension embedded but its extension point is '$ext', expected com.apple.widgetkit-extension"
    fi
else
    bad "widget extension missing (expected PlugIns/KrishnaPathWidgets.appex)"
fi

# --- Hindi really ships -----------------------------------------------------
# The compiled catalog lands as a binary plist in <lang>.lproj. Counting
# Devanagari is the only assertion that can tell "the file is there" from
# "the Hindi text is actually in it".
render_strings() { plutil -convert json -o - "$1" 2>/dev/null; }

en_strings="$app/en.lproj/Localizable.strings"
hi_strings="$app/hi.lproj/Localizable.strings"

if [ -f "$en_strings" ]; then
    ok "English strings compiled into the bundle ($(render_strings "$en_strings" | tr ',' '\n' | wc -l | tr -d ' ') keys)"
else
    bad "en.lproj/Localizable.strings missing — the String Catalog did not compile"
fi

if [ -f "$hi_strings" ]; then
    devanagari=$(render_strings "$hi_strings" \
        | python3 -c 'import sys,re; print(len(re.findall(r"[\u0900-\u097F]", sys.stdin.read())))')
    if [ "${devanagari:-0}" -ge 200 ]; then
        ok "Hindi strings shipped with $devanagari Devanagari characters"
    else
        bad "hi.lproj/Localizable.strings carries only ${devanagari:-0} Devanagari characters — the Hindi is missing"
    fi
else
    bad "hi.lproj/Localizable.strings missing — Hindi cannot ship without it"
fi

# --- audio shipped ----------------------------------------------------------
audio=$(( $(ls "$app"/*.m4a 2>/dev/null | wc -l) + $(ls "$app"/Audio/*.m4a 2>/dev/null | wc -l) ))
if [ "$audio" -ge 50 ]; then
    ok "$audio audio files shipped"
else
    bad "only $audio audio files shipped (expected the full library)"
fi

# --- the deep-link scheme the widgets and shortcuts use ---------------------
scheme=$(plutil -extract CFBundleURLTypes.0.CFBundleURLSchemes.0 raw "$app/Info.plist" 2>/dev/null || echo "")
if [ "$scheme" = "kpd" ]; then
    ok "URL scheme kpd present"
else
    bad "URL scheme is '$scheme', expected kpd — widget taps and shortcuts would not route"
fi

# --- the watch app ----------------------------------------------------------
# The watch app is embedded (project.yml lists it as an embed dependency), so
# the archive must carry it — a missing Watch/ directory now means the build
# lost the companion wiring, which is a regression, not a decision.
if grep -q "^  KrishnaPathWatch:" project.yml 2>/dev/null; then
    if [ -d "$app/Watch/KrishnaPathWatch.app" ]; then
        companion=$(plutil -extract WKCompanionAppBundleIdentifier raw "$app/Watch/KrishnaPathWatch.app/Info.plist" 2>/dev/null || echo "")
        if [ "$companion" = "com.krishnapathensemble.krishnapathendaily" ]; then
            ok "watch app embedded with correct companion identifier"
        else
            bad "watch app embedded but WKCompanionAppBundleIdentifier is '$companion'"
        fi
    else
        bad "watch app missing at Watch/KrishnaPathWatch.app — the embed dependency was lost"
    fi
fi

echo
if [ "$fail" = 0 ]; then
    echo "OK — the archive contains what the app promises to ship."
else
    echo "FAIL — the archive is missing something the app promises to ship."
fi
exit "$fail"
