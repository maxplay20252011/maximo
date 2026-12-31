"""syllables: check the EN/ID length balance of a minecraft-shorts SCRIPT.md, beat by beat.

Reads the narration table (columns `# | EN | ID | ...`), counts syllables per beat (a vowel-group estimate,
good enough for a length check), and flags every beat where ID > ratio x EN. Also prints word totals and the
estimated EN length at the formula's pace.

  python syllables.py stories/minecraft-what-if/<slug>/SCRIPT.md
  python syllables.py SCRIPT.md --ratio 1.3 --wps 4.0
Exit code 1 when a beat is over the ratio.
"""
import argparse
import re
import sys
from pathlib import Path

EN_VOWELS = re.compile(r"[aeiouy]+")
ID_VOWELS = re.compile(r"ai|au|oi|ei|[aeiou]")  # Indonesian diphthongs count once


def clean(text):
    text = re.sub(r"\[T\d+\]|\*\*|`", " ", text)
    return re.findall(r"[a-zA-Z']+", text.lower())


def en_syllables(words):
    total = 0
    for w in words:
        w = w.replace("'", "")
        n = len(EN_VOWELS.findall(w))
        if w.endswith("e") and not w.endswith(("le", "ee", "ye")) and n > 1:
            n -= 1  # silent e
        total += max(1, n)
    return total


def id_syllables(words):
    return sum(max(1, len(ID_VOWELS.findall(w))) for w in words)


def table_rows(md):
    """Yield (beat, en, id) from the first markdown table whose header has EN and ID columns."""
    cols = None
    for line in md.splitlines():
        if not line.strip().startswith("|"):
            if cols is not None:
                return
            continue
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if cols is None:
            low = [c.lower() for c in cells]
            if "en" in low and "id" in low:
                cols = (low.index("en"), low.index("id"))
            continue
        if set("".join(cells)) <= set("-: "):
            continue
        if max(cols) < len(cells):
            yield cells[0], cells[cols[0]], cells[cols[1]]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("script", type=Path, help="SCRIPT.md with the narration table")
    ap.add_argument("--ratio", type=float, default=1.3, help="max ID/EN syllable ratio per beat (default 1.3)")
    ap.add_argument("--wps", type=float, default=4.0,
                    help="EN words per second for the length estimate (what-if 4.0, ladder 3.2, stop-X 4.1)")
    a = ap.parse_args()

    rows = list(table_rows(a.script.read_text(encoding="utf-8")))
    if not rows:
        sys.exit(f"no narration table with EN and ID columns in {a.script}")
    over = 0
    en_words = id_words = 0
    print(f"{'beat':>5}  {'EN syl':>6}  {'ID syl':>6}  ratio")
    for beat, en, idn in rows:
        ew, iw = clean(en), clean(idn)
        en_words += len(ew)
        id_words += len(iw)
        es, is_ = en_syllables(ew), id_syllables(iw)
        ratio = is_ / es if es else 0
        flag = "  <- tighten ID" if ratio > a.ratio else ""
        over += bool(flag)
        print(f"{beat:>5}  {es:>6}  {is_:>6}  {ratio:4.2f}{flag}")
    print(f"words: EN {en_words}, ID {id_words}; EN at {a.wps} words/s = {en_words / a.wps:.1f} s")
    print(f"{over} beat(s) over {a.ratio}x" if over else f"all beats within {a.ratio}x")
    sys.exit(1 if over else 0)


if __name__ == "__main__":
    main()
