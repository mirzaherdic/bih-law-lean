#!/usr/bin/env python3
"""Ingests the weapons law of Kanton 10 / Hercegbosanska županija (MH-1677).

  python3 scripts/corpus/hbz_weapons.py [--offline] [--dump]

  * Zakon o oružju i streljivu Hercegbosanske županije, Narodne novine Hercegbosanske županije 7/26 (11 May 2026, pp. 656-695),
    as published: no amending act was found.

Source: the gazette's pages as the Cantonal Court in Livno posts them (corpus/sources/canton-10--police-and-weapons.md, "weapons law (MH-1677)"), an
InDesign file with a text layer.

Reading: pdf_text.page_lines. The gazette sets the first line of every paragraph and list item with an indent, so the indent alone
opens one: a line that starts at the column's edge continues the line before, also when it starts with a label carried over from a
citation ('iz stavka' / '(1) ovog članka'). EDGE lists the lines where the page departs from that. Titles are the bold lines. A
hyphen at a line end with a letter before it is a division (the law's own compounds are printed with spaces, 'športsko -
rekreativnom'). The articles are compared with the page lines letter for letter.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402  (loads the vendored pypdf)
import hbz_internal_affairs as hbz  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_health  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from hbz_weapons_notes import NOTES  # noqa: E402

SLUG = "zakon-o-oruzju-i-streljivu"
TITLE = "Zakon o oružju i streljivu Hercegbosanske županije"
URL = "https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/164066"
PAGE = "https://vstv.pravosudje.ba/vstvfo/H/10/article/161340"
SHA256 = "0e417ab0cc4f23844c6ed8def53366efa2b5a38adcddab9730c6079885dba658"
FILE = "NN-HBZ-7-26-oruzje.pdf"
EXPECTED = 93

HEADER_Y = 765            # the running header is above this line
COLUMNS = (56.7, 314.4)   # left edges; a new paragraph or item is indented by 8.5 points
INDENT = 5
# (start of the line, opens a paragraph?): lines whose indent does not say what they are, each read in its sentence
EDGE = {
    "(3) Ovim zakonom preuzimaju se Smjernice za": True,   # čl. 1 st. (3), set at the column's edge
    "utvrđenim pravilnikom o onesposobljavanju": False,    # čl. 91, goes on from the page before, set with an indent
}
ARTICLE = re.compile(r"^Članak (\d+)\.$")
NUMBERED = re.compile(r"^\(\d+\)")


def squeeze(text: str) -> str:
    return re.sub(r"\s+", " ", text).strip()


def join(a: str, b: str, divided: list) -> str:
    if re.search(r"[^\W\d_]-$", a) and b[:1].isalpha():
        divided.append((a.split()[-1][:-1], b.split()[0]))
        return a[:-1] + b
    return f"{a} {b}"


def act_lines(raw: bytes) -> list:
    """The law's lines, from its first division to its signature block."""
    lines = [line for _, _, page in pdf_text.page_lines(raw, skip_white=True) for line in page
             if line.y < HEADER_Y and line.text.strip()]
    start = next(i for i, line in enumerate(lines) if squeeze(line.text) == "DIO PRVI - OSNOVNE ODREDBE")
    end = next(i for i, line in enumerate(lines) if squeeze(line.text) == "Bosna i Hercegovina")
    return lines[start:end]


def parse(lines: list) -> tuple[list[dict], list]:
    articles, divided, used = [], [], set()
    dio, chapter, title, current = "", "", None, None
    for line in lines:
        text = squeeze(line.text)
        if "Bold" in line.font_start:
            m = ARTICLE.match(text)
            if m:
                current = {"article": f"čl. {m.group(1)}", "part": " / ".join(p for p in (dio, chapter) if p), "heading": "",
                           "paragraphs": []}
                articles.append(current)
                title = "heading"
            elif text.startswith("DIO "):
                dio, chapter, title = text, "", "dio"
            elif text.startswith("POGLAVLJE "):
                chapter, title = text, "chapter"
            elif title == "dio":
                dio = join(dio, text, divided)
            elif title == "chapter":
                chapter = join(chapter, text, divided)
            elif title == "heading":
                current["heading"] = join(current["heading"], text, divided) if current["heading"] else text
            else:
                raise SystemExit(f"bold line outside a title: {text!r}")
            continue
        title = None
        paragraphs = current["paragraphs"]
        left = COLUMNS[0] if line.x0 < 290 else COLUMNS[1]
        opens = line.x0 - left > INDENT
        if text in EDGE:
            used.add(text)
            opens = EDGE[text]
        if not paragraphs or opens and NUMBERED.match(text):
            paragraphs.append(text)
        elif opens:
            paragraphs[-1] += "\n" + text
        else:
            head, _, last = paragraphs[-1].rpartition("\n")
            paragraphs[-1] = (head + "\n" if head else "") + join(last, text, divided)
    if used != set(EDGE):
        raise SystemExit(f"EDGE lines not found: {set(EDGE) - used}")
    return articles, divided


def check_letters(lines: list, articles: list[dict]) -> None:
    """The articles, titles included, carry every letter of the pages in its order; spaces and hyphens are left out."""
    built, parts = [], []
    for a in articles:
        division = a["part"].split(" / ")
        built += [p for i, p in enumerate(division) if parts[i:i + 1] != [p] or parts[:i] != division[:i]]
        parts = division
        built += [f"Članak {a['article'][4:]}.", a["heading"], *a["paragraphs"]]
    one, two = (re.sub(r"[\s-]", "", "".join(t)) for t in (built, [line.text for line in lines]))
    if one != two:
        k = next((i for i, (x, y) in enumerate(zip(one, two)) if x != y), min(len(one), len(two)))
        raise SystemExit(f"the articles differ from the pages: {one[k - 40:k + 40]!r} / {two[k - 40:k + 40]!r}")


def labels(articles: list[dict]) -> list[str]:
    """Paragraph numbers and item labels that do not run on, to be read on the page and named in the notes."""
    letters = [c * n for n in (1, 2, 3) for c in "abcdefghijklmnoprstuvz"]
    odd = []
    for a in articles:
        numbers = [m.group(0) for p in a["paragraphs"] if (m := NUMBERED.match(p))]
        if numbers and numbers != [f"({i})" for i in range(1, len(a["paragraphs"]) + 1)]:
            odd.append(f"{a['article']}: paragraphs {' '.join(numbers)}")
        for p in a["paragraphs"]:
            lines = p.split("\n")[1:]
            found = [m.group(1) if (m := re.match(r"^([^\W\d_]{1,3})\)", s)) else s[:12] for s in lines]
            if found != letters[:len(found)]:
                odd.append(f"{a['article']} {p[:4]}: {' '.join(found)}")
    return odd


def write(folder: Path, articles: list[dict]) -> None:
    meta = {
        "title": TITLE,
        "jurisdiction": hbz.JURISDICTION,
        "rank": "law",
        "gazette": f"{hbz.GAZETTE_NAME} 7/26",
        "published": {"issue": "7/26", "date": "2026-05-11",
                      "source": "the running header of the gazette's pages ('Str. 656 - Broj 7 11. svibnja 2026.')"},
        "source_urls": [URL, PAGE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True,
        "consolidation": {"status": "as_published", "by": f"{hbz.GAZETTE_NAME} 7/26", "by_bs": f"{hbz.GAZETTE_NAME} 7/26",
                          "evidence": "published in 7/26, pp. 656-695 (11 May 2026)"},
        "articles": count_articles(articles),
        "source_files": {"7/26": {"name": FILE, "sha256": SHA256}},
        "notes": NOTES,
    }
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the file already in raw/")
    parser.add_argument("--dump", action="store_true", help="print the odd labels, the divided words not known elsewhere, and the articles")
    args = parser.parse_args()
    folder = ROOT / "corpus" / hbz.JURISDICTION / SLUG
    raw = usk.fetch(URL, folder / "raw" / FILE, args.offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"7/26: SHA-256 {digest}, expected {SHA256}")
    lines = act_lines(raw)
    articles, divided = parse(lines)
    problems = check_sequence(articles)
    if problems or count_articles(articles) != EXPECTED:
        raise SystemExit(f"{count_articles(articles)} articles, expected {EXPECTED}; {problems[:5]}")
    check_letters(lines, articles)
    if args.dump:
        words = hbz.corpus_words()
        print("\n".join(labels(articles)))
        print("divided words no other act prints:", sorted({f"{a}-{b}" for a, b in divided if not words[
            (a + b).strip(zdk_health.PUNCTUATION).lower()]}))
        for a in articles:
            print(f"== {a['article']} | {a['part']} | {a['heading']}")
            print("\n".join(f"[{i}] {p}" for i, p in enumerate(a["paragraphs"], 1)))
        return 0
    write(folder, articles)
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(divided)} divided words joined")
    return 0


if __name__ == "__main__":
    sys.exit(main())
