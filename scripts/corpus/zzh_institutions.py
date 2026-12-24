#!/usr/bin/env python3
"""Ingests the law on institutions of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (Zakon o ustanovama; MH-1199).

  python3 scripts/corpus/zzh_institutions.py [--offline] [--dump]

Narodne novine Županije Zapadnohercegovačke 7/98, amended by 21/12 and 2/21. The canton's Ministry of Justice posts the gazette
pages of all three in one PDF (pp. 302-309 of 7/98, 508 of 21/12, 79-80 of 2/21), rebuilt by a character recognition program: the
file has recognised text and no picture of the page. OCR lists every correction of a misread word; nothing else is changed.

A line set in from its column's edge starts a paragraph; a line that opens with the next number of a list starts an item; every
other line continues the one before. The base law numbers no paragraph and cites them by position. The amendments are applied by
amend.py from scripts/corpus/amendments/, each inserted text checked against the amending act's own text in the file.
--offline uses the original in raw/; --dump prints the articles and writes nothing.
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
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from zzh_institutions_notes import NOTES  # noqa: E402

JURISDICTION, SLUG = "canton-zapadnohercegovacki", "zakon-o-ustanovama"
URL = "https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-015-1.pdf"
SHA256 = "e7451fb643aade83e55abd528821c8f4a8e5fdff914beb2852ca2c5d8310ff1c"
RAW = "nn-zzh-7-98-21-12-2-21.pdf"
ARTICLE = re.compile(r"^\W*Član[ađ]k (\d+)\.$")
PART = re.compile(r"^([IVX]+)\.? ([A-ZČĆŽŠĐ].*)$")
SECTION = re.compile(r"^\d\. [A-ZČĆŽŠĐ][^.,;:]*$")
SECTIONS = {"1. Ustroj ustanove", "2. Upravno vijeće", "3. Ravnatelj", "4. Stručno vijeće", "5. Ostala tijela ustanove", "6. Tijela podružnice ustanove"}
COLUMN = 280   # every line of the right column starts beyond it, on every page
ITEM = re.compile(r"^(\d+)\. (?=\S)")

# (article, as the file reads, as corrected): words the recognition program misread
OCR = json.loads((HERE / "zzh_institutions_ocr.json").read_text(encoding="utf8"))


def squeeze(text: str) -> str:
    return re.sub(r"\s+", " ", text).strip()


def fetch(offline: bool) -> bytes:
    raw = usk.fetch(URL, ROOT / "corpus" / JURISDICTION / SLUG / "raw" / RAW, offline)
    if hashlib.sha256(raw).hexdigest() != SHA256:
        raise SystemExit(f"{URL}: not the file read in MH-1199")
    return raw


def rows(raw: bytes) -> list[tuple[int, bool, str]]:
    """(page, set in from the column's edge, text) of every line under the running header, left column first."""
    out = []
    for number, (_, _, page) in enumerate(pdf_text.page_lines(raw), 1):
        lines = [x for x in page if x.text.strip() and x.y < 760]
        for column in ([x for x in lines if x.x0 < COLUMN], [x for x in lines if x.x0 >= COLUMN]):
            column.sort(key=lambda x: -x.y)
            for i, x in enumerate(column):   # the pages lie at a slight angle: the edge is taken from the lines near by
                edge = min(y.x0 for y in column[max(0, i - 6):i + 7])
                out.append((number, x.x0 - edge > 7, squeeze(x.text)))
    return out


def join(a: str, b: str) -> str:
    if a.endswith("\u00ad"):
        return a[:-1] + b
    return f"{a} {b}"


def base_articles(found: list[tuple[int, bool, str]]) -> list[dict]:
    texts = [t for _, _, t in found]
    start = next(i for i, t in enumerate(texts) if t == "ZAKON" and texts[i + 1] == "O USTANOVAMA") + 2
    end = texts.index("Bosna i Hercegovina", start)
    articles: list[dict] = []
    part = section = ""
    title = False
    for _, inset, text in found[start:end]:
        if m := ARTICLE.match(text):
            articles.append({"article": f"čl. {m[1]}", "part": part, **({"section": section} if section else {}), "paragraphs": []})
            title = False
            continue
        if text == text.upper() and re.search(r"[A-ZČĆŽŠĐ]{4}", text):
            if (m := PART.match(text)) and not (title and text.startswith("I ")):   # 'III. NAZIV' / 'I SJEDIŠTE USTANOVE'
                part, section = f"{m[1]}. {m[2]}", ""
            elif title:
                part += " " + text
            else:
                raise SystemExit(f"a title out of place: {text!r}")
            title = True
            continue
        if text in SECTIONS:
            section, title = text, False
            continue
        paragraphs = articles[-1]["paragraphs"]
        numbers = [int(n) for n in re.findall(r"\n(\d+)\. ", paragraphs[-1])] if paragraphs else []
        m = ITEM.match(text)
        if m and paragraphs and int(m[1]) == (numbers[-1] + 1 if numbers else 1) and (numbers or paragraphs[-1].endswith((":"))):
            paragraphs[-1] += "\n" + text
        elif not paragraphs or inset and paragraphs[-1][-1] in ".:;_'" and not hanging(paragraphs[-1], text):
            paragraphs.append(text)
        else:
            paragraphs[-1] = join(paragraphs[-1], text)
    return articles


# lines at the column's edge that the law's own citations count as paragraphs: čl. 69 st. 4 cites the Government's decision as st. 3
SPLITS = {"čl. 69": "Vlada može u roku šest mjeseci"}


def hanging(before: str, text: str) -> bool:
    """A line of a list item, set in under its number."""
    return "\n" in before and before[-1] not in ".;"


def correct(articles: list[dict]) -> None:
    for name, wrong, right in OCR:
        article = next(a for a in articles if a["article"] == name)
        if sum(p.count(wrong) for p in article["paragraphs"]) != 1:
            raise SystemExit(f"{name}: {wrong!r} is not there once")
        article["paragraphs"] = [p.replace(wrong, right) for p in article["paragraphs"]]


def split(articles: list[dict]) -> None:
    for name, opening in SPLITS.items():
        paragraphs = next(a for a in articles if a["article"] == name)["paragraphs"]
        k = next(i for i, p in enumerate(paragraphs) if " " + opening in p)
        before, after = paragraphs[k].split(" " + opening)
        paragraphs[k:k + 1] = [before, opening + after]


def letters(text: str) -> str:
    return re.sub(r"[\W_]", "", text)


def check_inserted(edits: list[dict], found: list[tuple[int, bool, str]]) -> None:
    """Every text an edit inserts stands in the amending act, but for edits marked 'reading' (a case form, a misread letter)."""
    acts = {"21/12": letters("".join(t for p, _, t in found if p == 9)), "2/21": letters("".join(t for p, _, t in found if p in (10, 11)))}
    for edit in edits:
        source = acts[edit["by"].split()[0]]
        for text in edit.get("paragraphs") or [edit.get("text") or edit.get("new") or ""]:
            if letters(text) not in source and "reading" not in edit:
                raise SystemExit(f"{edit['by']}: not in the amending act: {text[:70]!r}")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--dump", action="store_true", help="print the base law of 7/98 and the consolidated text")
    args = parser.parse_args()
    found = rows(fetch(args.offline))
    articles = base_articles(found)
    correct(articles)
    split(articles)
    if check_sequence(articles) or count_articles(articles) != 76:
        raise SystemExit(f"{count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    if args.dump:
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    check_inserted(edits, found)
    log = amend.apply(articles, edits)
    if args.dump:
        print("=====")
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
        return
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {"title": "Zakon o ustanovama", "jurisdiction": JURISDICTION, "rank": "law",
            "gazette": "Narodne novine Županije Zapadnohercegovačke 7/98, 21/12, 2/21",
            "published": {"issue": "7/98", "date": "1998-06-16", "source": f"{URL} (the running header, 'STRANICA 302 - BROJ 7 … UTORAK, 16. LIPNJA 1998.')"},
            "source_urls": [URL],
            "fetched_at": old.get("fetched_at") if args.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": count_articles(articles),
            "notes": NOTES + ["Misread words corrected (article, as the file reads, as corrected): "
                              + "; ".join(f"{a} '{w}' > '{r}'" for a, w, r in OCR) + ".", "Edits applied: " + "; ".join(log) + "."],
            "paragraphs_by_position": True}
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        f.writelines(json.dumps(a, ensure_ascii=False) + "\n" for a in articles)
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{JURISDICTION}/{SLUG}: {meta['articles']} articles; {len(log)} edits")


if __name__ == "__main__":
    main()
