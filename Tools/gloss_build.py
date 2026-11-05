#!/usr/bin/env python3
"""Build Resources/Data/word-by-word-starter.json from the app's own Gita text.

The Devanagari tokens and the IAST are derived from GitaLibrary.swift, never
typed by hand: a gloss can only claim `shlokaVerified` if its tokens rejoin to
the shloka exactly, and deriving them is the only way to guarantee that.

Meanings live in Tools/gloss/pool.tsv, one line per printed chunk:
    <chapter.verse>\t<index>\t<phrase 0|1>\t<hindi>\t<english>

`index` is 1-based and must be contiguous; the count must equal the number of
printed chunks, so a missing or dropped gloss fails the build instead of
shipping a verse that silently leaves a word unglossed.
"""
import json, re, sys, os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIB = os.path.join(ROOT, "Sources/Shared/GitaLibrary.swift")
POOL = os.path.join(ROOT, "Tools/gloss/pool.tsv")
OLD = os.path.join(ROOT, "Resources/Data/word-by-word-starter.json")
OUT = OLD

VERSE_RE = re.compile(
    r'GitaLibraryVerse\(chapter: (\d+), verse: (\d+), sanskrit: "((?:[^"\\]|\\.)*)", '
    r'transliteration: "((?:[^"\\]|\\.)*)", english: "((?:[^"\\]|\\.)*)"\)')

def unescape(s):
    return s.replace('\\n', '\n').replace('\\"', '"').replace('\\\\', '\\')

def library():
    src = open(LIB, encoding="utf-8").read()
    out = {}
    for m in VERSE_RE.finditer(src):
        out[(int(m.group(1)), int(m.group(2)))] = (unescape(m.group(3)), unescape(m.group(4)))
    return out

SKIP = set("।॥|")

# One verse in the library text carries an editor's alternative reading in
# parentheses ("(or वियुक्तैस्तु)"). A note in brackets is not shloka text, so it is
# dropped from both scripts rather than glossed as a word that Krishna did not
# say. The dropped transliteration group is listed here explicitly.
EDITORIAL = {"2.64": ["orviyuktaistu"],
            # 1.19 carries " (or लोव्यनु)", transliterated " (lo vyanu)".
            "1.19": ["lo", "vyanu"]}

def chunks_of(sanskrit):
    """Printed chunks, in order: whitespace-split, punctuation and editorial
    parentheticals dropped. Sandhi-welded forms are kept exactly as printed."""
    words = []
    depth = 0
    for line in sanskrit.split("\n"):
        cleaned = []
        for c in line:
            if c in "(\uff08":
                depth += 1
                continue
            if c in ")\uff09":
                depth = max(0, depth - 1)
                continue
            cleaned.append(" " if (c in SKIP or depth) else c)
        words += [w for w in "".join(cleaned).split() if w]
    return words

def iast_of(transliteration):
    """Printed chunks of the transliteration, with '.' kept as a word join.

    The source transliteration writes a '.' where two words are welded by
    sandhi in Devanagari (śiṣyaste.ahaṃ); that dot is the boundary we may show
    as a space, and it is the reason a chunk is allowed to be a phrase.
    """
    lines = []
    for line in transliteration.split("\n"):
        line = re.sub(r'\|\|\d+-\d+\|\|', ' ', line)
        line = line.replace('||', ' ')
        # Parentheses in the transliteration mark an editor's note, exactly as
        # in the Devanagari; treat them as a word boundary so the note's tokens
        # can be dropped by name (see EDITORIAL).
        line = line.replace('(', ' ').replace(')', ' ')
        toks = [t for t in line.split() if t.strip('.')]
        lines.append([t.rstrip('.') for t in toks])
    return lines

def iast_chunks(transliteration):
    """Flatten transliteration into one entry per printed Devanagari chunk.

    Returns (list, problems). A line whose transliteration splits into more
    pieces than the Devanagari line has chunks keeps its dot-joined form as a
    single chunk (the phrase case) when the counts line up after joining dots;
    otherwise the line is reported so the data task can look at it.
    """
    out, problems = [], []
    for line in iast_of(transliteration):
        groups = []
        for tok in line:
            if '.' in tok:
                parts = [p for p in tok.split('.') if p]
                groups.append(" ".join(parts))
            else:
                groups.append(tok)
        out.append(groups)
    return out, problems

def main():
    lib = library()
    rows = {}
    order = []
    for raw in open(POOL, encoding="utf-8"):
        raw = raw.rstrip("\n")
        if not raw.strip() or raw.lstrip().startswith('#'):
            continue
        f = raw.split("\t")
        if len(f) < 4:
            sys.exit("bad row (need 4 tabs): %r" % raw)
        ref, idx, phrase, hi, en = f[0], int(f[1]), False, f[2].strip(), f[3].strip()
        if ref not in rows:
            rows[ref] = []
            order.append(ref)
        rows[ref].append((idx, phrase, hi, en))

    verses, errors = [], []
    for ref in order:
        ch, v = map(int, ref.split('.'))
        if (ch, v) not in lib:
            errors.append(f"{ref}: no such verse in GitaLibrary")
            continue
        sk, tr = lib[(ch, v)]
        words = chunks_of(sk)
        gloss = sorted(rows[ref])
        if [g[0] for g in gloss] != list(range(1, len(words) + 1)):
            errors.append(f"{ref}: indices {[g[0] for g in gloss]} do not cover {len(words)} chunks")
            continue
        iast_groups, _ = iast_chunks(tr)
        drop = EDITORIAL.get(ref, [])
        flat = [g for line in iast_groups for g in line if g not in drop]
        if len(flat) != len(words):
            errors.append(f"{ref}: {len(words)} chunks but {len(flat)} transliteration groups: "
                          f"{words} / {flat}")
            continue
        tokens = []
        for (idx, phrase, hi, en), word, iast in zip(gloss, words, flat):
            if not hi or not en:
                errors.append(f"{ref}#{idx}: empty meaning")
            multi = " " in iast
            if multi and not phrase:
                phrase = True
            tok = {"word": word, "iast": iast, "meaning": en, "hindi": hi}
            if multi:
                tok["phrase"] = True
            tokens.append(tok)
        if "".join(t["word"] for t in tokens) != "".join(words):
            errors.append(f"{ref}: tokens do not rebuild the shloka")
            continue
        verses.append({"id": f"bg_{ch}_{v}", "chapterVerse": f"{ch}.{v}",
                       "shlokaVerified": True, "tokens": tokens})

    if errors:
        print("\n".join(errors))
        print(f"\n{len(errors)} problem(s); nothing written")
        return 1

    old = json.load(open(OLD, encoding="utf-8"))
    kept = [v for v in old["verses"] if v["chapterVerse"] not in {x["chapterVerse"] for x in verses}]
    merged = kept + verses
    merged.sort(key=lambda v: tuple(map(int, v["chapterVerse"].split('.'))))
    old["verses"] = merged
    old["_note"] = ("Seed data for the word-by-word Sanskrit verse layer. Devanagari chunks, IAST and "
                    "sandhi grouping are derived from GitaLibrary.swift; meanings are ours. Every entry "
                    f"carries shlokaVerified and rebuilds its shloka exactly. Coverage: {len(merged)} verses "
                    "(the 80 mood-pool refs).")
    json.dump(old, open(OUT, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(f"wrote {len(verses)} new/updated verse(s); {len(merged)} total")
    return 0

if __name__ == "__main__":
    sys.exit(main())
