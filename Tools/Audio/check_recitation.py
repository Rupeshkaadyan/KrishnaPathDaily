#!/usr/bin/env python3
"""Licensed-recitation gate.

A recording may ship only when the manifest says so and the bytes match what was
licensed. This script is the only thing standing between "we have a nice audio
file" and "the app claims an authentic chapter recitation", so it fails closed:

  * exactly the 18 chapters, one row each, no duplicates or strays;
  * every `pending` row has no recording file in the bundle — an unlicensed or
    synthetic file is a failure, not a warning;
  * every `licensed` row names a file, a narrator, a licence, a source URL, the
    date permission was confirmed, a duration and a sha256;
  * the file exists, hashes to the recorded sha256, and its measured duration is
    within 2% of the manifest (a swapped file is caught even if renamed);
  * no recording file exists that no row claims.

`afinfo` supplies the duration. If it is unavailable the script reports that it
could not verify duration instead of silently passing it.
"""
import hashlib
import json
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "Tools/Audio/recitation_manifest.json"
AUDIO_DIR = ROOT / "Resources/Audio/Recitation"
REQUIRED = ["file", "narrator", "license", "source", "licensedOn", "durationSeconds", "sha256"]
problems = []
notes = []


def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for block in iter(lambda: fh.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def duration(path):
    if not shutil.which("afinfo"):
        return None
    out = subprocess.run(["afinfo", str(path)], capture_output=True, text=True).stdout
    m = re.search(r"estimated duration:\s*([0-9.]+)", out)
    return float(m.group(1)) if m else None


def main():
    if not MANIFEST.exists():
        print("Tools/Audio/recitation_manifest.json missing")
        return 1
    doc = json.loads(MANIFEST.read_text(encoding="utf-8"))
    rows = doc.get("chapters", [])
    numbers = [r.get("chapter") for r in rows]
    if sorted(numbers) != list(range(1, 19)):
        problems.append(f"manifest must list chapters 1…18 exactly once, got {sorted(numbers)}")

    files_on_disk = {p.name for p in AUDIO_DIR.glob("*") if p.is_file()} if AUDIO_DIR.exists() else set()
    claimed = set()
    licensed = 0

    for row in rows:
        chapter = row.get("chapter")
        status = row.get("status")
        if status not in {"pending", "licensed"}:
            problems.append(f"chapter {chapter}: unknown status {status!r}")
            continue
        entry_file = row.get("file")
        if status == "pending":
            if entry_file:
                problems.append(f"chapter {chapter}: pending row must not name a file")
            stray = [f for f in files_on_disk if re.match(rf"recitation_ch{chapter}\b", f)]
            if stray:
                problems.append(f"chapter {chapter}: unlicensed recording present in bundle: {stray}")
            continue

        licensed += 1
        missing_fields = [k for k in REQUIRED if not row.get(k)]
        if missing_fields:
            problems.append(f"chapter {chapter}: licensed row missing {missing_fields}")
            continue
        path = AUDIO_DIR / entry_file
        if not path.exists():
            problems.append(f"chapter {chapter}: licensed file {entry_file} not found")
            continue
        claimed.add(entry_file)
        digest = sha256(path)
        if digest != row["sha256"]:
            problems.append(f"chapter {chapter}: sha256 mismatch ({digest[:12]}… != {row['sha256'][:12]}…)")
        measured = duration(path)
        declared = float(row["durationSeconds"])
        if measured is None:
            notes.append(f"chapter {chapter}: duration not verifiable here (no afinfo)")
        elif abs(measured - declared) > max(2.0, declared * 0.02):
            problems.append(f"chapter {chapter}: duration {measured:.1f}s ≠ declared {declared:.1f}s")
        if not path.suffix.lower() in {".m4a", ".caf"}:
            problems.append(f"chapter {chapter}: {path.suffix} is not a shipping container")

    unclaimed = files_on_disk - claimed
    if unclaimed:
        problems.append(f"recordings with no licensed manifest row: {sorted(unclaimed)}")

    notes.append(f"{licensed} licensed chapter(s), {len(rows) - licensed} pending")
    notes.append(f"{len(files_on_disk)} file(s) in Resources/Audio/Recitation")

    print("== Recitation licence gate ==")
    for n in notes:
        print(f"  ok   {n}")
    for p in problems:
        print(f"  FAIL {p}")
    if not problems:
        print("  no unlicensed recitation can ship from this tree")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
