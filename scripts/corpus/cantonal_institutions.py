#!/usr/bin/env python3
"""Ingests the cantonal laws on institutions (Zakon o ustanovama; MH-1190), as published in 1998.

  python3 scripts/corpus/cantonal_institutions.py [--only posavina|kanton-10] [--offline] [--dump]

  * Županija Posavska, Narodne novine Županije Posavske 5/98 (pp. 261 ff.): a Word 97 file of the Government's Proton Drive share
    (proton_drive.py). A Word paragraph is a paragraph; list labels are Word numbering or typed. The file's text has '/' where 'đ' belongs.
  * Kanton 10 / Hercegbosanska županija, Narodne novine Hercegbosanske županije 10/98 (item 133, pp. 433-440): the issue in the Government's
    gazette archive, set from text in two columns. A line set in 17 points from its column's edge starts a paragraph or, with a label, a list
    item; every other line (at the edge, or hanging under an item, 31 points in) continues the one before. SPLITS adds the breaks the law's own references require.

Neither numbers its paragraphs; both cite them by position. --offline uses the originals in raw/; --dump prints the articles, writes nothing.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import doc_text  # noqa: E402
import pdf_text  # noqa: E402  (loads the vendored pypdf)
import usk_education as usk  # noqa: E402
from cantonal_institutions_notes import NOTES  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from pypdf import PdfReader, PdfWriter  # noqa: E402

SLUG = "zakon-o-ustanovama"
SHARE = "https://drive.proton.me/urls/H1RAMJGET8#YPeRivbQPWqx"
ACTS = {
    "posavina": {
        "jurisdiction": "canton-posavski", "gazette": "Narodne novine Županije Posavske 5/98", "raw": "nn-zp-1998-05.doc", "expected": 71,
        "path": "1996-1999/1998/Broj 5-98.doc", "url": f"{SHARE} (1996-1999/1998/Broj 5-98.doc)",
        "sha256": "7538e1f5818bf1a59178f99d4c7f026ed3efdcafad48c838f721eff8c251d164",
        "published": {"issue": "5/98", "date": "1998-08-24",
                      "source": f"{SHARE} (1996-1999/1998/Broj 5-98.doc: the masthead, 'Orašje, 24. kolovoza 1998. godine')"}},
    "kanton-10": {
        "jurisdiction": "canton-10", "gazette": "Narodne novine Hercegbosanske županije 10/98", "raw": "NN-HBZ-10-98.pdf", "expected": 74,
        "url": "https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/1998/broj%2010-98.pdf", "pages": range(20, 28),
        "sha256": "745036b89577d7d36ca434b644cb403cbf61cae3507d7ab923166a74547aef45",
        "published": {"issue": "10/98", "date": "1998-07-03",
                      "source": "https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/1998/broj%2010-98.pdf (the running header, "
                                "'3. srpnja 1998. NARODNE NOVINE … Broj 10')"}},
}
ARTICLE = re.compile(r"^Članak (\d+)\.$")
PART = re.compile(r"^([IVX]+)\.? +([A-ZČĆŽŠĐ]{2}.*)$")
SECTION = re.compile(r"^\d\. +[A-ZČĆŽŠĐ][^.,;:]*$")
ITEM = re.compile(r"^\d\. ")
# Kanton 10: sentences the page runs on from the paragraph before, where the law's own citations count them as paragraphs
SPLITS = {
    "čl. 9": ("Podružnica je ustrojbena jedinica",),        # čl. 68 st. 1 item 1 cites the entry in the register as st. 5
    "čl. 12": ("Ako ustanovu osnivaju dvije", "Ako ustanovu osniva više osnivača"),   # cites 'Druge pravne i fizičke osobe' as st. 5
}


def squeeze(text: str) -> str:
    return re.sub(r"\s+", " ", text).strip()


def fetch(spec: dict, offline: bool) -> bytes:
    path = ROOT / "corpus" / spec["jurisdiction"] / SLUG / "raw" / spec["raw"]
    if "path" not in spec:
        raw = usk.fetch(spec["url"], path, offline)
    elif offline or path.exists():
        raw = path.read_bytes()
    else:
        import proton_drive
        share = proton_drive.Share(SHARE)
        raw = share.download(share.find(spec["path"].split("/")))
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    if hashlib.sha256(raw).hexdigest() != spec["sha256"]:
        raise SystemExit(f"{path}: not the file read in MH-1190")
    return raw


def posavina_lines(raw: bytes, spec: dict) -> list[tuple[str, str]]:
    """(kind, text) of the law's Word paragraphs."""
    texts = [squeeze(f"{label} {text}") for label, text in doc_text.doc_paragraphs(raw, pairs=True)]
    texts = [re.sub(r"(?<=[^\W\d])/(?=[^\W\d])", "đ", t) for t in texts if t]
    start = next(i for i, t in enumerate(texts) if t == "ZAKON" and texts[i + 1] == "o ustanovama") + 2
    end = texts.index("Bosna i Hercegovina", start)
    lines, title = [], False
    for k, text in enumerate(texts[start:end], start):
        if PART.match(text) or SECTION.match(text) and (ARTICLE.match(texts[k + 1])):
            lines.append(("title", text))
        elif title and text == text.upper():
            lines[-1] = ("title", f"{lines[-1][1]} {text}")
        else:
            lines.append(("article" if ARTICLE.match(text) else "item" if ITEM.match(text) else "paragraph", text))
        title = lines[-1][0] == "title"
    return lines


def kanton_10_lines(raw: bytes, spec: dict) -> list[tuple[str, str]]:
    reader, writer = PdfReader(io.BytesIO(raw)), PdfWriter()
    for i in spec["pages"]:
        writer.add_page(reader.pages[i])
    out = io.BytesIO()
    writer.write(out)
    rows = []   # (set in from the column's edge, bold, text)
    for _, _, page in pdf_text.page_lines(out.getvalue(), skip_white=True):
        body = [line for line in page if line.y < 780 and line.text.strip()]
        for column in ([x for x in body if x.x0 < 300], [x for x in body if x.x0 >= 300]):
            edge = min((x.x0 for x in column), default=0)
            rows += [(8 < x.x0 - edge < 24, "Bold" in x.font_start, squeeze(x.text)) for x in column]
    start = next(i for i, r in enumerate(rows) if r[2] == "ZAKON" and rows[i + 1][2] == "o ustanovama") + 2
    end = next(i for i in range(start, len(rows)) if rows[i][2] == "Bosna i Hercegovina")
    lines = []
    for inset, bold, text in rows[start:end]:
        if bold and ARTICLE.match(text):
            lines.append(("article", text))
        elif bold and (PART.match(text) or SECTION.match(text) or lines[-1][0] != "title"):
            lines.append(("title", text))
        elif bold or not inset and not ITEM.match(text):
            if lines[-1][1].endswith("-"):
                raise SystemExit(f"a hyphen at a line end: {lines[-1][1][-40:]!r} / {text[:30]!r}")
            lines[-1] = (lines[-1][0], f"{lines[-1][1]} {text}")
        elif ITEM.match(text) and inset:
            lines.append(("item", text))
        elif ITEM.match(text):   # a citation's number at a line's start: 'iz članka' / '42. stavka 2.'
            lines[-1] = (lines[-1][0], f"{lines[-1][1]} {text}")
        else:
            lines.append(("paragraph", text))
    return lines


def split_act(lines: list[tuple[str, str]], splits: dict) -> list[dict]:
    articles, part, section = [], "", ""
    for kind, text in lines:
        if kind == "title":
            if m := PART.match(text):
                part, section = f"{m[1]}. {m[2]}" if "." in text.split()[0] else f"{m[1]} {m[2]}", ""
            else:
                section = text
        elif kind == "article":
            articles.append({"article": f"čl. {ARTICLE.match(text)[1]}", "part": part, **({"section": section} if section else {}), "paragraphs": []})
        elif kind == "item":
            articles[-1]["paragraphs"][-1] += "\n" + text
        else:
            articles[-1]["paragraphs"].append(text)
    for name, openings in splits.items():
        article = next(a for a in articles if a["article"] == name)
        for opening in openings:
            k = next(i for i, p in enumerate(article["paragraphs"]) if " " + opening in p)
            before, after = article["paragraphs"][k].split(" " + opening)
            article["paragraphs"][k:k + 1] = [before, opening + after]
    return articles


def check_letters(lines: list, articles: list[dict]) -> None:
    source = "".join(re.sub(r"\W", "", t) for kind, t in lines if kind in ("item", "paragraph"))
    if source != "".join(re.sub(r"\W", "", p) for a in articles for p in a["paragraphs"]):
        raise SystemExit("the articles' letters differ from the source's")
    for a in articles:
        for p in a["paragraphs"]:
            numbers = [int(n) for n in re.findall(r"\n(\d+)\. ", p)]
            if numbers != list(range(1, len(numbers) + 1)):
                raise SystemExit(f"{a['article']}: items {numbers}")


def build(name: str, offline: bool, dump: bool) -> None:
    spec = ACTS[name]
    raw = fetch(spec, offline)
    lines = posavina_lines(raw, spec) if name == "posavina" else kanton_10_lines(raw, spec)
    articles = split_act(lines, SPLITS if name == "kanton-10" else {})
    check_letters(lines, articles)
    if check_sequence(articles) or count_articles(articles) != spec["expected"]:
        raise SystemExit(f"{name}: {count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    if dump:
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
        return
    folder = ROOT / "corpus" / spec["jurisdiction"] / SLUG
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {"title": "Zakon o ustanovama", "jurisdiction": spec["jurisdiction"], "rank": "law", "gazette": spec["gazette"],
            **({"published": spec["published"]} if "published" in spec else {}), "source_urls": [spec["url"]],
            "fetched_at": old.get("fetched_at") if offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": count_articles(articles), "notes": NOTES[name], "paragraphs_by_position": True}
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        f.writelines(json.dumps(a, ensure_ascii=False) + "\n" for a in articles)
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{spec['jurisdiction']}/{SLUG}: {meta['articles']} articles")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=list(ACTS))
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for name in [args.only] if args.only else ACTS:
        build(name, args.offline, args.dump)


if __name__ == "__main__":
    main()
