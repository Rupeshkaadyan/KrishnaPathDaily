#!/usr/bin/env bash
# The shipped corpus must be exactly what the generator derives from
# GitaLibrary.swift and Tools/gloss/pool.tsv. If a shloka changes in the library,
# or someone hand-edits the JSON, a gloss can stop reconstructing its verse
# without any test noticing — this gate is what notices.
set -u
cd "$(dirname "$0")/.."
seed=Resources/Data/word-by-word-starter.json
backup=$(mktemp)
cp "$seed" "$backup"
restore() { cp "$backup" "$seed"; rm -f "$backup"; }
python3 Tools/gloss_build.py > /tmp/gloss_gate.log 2>&1
status=$?
if [ $status -ne 0 ]; then
    restore
    echo "FAIL — the generator refused the corpus:"
    tail -20 /tmp/gloss_gate.log
    exit 1
fi
if cmp -s "$seed" "$backup"; then
    restore
    echo "ok   corpus is reproducible from GitaLibrary.swift + pool.tsv ($(python3 -c 'import json;d=json.load(open("Resources/Data/word-by-word-starter.json"));print(len(d["verses"]))') verses)"
    exit 0
fi
restore
echo "FAIL — the shipped corpus differs from what the generator produces."
echo "      Regenerate with Tools/gloss_build.py and commit the result."
exit 1
