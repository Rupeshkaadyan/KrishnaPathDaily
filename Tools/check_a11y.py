#!/usr/bin/env python3
"""Accessibility audit gate.

Two things are checked, because they are the two that quietly exclude people:

1. An icon-only button must carry an `accessibilityLabel`. A bare SF Symbol is a
   picture of a thing, not a name for it; VoiceOver would read the symbol name
   ("chevron dot left") or nothing at all. Findings already in the tree are
   admitted in Tools/a11y-allowlist.txt as `path:symbol` — the list is debt, and
   it may shrink but not grow.
2. A Dynamic Type debt table: fixed `.font(.system(size:` and
   `.font(.custom(…, size:` occurrences per file. These do not scale with the
   reader's text size. Files are ranked so the work is a list rather than a
   feeling; the gate does not fail on them, because converting hundreds of
   call sites at once is how a release breaks.

Usage: Tools/check_a11y.py [--write-allowlist]
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "Sources"
ALLOW = ROOT / "Tools/a11y-allowlist.txt"

ICON = re.compile(r'Image\(systemName:\s*"([^"]+)"')
BUTTON = re.compile(r'\bButton\s*(\(|\{)')


def swift_files():
    return sorted(p for p in SRC.rglob("*.swift") if p.is_file())


def _button_span(lines, start):
    """The source span of one Button call, found by brace matching.

    A fixed-size window is not good enough: it bleeds into the next button and
    reports a label that belongs to a different control. This walks the braces
    from the button's first `{` so the span is exactly that button's label.
    """
    depth = 0
    started = False
    out = []
    for line in lines[start:start + 80]:
        out.append(line)
        for ch in line:
            if ch == "{":
                depth += 1
                started = True
            elif ch == "}":
                depth -= 1
        if started and depth <= 0:
            rest = lines[start + len(out):]
            break
    else:
        rest = []
    # Modifiers chained after the closure (`.accessibilityLabel`, `.frame`) are
    # part of the same control; a button labelled there is not unlabelled.
    for follow in rest:
        stripped = follow.strip()
        if not stripped.startswith("."):
            break
        out.append(follow)
    return "\n".join(out)


def icon_only_buttons(text):
    """Yield (line, symbol) for buttons whose label is a bare image and that have
    no accessibilityLabel on the button."""
    findings = []
    lines = text.split("\n")
    for i, line in enumerate(lines):
        if not BUTTON.search(line):
            continue
        block = _button_span(lines, i)
        symbol = ICON.search(block)
        if not symbol:
            continue
        if re.search(r'Text\(', block) or "accessibilityLabel" in block:
            continue
        findings.append((i + 1, symbol.group(1)))
    return findings


def main():
    write = "--write-allowlist" in sys.argv
    allowed = set()
    if ALLOW.exists():
        allowed = {l.strip() for l in ALLOW.read_text().splitlines() if l.strip() and not l.startswith("#")}

    findings = {}
    for path in swift_files():
        rel = str(path.relative_to(ROOT))
        for line, symbol in icon_only_buttons(path.read_text(encoding="utf-8")):
            findings.setdefault(f"{rel}:{symbol}", []).append(line)

    new = {k: v for k, v in findings.items() if k not in allowed}
    fixed = {k for k in allowed if k not in findings}

    if write:
        ALLOW.write_text(
            "# Icon-only buttons that still need a VoiceOver label (debt, may shrink).\n"
            "# Regenerate only after adding labels: Tools/check_a11y.py --write-allowlist\n"
            + "\n".join(sorted(findings)) + "\n"
        )
        print(f"wrote {len(findings)} admitted finding(s); fix labels and regenerate to shrink it")
        return 0

    # Dynamic Type debt, worst files first. Counts both fixed system fonts and
    # fixed custom fonts (Georgia): neither scales with the reader's setting.
    debt = []
    for path in swift_files():
        text = path.read_text(encoding="utf-8")
        n = text.count(".font(.system(size:") + text.count('.font(.custom("Georgia", size:')
        if n:
            debt.append((n, str(path.relative_to(ROOT)), len(text.split("\n"))))
    debt.sort(reverse=True)

    print("== Accessibility audit ==")
    print(f"  icon-only buttons needing a label: {len(new)} new, {len(fixed)} newly fixed")
    for key, lines in sorted(new.items()):
        print(f"  FAIL {key}  (lines {lines[:6]})")
    if fixed:
        print(f"  note: {len(fixed)} allowlisted finding(s) no longer exist — regenerate the allowlist")

    total = sum(n for n, _, _ in debt)
    print(f"  Dynamic Type debt: {total} fixed-size fonts across {len(debt)} files")
    for n, path, lines in debt[:8]:
        print(f"       {n:3d}  {path}")
    return 1 if new else 0


if __name__ == "__main__":
    sys.exit(main())
