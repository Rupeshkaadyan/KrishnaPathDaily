#!/usr/bin/env python3
"""
String coverage gate.

Two rules, both about stopping Hindi from silently regressing:

  1. CATALOG INTEGRITY — every key in Resources/Localizable.xcstrings must carry
     a non-empty English AND Hindi value marked translated. A key with no Hindi
     is a blank label waiting to happen.

  2. NO NEW ENGLISH-ONLY UI — every user-facing literal in the app target must be
     one of:
       a. bilingual by construction (sits with `isHi`, `loc(`, or a
          LanguageManager check on the same line), or
       b. a loc(.case) call (catalog-backed), or
       c. explicitly allow-listed in Tools/strings-allowlist.txt.

     Anything else is English-only text a Hindi user will meet, so it fails.

Allow-listed entries are KNOWN English-only strings — the count is printed on
every run so the debt stays visible instead of hiding behind a green check.

Usage: Tools/check_strings.py        (exit 0 = clean, 1 = violations)
"""

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CATALOG = ROOT / "Resources" / "Localizable.xcstrings"
ALLOWLIST = ROOT / "Tools" / "strings-allowlist.txt"

# App target only: the catalog ships with the app bundle. Widget/watch strings
# are reported separately (see TARGETS_WITHOUT_CATALOG) because those targets do
# not include a String Catalog yet.
APP_TARGET = ROOT / "Sources" / "KrishnaPathDaily"
TARGETS_WITHOUT_CATALOG = {
    ROOT / "Sources" / "Widget": "widget extension — no String Catalog in this target yet",
    ROOT / "Sources" / "Watch": "watch app — no String Catalog in this target yet",
}

# User-facing literal entry points.
PATTERNS = [
    re.compile(r'\bText\(\s*"((?:[^"\\]|\\.)*)"'),
    re.compile(r'\bLabel\(\s*"((?:[^"\\]|\\.)*)"'),
    re.compile(r'\bTextField\(\s*"((?:[^"\\]|\\.)*)"'),
    re.compile(r'\bButton\(\s*"((?:[^"\\]|\\.)*)"'),
    re.compile(r'\bToggle\(\s*"((?:[^"\\]|\\.)*)"'),
    re.compile(r'\.navigationTitle\(\s*"((?:[^"\\]|\\.)*)"'),
    re.compile(r'\.accessibilityLabel\(\s*"((?:[^"\\]|\\.)*)"'),
]

# Same-line evidence that a literal is already bilingual / catalog-backed.
# ("hi ?" is Features.swift's local spelling of the same language check.)
BILINGUAL_MARKERS = ("isHi", "loc(", "LanguageManager", "lang.current", "for: lang", "hi ?")

# Permanently exempt: brand wordmarks and typographic specimens. These are the
# same in every language, so they are exemptions rather than debt.
NEVER_TRANSLATED = {
    "Krishna Path Daily": "brand name, never translated",
    "KRISHNA PATH DAILY": "brand name, never translated",
    "Krishna Path": "brand name, never translated",
    "A  C A L M E R  Y O U": "stylised wordmark, never translated",
    "— A CALMER YOU —": "stylised wordmark, never translated",
    # Text-size preview: "A" at four sizes is a specimen, not copy.
    "A": "typographic sample glyph, language-neutral",
}


def inside_another_literal(line: str, open_quote_index: int) -> bool:
    """True when the candidate opening quote sits INSIDE another string literal.

    Lines like `"\(isLocked ? "Locked" : "Open")"` contain nested quotes, and a
    naive scan reports the inner fragments (`A`, `B`) as separate UI strings.
    An odd number of unescaped quotes before the candidate means we are already
    inside a literal, so the candidate is not one.
    """
    prefix = line[:open_quote_index]
    unescaped = 0
    i = 0
    while i < len(prefix):
        ch = prefix[i]
        if ch == "\\":
            i += 2
            continue
        if ch == '"':
            unescaped += 1
        i += 1
    return unescaped % 2 == 1


def is_parse_artifact(literal: str) -> bool:
    """True when the regex stopped inside a nested string, e.g. a literal that
    embeds an interpolated expression containing its own quotes. Those lines are
    usually bilingual (they interpolate a localized value) and guessing would be
    worse than skipping them."""
    return literal.count("\\(") != literal.count(")") and "\\(" in literal

# Literals made purely of symbols, punctuation, numbers, emoji or format specs
# carry no language and need no translation.
NO_LANGUAGE = re.compile(r'^[\W\d_]*$')

# Interpolations are values, not words: `"\(days)"` is the same in every
# language, while `"\(m) minutes"` carries the word "minutes" and must be
# translated. Strip interpolations before asking whether a literal has language.
INTERPOLATION = re.compile(r'\\\([^)]*\)')


def has_language(literal: str) -> bool:
    stripped = INTERPOLATION.sub("", literal)
    return not (not stripped.strip() or NO_LANGUAGE.match(stripped))


def load_allowlist() -> tuple[set[str], int]:
    """Allow-list lines are `<literal>  # reason`. The reason is required — an
    entry without one is rejected, so admitting debt always explains itself."""
    if not ALLOWLIST.exists():
        return set(), 0
    entries = set()
    for line in ALLOWLIST.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if "#" not in line:
            raise SystemExit(f"allow-list entry needs a '# reason': {line}")
        entries.add(line.split("#", 1)[0].strip())
    return entries, len(entries)


def check_catalog(problems: list[str]) -> int:
    if not CATALOG.exists():
        problems.append(f"catalog missing: {CATALOG.relative_to(ROOT)}")
        return 0
    data = json.loads(CATALOG.read_text(encoding="utf-8"))
    strings = data.get("strings", {})
    for key, entry in sorted(strings.items()):
        units = entry.get("localizations", {})
        for lang in ("en", "hi"):
            unit = units.get(lang, {}).get("stringUnit", {})
            value = unit.get("value", "")
            if not value:
                problems.append(f"catalog: '{key}' has no {lang} value")
            elif unit.get("state") != "translated":
                problems.append(f"catalog: '{key}' {lang} is '{unit.get('state')}', not translated")
    return len(strings)


def scan_sources(problems: list[dict], allow: set[str]) -> dict:
    """Findings are separated into visible text and accessibility-only text: a
    Hindi user who reads the screen meets the first, VoiceOver users the second,
    and both admitted and new counts are reported so the debt is measurable
    rather than vague."""
    stats = {"seen": 0, "bilingual": 0,
             "admitted_visible": 0, "admitted_a11y": 0}
    for path in sorted(APP_TARGET.rglob("*.swift")):
        for lineno, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            for pattern in PATTERNS:
                for match in pattern.finditer(line):
                    literal = match.group(1)
                    stats["seen"] += 1
                    if inside_another_literal(line, match.start(1) - 1):
                        continue
                    if not has_language(literal) or is_parse_artifact(literal):
                        continue
                    if any(marker in line for marker in BILINGUAL_MARKERS):
                        stats["bilingual"] += 1
                        continue
                    a11y_only = ".accessibilityLabel(" in match.group(0)
                    if literal in allow:
                        stats["admitted_a11y" if a11y_only else "admitted_visible"] += 1
                        continue
                    problems.append({
                        "where": f"{path.relative_to(ROOT)}:{lineno}",
                        "literal": literal,
                        "a11y_only": a11y_only,
                    })
    return stats


def report_targets_without_catalog() -> None:
    for target, why in TARGETS_WITHOUT_CATALOG.items():
        if not target.exists():
            continue
        hits = 0
        for path in target.rglob("*.swift"):
            for line in path.read_text(encoding="utf-8").splitlines():
                for pattern in PATTERNS:
                    for match in pattern.finditer(line):
                        if match.group(1) and not NO_LANGUAGE.match(match.group(1)):
                            hits += 1
        if hits:
            print(f"  note: {hits} user-facing literal(s) in {target.name}/ — {why}")


def main() -> int:
    catalog_problems: list[str] = []
    findings: list[dict] = []
    allow, allow_count = load_allowlist()

    keys = check_catalog(catalog_problems)
    stats = scan_sources(findings, allow)

    visible = [f for f in findings if not f["a11y_only"]]
    a11y = [f for f in findings if f["a11y_only"]]

    print(f"catalog keys checked:        {keys}")
    print(f"user-facing literals seen:   {stats['seen']}")
    print(f"  bilingual by structure:    {stats['bilingual']}")
    print(f"  admitted English-only:     "
          f"{stats['admitted_visible']} visible + {stats['admitted_a11y']} a11y "
          f"({allow_count} unique in allow-list)")
    print(f"  NEW English-only (must be 0): {len(visible)} visible + {len(a11y)} a11y")
    print("targets the catalog does not reach yet:")
    report_targets_without_catalog()

    if "--write-allowlist" in sys.argv:
        # Admitting known debt. Every entry carries a reason so the file stays
        # reviewable, and the count is printed on every future run.
        lines = [
            "# Known English-only user-facing strings.",
            "#",
            "# The gate (Tools/check_strings.py) fails on NEW English-only UI text in",
            "# the app target. These entries are the debt that already existed: they",
            "# are admitted here rather than silently passing, and the count is",
            "# printed on every run. Removing a line means the string was translated.",
            "#",
            "# Format: <literal>  # reason",
            "#",
        ]
        written = set()
        for f in sorted(findings, key=lambda x: x["literal"]):
            if f["literal"] in written:
                continue
            written.add(f["literal"])
            if f["literal"] in NEVER_TRANSLATED:
                reason = NEVER_TRANSLATED[f["literal"]]
            elif f["a11y_only"]:
                reason = "a11y label, screen is otherwise bilingual"
            else:
                reason = "tracked Hindi debt (ROADMAP: finish Hindi body copy)"
            lines.append(f"{f['literal']}  # {reason}")
        ALLOWLIST.write_text("\n".join(lines) + "\n", encoding="utf-8")
        print(f"\nwrote {len(written)} allow-list entries to {ALLOWLIST.relative_to(ROOT)}")
        return 0

    if catalog_problems or findings:
        print(f"\nFAIL — {len(catalog_problems)} catalog + {len(findings)} source problem(s):\n")
        for p in catalog_problems:
            print(f"  {p}")
        for f in findings:
            tag = "a11y " if f["a11y_only"] else "text "
            print(f"  {tag}{f['where']}  \"{f['literal']}\"")
        print("\nFix by translating (add a loc() case + catalog entry), or admit the")
        print("debt: python3 Tools/check_strings.py --write-allowlist")
        return 1

    print("\nOK — every catalog key is translated and no new English-only UI text.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
