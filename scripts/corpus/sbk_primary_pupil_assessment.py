#!/usr/bin/env python3
"""Ingests the rulebook of Srednjobosanski kanton on following, checking and grading pupils in primary school (MH-2144):
Službene novine SBK 5/10 with the amending rulebooks 7/16 (item 399) and 7/20 (item 569) applied by amend.py
(scripts/corpus/amendments/canton-srednjobosanski-pravilnik-o-pracenju-napredovanja-….json).

  python3 scripts/corpus/sbk_primary_pupil_assessment.py [--offline]

Sources: 5/10 is not on the gazette site (its archive starts in 2013); the text is the Ministry's Word-made PDF of the
Croatian edition. 7/16 and 7/20 are the whole issues on the Government's site; the Croatian edition of each is applied, so
that the act stays in one language, and every inserted text is checked to be in the gazette page.

--offline uses the files already in the act's raw/ folder.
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

import amend  # noqa: E402
import sbk_spatial as spatial  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

SLUG = "pravilnik-o-pracenju-napredovanja-provjeravanju-i-ocjenjivanju-ucenika-u-osnovnoj-skoli"
TITLE = "Pravilnik o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi"
START = "P R A V I L N I K"
# "pages": 0-based, first and end; the Croatian text of an amending rulebook
FILES = {
    "5/10": {"url": "https://mozks-ksb.ba/wp-content/uploads/2019/11/Pravilnik-o-pra%C4%87enju-napredovanja-provjeravanju-i-"
                    "ocjenjivanju-u%C4%8Denika-u-osnovnoj-%C5%A1koli.pdf",
             "file": "mozks-pravilnik-5-10.pdf", "pages": (0, 99),
             "sha256": "f99b1dd8f9c5ce64c2155bcb4902c2c2ecd9f11ce5cc04eba3058ad27ab72a3d"},
    "7/16": {"url": spatial.SITE + "/media/documents/sluzbene/2016/SN%20SBK%20broj%207.pdf",
             "file": "sn-sbk-07-2016.pdf", "pages": (76, 77),
             "sha256": "88532bb8205edabfdcb86611df68eae22e4923ff3cd358b27b26f083632bc1ac"},
    "7/20": {"url": spatial.SITE + "/media/documents/sluzbene/2020/Slubene%20novine%20SBK%20br.7%20%20-%202020.pdf",
             "file": "sn-sbk-07-2020.pdf", "pages": (132, 133),
             "sha256": "78ebd230935edbef8e6de398d1aabbf685800940ad732bddc99b2185c5f3dc58"},
}
EXPECTED = 38
COMPOUNDS = ["odgojno-obrazovnim", "odgojno-obrazovnom"]
TITLE_LINES = ["O PRAĆENJU NAPREDOVANJA,", "PROVJERAVANJU I OCJENJIVANJU UČENIKA", "U OSNOVNOJ ŠKOLI"]
# čl. 17: the label of each example ('a)' … 'e)') stands on a line of its own; the reader joins it to the line before
LABEL = re.compile(r"^(.*\S) ([a-e]\))$")
NOTES = json.loads((HERE / "sbk_primary_pupil_assessment_notes.json").read_text(encoding="utf8"))


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    source = FILES[number]
    raw = usk.fetch(source["url"], folder / "raw" / source["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != source["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {source['sha256']}")
    return raw


def base_articles(raw: bytes) -> list[dict]:
    lines, hyphens = usk.joined_lines(spatial.some_pages(raw, *FILES["5/10"]["pages"]), breaks=spatial.BREAKS)
    first = lines.index(START)
    end = next(i for i in range(first, len(lines)) if usk.SIGNATURE.match(lines[i]))
    lines = lines[first + 1:end]
    if lines[:3] != TITLE_LINES:
        raise SystemExit(f"title lines {lines[:3]}")
    split = []
    for line in lines[3:]:
        label = LABEL.match(line)
        split += [label.group(1), label.group(2)] if label else [line]
    if len(split) != len(lines) - 3 + 5:
        raise SystemExit("čl. 17: expected five labels a) to e)")
    kept = sorted({f"{a}-{b}" for a, b in hyphens})
    if kept != COMPOUNDS:
        raise SystemExit(f"line-end hyphens {kept}")
    articles = usk.unmask(split_articles(usk.mask(split, True)))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != EXPECTED:
        raise SystemExit(f"{count_articles(articles)} articles: {problems[:5]}")
    return articles


def amending_text(number: str, folder: Path, offline: bool) -> str:
    lines, _ = usk.joined_lines(spatial.some_pages(fetch(number, folder, offline), *FILES[number]["pages"]))
    return " ".join(" ".join(lines).split())


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    offline = parser.parse_args().offline
    folder = ROOT / "corpus" / spatial.JURISDICTION / SLUG
    articles = base_articles(fetch("5/10", folder, offline))
    edits = json.loads((HERE / "amendments" / f"{spatial.JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    usk.check_inserted([e for e in edits if e["op"] != "replace"],
                       {n: amending_text(n, folder, offline) for n in FILES if n != "5/10"})
    log = amend.apply(articles, edits)
    meta = {
        "title": TITLE,
        "jurisdiction": spatial.JURISDICTION,
        "rank": "bylaw",
        "gazette": f"{spatial.GAZETTE_NAME} {', '.join(FILES)}",
        "source_urls": [s["url"] for s in FILES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES + [
            "Files read on 2026-12-26: " + "; ".join(f"{n}, SHA-256 {s['sha256']}" for n, s in FILES.items()) + ".",
            "Text as extracted (scripts/corpus/sbk_primary_pupil_assessment.py): lines joined into paragraphs; the enacting "
            "clause above the title, the footnote naming the gazette and the signature left out; in čl. 17 the labels a) to e) "
            "put back on lines of their own.",
            "Edits applied: " + "; ".join(log) + ".",
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("consolidation", "norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
