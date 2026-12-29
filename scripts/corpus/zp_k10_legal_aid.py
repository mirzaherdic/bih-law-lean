#!/usr/bin/env python3
"""Ingests the laws on free legal aid of Županija Posavska and Kanton 10, each with its rulebook on records (MH-2889).

  python3 scripts/corpus/zp_k10_legal_aid.py [--only KEY] [--dump]

  * zp-law: Zakon o pružanju besplatne pravne pomoći, Narodne novine Županije Posavske 6/20;
  * zp-rules: Pravilnik o načinu vođenja i sadržaju evidencije o pruženoj pravnoj pomoći, 1/22, with its forms 1 to 4;
  * k10-law: Zakon o pružanju besplatne pravne pomoći, Narodne novine Hercegbosanske županije 9/16;
  * k10-rules: Pravilnik o obrascima, načinu vođenja i sadržaju evidencija o pruženoj besplatnoj pravnoj pomoći, 4/17, with its
    forms 1 to 4 (the forms of the registers, 5 to 18, are turned tables and are left out).

All are read as published, from whole issues with a text layer made by Word or InDesign (no scan).

Reading: pdf_text.page_lines. What opens a paragraph is the line's place in its column:
  * Kanton 10 indents the first line of every paragraph and item; a line at the column's edge goes on with the line before;
  * Posavska sets '(1)' at the column's edge with the text hanging, indents an unnumbered paragraph, and starts an item with its label.
A line that opens with a label but goes on with a citation ('iz stavka' / '(4) ovog članka') is told apart by this place.
The articles and forms are then compared with the page lines letter for letter.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402  (loads the vendored pypdf)
import hbz_internal_affairs as hbz  # noqa: E402
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from zp_k10_legal_aid_notes import NOTES  # noqa: E402

HBZ_URL = "https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/"
LAW = "Zakon o pružanju besplatne pravne pomoći"
# pages: PDF pages of the act; title: its title lines; forms: PDF pages of the forms
ACTS = {
    "zp-law": {
        "slug": "zakon-o-pruzanju-besplatne-pravne-pomoci", "title": LAW, "rank": "law", "number": "6/20", "date": "2020-06-09",
        "printed": "pp. 234-241", "running": "the running header of the gazette's pages ('Broj 6 09.06.2020.')",
        "folder": "2020", "name": "Narodne novine ŽP br. 6_ .pdf", "file": "nn-zp-2020-06.pdf",
        "sha256": "ba13c6a09f36a445e32ed230f8c8a8596579621f6cc2156ddcc8fbea47f6d12e",
        "pages": (42, 49), "heading": ["O PRUŽANJU BESPLATNE PRAVNE POMOĆI"], "expected": 46},
    "zp-rules": {
        "slug": "pravilnik-o-nacinu-vodjenja-i-sadrzaju-evidencije-o-pruzenoj-pravnoj-pomoci",
        "title": "Pravilnik o načinu vođenja i sadržaju evidencije o pruženoj pravnoj pomoći",
        "rank": "bylaw", "number": "1/22", "date": "2022-01-28",
        "printed": "pp. 59-68", "running": "the running header of the gazette's pages ('Broj 1 28. 1. 2022.')",
        "folder": "2022", "name": "Narodne novine ŽP br. 1._  .pdf", "file": "nn-zp-2022-01.pdf",
        "sha256": "1c40f651aff7de85d5e9058f928eba5444645314a5dba3aa7211a4da2e9d05bc",
        "pages": (59, 62), "heading": ["O NAČINU VOĐENJA I SADRŽAJU", "EVIDENCIJE O PRUŽENOJ PRAVNOJ", "POMOĆI"], "expected": 40,
        "forms": (63, 68)},
    "k10-law": {
        "slug": "zakon-o-pruzanju-besplatne-pravne-pomoci", "title": LAW, "rank": "law", "number": "9/16", "date": "2016-12-15",
        "printed": "item 298, pp. 637-647", "running": "the masthead ('GODIŠTE XXI BROJ 9 LIVNO, 15. PROSINCA 2016. godine')",
        "url": HBZ_URL + "2016/NARODNE_NOVINE_BR_9-2016.pdf", "file": "nn-hbz-2016-09.pdf",
        "sha256": "b2f3587033073896de8e07123795921078b94699b5986da2fb0594a815a3ab99",
        "pages": (3, 13), "heading": ["ZAKON O PRUŽANJU BESPLATNE", "PRAVNE POMOĆI"], "expected": 58},
    "k10-rules": {
        "slug": "pravilnik-o-obrascima-nacinu-vodjenja-i-sadrzaju-evidencija-o-pruzenoj-besplatnoj-pravnoj-pomoci",
        "title": "Pravilnik o obrascima, načinu vođenja i sadržaju evidencija o pruženoj besplatnoj pravnoj pomoći",
        "rank": "bylaw", "number": "4/17", "date": "2017-03-22",
        "printed": "item 143, from p. 217", "running": "the masthead ('GODIŠTE XXII BROJ 4 LIVNO, 22. OŽUJKA 2017. godine')",
        "url": HBZ_URL + "2017/narodne%20novine%204.pdf", "file": "nn-hbz-2017-04.pdf",
        "sha256": "b43ca705cc025cdc5ce78968ed6a0d334cf542fd24c0040eebead3ea1752da7e",
        "pages": (37, 41), "heading": ["PRAVILNIK O OBRASCIMA, NAČINU", "VOĐENJA I SADRŽAJU EVIDENCIJA", "O PRUŽENOJ BESPLATNOJ PRAVNOJ",
                                       "POMOĆI"], "expected": 39, "forms": (42, 48)},
}
# what a gazette's pages look like: left edges of the two columns, where the running header starts
LAYOUT = {"zp": {"columns": (42.6, 315.4), "header": 790}, "k10": {"columns": (56.7, 314.4), "header": 765}}

ARTICLE = re.compile(r"^Član(?:ak)? (\d+)\.$")
DIVISION = re.compile(r"^(?:POGLAVLJE [IVX]+\b|[IVX]+\. [A-ZČĆŽŠĐ])")
SUBDIVISION = re.compile(r"^Odjeljak [A-Z]\. ")
NUMBERED = re.compile(r"^\([\dl]+\)")
ITEM = re.compile(r"^(?:[a-zčćžšđ]\)|[-–] )")
SIGNATURE = "Bosna i Hercegovina"


def squeeze(text: str) -> str:
    return re.sub(r"\s+", " ", text).strip()


def fetch(act: dict, folder: Path) -> bytes:
    path = folder / "raw" / act["file"]
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        if "url" in act:
            with urllib.request.urlopen(act["url"], timeout=300) as reply:
                path.write_bytes(reply.read())
        else:
            import proton_drive
            share = proton_drive.Share(zp.SHARE)
            path.write_bytes(share.download(share.find([act["folder"], act["name"]])))
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != act["sha256"]:
        raise SystemExit(f"{path}: not the file read in MH-2889")
    return raw


def page_lines(raw: bytes, pages: tuple, kind: str) -> list:
    """The lines under the running header, page by page; Posavska's wrong code points corrected."""
    out = []
    for _, _, page in pdf_text.page_lines(zps.pages_of(raw, *pages), skip_white=True):
        for line in page:
            text = squeeze(line.text)
            if line.y < LAYOUT[kind]["header"] and text:
                line.text = text.translate(str.maketrans(*zp.WRONG)) if kind == "zp" else text
                out.append(line)
    return out


def act_lines(lines: list, heading: list[str]) -> list:
    """From under the title to the signature block."""
    texts = [line.text for line in lines]
    n = len(heading)
    start = [i for i in range(len(texts)) if texts[i:i + n] == heading]
    if len(start) != 1:
        raise SystemExit(f"title found {len(start)} times: {heading}")
    return lines[start[0] + n:texts.index(SIGNATURE, start[0])]


def join(a: str, b: str, kind: str, hyphens: list) -> str:
    if re.search(r"[^\W\d_]-$", a) and b[:1].isalpha():
        hyphens.append(f"{a.split()[-1]}{b.split()[0]}")
        return (a[:-1] if kind == "k10" else a) + b       # Kanton 10 divides words; Posavska's hyphens are the compounds' own
    return f"{a} {b}"


def parse(lines: list, kind: str) -> tuple[list[dict], list[str]]:
    articles, hyphens = [], []
    division = subdivision = ""
    state = None                    # which title the next line may go on with
    for line in lines:
        text = line.text
        offset = line.x0 - LAYOUT[kind]["columns"][line.x0 > 300]
        paragraphs = articles[-1]["paragraphs"] if articles else None
        if m := ARTICLE.match(text):
            articles.append({"article": f"čl. {m[1]}", "part": " / ".join(p for p in (division, subdivision) if p), "heading": "",
                             "paragraphs": []})
            state = "heading"
        elif DIVISION.match(text):
            division, subdivision, state = text, "", "division"
        elif SUBDIVISION.match(text):
            subdivision, state = text, "subdivision"
        elif state == "division" and text == text.upper():
            division = join(division, text, kind, hyphens)
        elif state == "subdivision":
            subdivision = join(subdivision, text, kind, hyphens)
        elif state == "heading":
            old = articles[-1]["heading"]
            if not old and not text.startswith("("):
                raise SystemExit(f"{articles[-1]['article']}: {text!r} is no title")
            articles[-1]["heading"] = join(old, text, kind, hyphens) if old else text
            if text.endswith(")"):
                state = None
        else:
            state = None
            numbered = bool(NUMBERED.match(text)) and (offset > 5 if kind == "k10" else offset < 3)
            if kind == "k10":
                # a hanging line inside a paragraph (čl. 26 of the rulebook) follows no stop; a paragraph set at the edge
                # (čl. 2 st. (4) of the law) follows a stop and carries the next number
                stop = not paragraphs or re.search(r"[.:;,]$", paragraphs[-1])
                opens = offset > 5 and bool(stop or numbered or ITEM.match(text))
                numbered = numbered or bool(paragraphs and stop and text.startswith(f"({len(paragraphs) + 1}) "))
            else:
                opens = 30 < offset < 40 and not ITEM.match(text)      # an unnumbered paragraph's first line
            if not paragraphs or numbered or opens and not ITEM.match(text):
                paragraphs.append(text)
            elif ITEM.match(text) and (kind == "zp" or opens):
                paragraphs[-1] += "\n" + text
            else:
                head, _, last = paragraphs[-1].rpartition("\n")
                paragraphs[-1] = (head + "\n" if head else "") + join(last, text, kind, hyphens)
    return articles, hyphens


FORM = re.compile(r"^Obrazac (\d+a?)\.?$")
FORM_ITEM = re.compile(r"^(?:\d+\. ?|[a-z]\) |i\. |- ?|/|\(|PREDMET|___|U ___|Osobna iskaznica|Lična karta)")


def parse_forms(lines: list, kind: str, hyphens: list) -> list[dict]:
    """One entry per form, one paragraph per printed line; a line that reaches the right edge goes on in the next."""
    forms, full = [], False
    for line in lines:
        text = re.sub(r"_{3,}", "___", line.text)
        if m := FORM.match(text):
            forms.append({"article": f"Obrazac {m[1]}", "heading": "", "paragraphs": []})
            full = False
            continue
        paragraphs = forms[-1]["paragraphs"]
        if not paragraphs and not forms[-1]["heading"] and kind == "k10":
            forms[-1]["heading"] = text                    # '(članak 17. stavak 1. Zakona)'
            continue
        if full and not FORM_ITEM.match(text):
            paragraphs[-1] = join(paragraphs[-1], text, kind, hyphens)
        else:
            paragraphs.append(text)
        # the forms are set ragged in Kanton 10: a line of prose that ends past x = 415 and closes no sentence goes on
        full = line.x1 > (545 if kind == "zp" else 415) and not re.search(r"(?:[.:;/]|___,?)$", text)
    return forms


def check_letters(name: str, lines: list, built: list[str]) -> None:
    one, two = (re.sub(r"[\s_-]", "", "".join(t)) for t in (built, [line.text for line in lines]))
    if one != two:
        k = next((i for i, (x, y) in enumerate(zip(one, two)) if x != y), min(len(one), len(two)))
        raise SystemExit(f"{name} differ from the pages: {one[k - 40:k + 40]!r} / {two[k - 40:k + 40]!r}")


def built_articles(articles: list[dict]) -> list[str]:
    out, parts = [], []
    for a in articles:
        division = a["part"].split(" / ")
        out += [p for i, p in enumerate(division) if parts[:i + 1] != division[:i + 1]]
        parts = division
        out += [f"Članak {a['article'][4:]}.", a["heading"], *a["paragraphs"]]
    return out


def ingest(key: str, dump: bool) -> None:
    act, kind = ACTS[key], key.split("-")[0]
    jurisdiction, gazette = (zp.JURISDICTION, zp.GAZETTE_NAME) if kind == "zp" else (hbz.JURISDICTION, hbz.GAZETTE_NAME)
    folder = ROOT / "corpus" / jurisdiction / act["slug"]
    raw = fetch(act, folder)
    lines = act_lines(page_lines(raw, act["pages"], kind), act["heading"])
    articles, hyphens = parse(lines, kind)
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{key}: {count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    for line in lines:                      # one heading of Kanton 10's rulebook prints 'Član'; noted in meta.json
        line.text = re.sub(r"^Član (\d+\.)$", r"Članak \1", line.text)
    check_letters(f"{key}: the articles", lines, built_articles(articles))
    forms = []
    if "forms" in act:
        form_lines = page_lines(raw, act["forms"], kind)
        forms = parse_forms(form_lines, kind, hyphens)
        for line in form_lines:
            line.text = re.sub(FORM, r"Obrazac \1", line.text)
        check_letters(f"{key}: the forms", form_lines, [t for f in forms for t in (f["article"], f["heading"], *f["paragraphs"])])
    if dump:
        print(f"##### {key}; hyphens at line ends: {hyphens}")
        for a in articles + forms:
            print(f"== {a['article']} | {a.get('part', '')} | {a['heading']}")
            print("\n".join(f"[{i}] {p}" for i, p in enumerate(a["paragraphs"], 1)))
        return
    number = f"{gazette} {act['number']}"
    source = {k: act[k] for k in ("folder", "name", "sha256") if k in act} | ({"name": act["file"]} if "url" in act else {})
    meta = {
        "title": act["title"], "jurisdiction": jurisdiction, "rank": act["rank"], "gazette": number,
        "published": {"issue": act["number"], "date": act["date"], "source": act["running"]},
        "source_urls": [act["url"]] if "url" in act else [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True,
        "consolidation": {"status": "as_published", "by": number, "by_bs": number,
                          "evidence": f"As published in {act['number']}"},
        "articles": count_articles(articles),
        "source_files": {act["number"]: source},
        "notes": NOTES[key],
    }
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles + forms:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(forms)} forms")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true", help="print the hyphens at line ends and the articles, write nothing")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        ingest(key, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
