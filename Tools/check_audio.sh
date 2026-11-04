#!/usr/bin/env bash
#
# Audio gate. Run before a release, or wire into CI.
#
#   1. Every asset meets the mastering standard (stereo, 48 kHz, on-target
#      loudness, exact loop length) — this is what stops the library drifting
#      back to a 40 dB spread of mono low-bitrate files.
#   2. Every sound referenced in Swift actually exists on disk, so a rename can't
#      silently mute a feature. This is a static check and needs no build.
#
# Usage: Tools/check_audio.sh

set -euo pipefail
cd "$(dirname "$0")/.."

fail=0

echo "== Levels and formats =="
python3 Tools/Audio/generate_audio.py --check || fail=1

echo
echo "== Every referenced asset exists =="
AUDIO="Resources/Audio"
missing=0

# SoundEffect cases are declared as `case foo = "file_name"`.
while read -r name; do
    if [ ! -f "$AUDIO/$name.m4a" ]; then
        echo "  MISSING  Resources/Audio/$name.m4a  (SoundEffect.$name)"
        missing=1
    fi
done < <(grep -oE '= "[a-z_0-9]+"' Sources/KrishnaPathDaily/SoundEffects.swift \
         | grep -oE '"[a-z_0-9]+"' | tr -d '"' | sort -u)

# Ambience and mood-bed files are named in AudioAssets / the AmbientSound table.
while read -r name; do
    if [ ! -f "$AUDIO/$name.m4a" ]; then
        echo "  MISSING  Resources/Audio/$name.m4a  (ambience)"
        missing=1
    fi
done < <(grep -oE 'file: "[a-z_0-9]+"' Sources/KrishnaPathDaily/AudioEngine.swift \
         | grep -oE '"[a-z_0-9]+"' | tr -d '"' | sort -u)

while read -r name; do
    if [ ! -f "$AUDIO/$name.m4a" ]; then
        echo "  MISSING  Resources/Audio/$name.m4a  (mood bed)"
        missing=1
    fi
done < <(grep -oE '"[a-z_0-9]*bed_[a-z_]+"' Sources/KrishnaPathDaily/AudioAssets.swift \
         | tr -d '"' | sort -u)

if [ "$missing" -eq 0 ]; then
    echo "  every referenced sound is present"
else
    fail=1
fi

echo
echo "== Bundle contract =="
# The assets must ship as a folder reference: the resolver searches
# Audio/ first, then the root. Flattening the folder would break the widget and
# watch targets' expectations, so it is asserted here rather than discovered later.
if grep -q 'lastKnownFileType = folder; name = Audio' KrishnaPathDaily.xcodeproj/project.pbxproj; then
    echo "  Audio ships as a folder reference, as the resolver expects"
else
    echo "  FAIL  Resources/Audio is no longer a folder reference in the project."
    echo "        AudioAssets.url(named:) searches Audio/ first; update both together."
    fail=1
fi

echo
if [ "$fail" -eq 0 ]; then
    echo "Audio gate passed."
else
    echo "Audio gate FAILED."
fi
echo
echo "== Recitation licensing (no unlicensed recording may ship)"
python3 Tools/Audio/check_recitation.py || fail=1

exit "$fail"
