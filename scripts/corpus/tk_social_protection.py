#!/usr/bin/env python3
"""Ingests Tuzlanski kanton's laws on social protection and on the supplementary rights of veterans (MH-3047).

  python3 scripts/corpus/tk_social_protection.py [--offline] [--only SLUG]

  * Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom: the second consolidated text
    (18/23, item 988, Bosnian edition) with the amending law 7/24 (item 442, Serbian edition, Cyrillic) applied by
    amend.py (scripts/corpus/amendments/canton-tuzlanski-<slug>.json);
  * Закон о допунским правима бранилаца и чланова њихових породица: the third consolidated text (8/26, item 537, Serbian
    edition, Cyrillic), taken as published: no later amending law was found to 14/26.

The issues are read as tk_education.py reads them. The social protection law numbers no paragraph and cites them by
position ("stav 2. ovog člana"): each printed paragraph is one entry, its list items joined to it (by_position), and the
lettered sub-titles printed above an article ("a) Stalna novčana pomoć") go to `section` (SUBTITLES). Its list dash is a
glyph the text layer maps to U+0520; it was read on the rendered page (render_outlines.py --text) as an en dash.
--offline uses the issues already in each act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import tk_education as tk  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from tk_social_protection_notes import CHECK, NOTES, SOURCES  # noqa: E402

usk = tk.usk
SOCIAL = "zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-sa-djecom"
VETERANS = "zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica"

# issue: file on the Assembly's site, SHA-256
FILES = {
    "18/23": ("2023/Slu%C5%BEbenenovineTKBR.18-20223.pdf",
              "ba9b7a9f3f9efbd03272451206d39bb02ce3abcadb86e960a1113717a2a28623"),
    "7/24": ("2024/SluzbenenovineTKBR.7-2024.pdf",
             "98fbfe6d02a939eaf83ab6dc3564c014877f6df2b80658a870d97212e5cbf101"),
    "8/26": ("2026/Sluzbene_novine_TK_BR_8-2026.pdf",
             "b91415bc277586e496355f581786de51ccee3a284b44198667b2015d9f3d3641"),
}
DASH = "\u0520"   # the glyph of the list dash in 18/23 (Cambria, no Unicode name of its own)

ACTS = {
    SOCIAL: {
        "title": "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
        "issue": "18/23", "item": "988", "expected": 124,
        "end": "Na osnovu člana 48. stav (2) Zakona o dopunskim pravima",
        "amendments": (("7/24", "SOCIJALNOJ"),),
        # the running title drawn between čl. 6 st. 2 and 3
        "drop": ("SLUZBENE NOVINE", "TUZLANSKOG KANTONA", "TUZLANSKOG KANTONA"),
        "respaced": (("^ Izuzetno od stava 2.", "Izuzetno od stava 2."),),
        "rejoin": (
            ("pripada za djecu do navršene", "15. godine života"),            # čl. 18 st. 2
            ("fizička lica iz članova 3. i 4.", "Federalnog zakona ne ispunjavaju"),   # čl. 38 st. 1
            ("fizičkih lica iz članova", "3. i 4. Federalnog zakona ima"),    # čl. 61
            ("fizičkih lica iz članova 3. i 4.", "Federalnog zakona i stručni nadzor"),   # čl. 106
        ),
        "item_breaks": ("3. prijedlog drugih mjera",),   # čl. 66 st. 2
        "published": {"issue": "12/00", "date": "2000-09-06",
                      "source": tk.SITE + "2000/sl_novine_12-2000.pdf (masthead: 'TUZLA, SRIJEDA 6. SEPTEMBRA/RUJNA 2000. "
                                          "GODINE'), item 352"},
        "gazette": f"{tk.GAZETTE_NAME} 18/23 – drugi prečišćeni tekst, 7/24",
    },
    VETERANS: {
        "title": "Закон о допунским правима бранилаца и чланова њихових породица",
        "issue": "8/26", "item": "537", "expected": 68, "next": "538",
        "amendments": (),
        "rejoin": (("престаје примјена Закона о допунским правима бораца", "- бранилаца и чланова"),),   # čl. 66 st. 1
        "published": {"issue": "3/07", "date": "2007-03-30",
                      "source": tk.SITE + "2007/kanton3-07.pdf (masthead: 'TUZLA, PETAK, 30. OŽUJAK 2007. GODINE'), item 26"},
        "gazette": f"{tk.GAZETTE_NAME} 8/26 – treći prečišćeni tekst",
        "consolidation": {
            "status": "official",
            "by": "Assembly of Tuzlanski kanton (its Legislative Commission, Zakonodavno-pravna komisija)",
            "by_bs": "Zakonodavno-pravna komisija Skupštine Tuzlanskog kantona",
            "label": "(трећи пречишћени текст)",
            "evidence": "Законодавно-правна комисија Скупштине Тузланског кантона, на сједници одржаној 15.5.2026. године, "
                        "утврдила је трећи пречишћени текст",
        },
    },
}

ITEM = re.compile(r"^(–|•|\d{1,2}\.|[a-zčćđšž]\))\s")
SUBTITLE = re.compile(r"^[a-i]\) [A-ZČĆĐŠŽ]")
FIRST_CHAPTER = "ПОГЛАВЉЕ I ОПШТЕ ОДРЕДБЕ"


def url(number: str) -> str:
    return tk.SITE + FILES[number][0]


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(url(number), folder / "raw" / tk.raw_name(number), offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != FILES[number][1]:
        raise SystemExit(f"{number} has SHA-256 {digest}, expected {FILES[number][1]}")
    return raw


_issue_lines = tk.issue_lines


def issue_lines(raw: bytes, number: str):
    """The issue's lines; in 18/23 the list dash is written '–', and items the text layer runs together on one line
    (čl. 86 st. 2, čl. 108 st. 1) start a line each."""
    lines, hyphens = _issue_lines(raw, number)
    if number == "18/23":
        lines = [part.replace(DASH, "–") for line in lines for part in re.split(rf" (?={DASH} )", line)]
    return lines, hyphens


def by_position(articles: list[dict]) -> None:
    """One entry per printed paragraph: a line that is no list item starts a paragraph; a sub-title at an article's end
    belongs to the articles after it (within the same section)."""
    subtitle, section = None, None
    for a in articles:
        if a.get("section") != section:
            subtitle, section = None, a.get("section")
        if subtitle:
            a["section"] = f"{section} / {subtitle}"
        lines = "\n".join(a["paragraphs"]).split("\n")
        if len(lines) > 1 and SUBTITLE.match(lines[-1]) and not lines[-1].endswith((";", ".")):
            subtitle = lines.pop()
        paragraphs: list[str] = []
        for line in lines:
            if ITEM.match(line):
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
        a["paragraphs"] = paragraphs


def chapters(articles: list[dict]) -> None:
    """The veterans' law: 'ПОГЛАВЉЕ I', which the layout joins to the title, is put back on čl. 1–4, and the 'Одјељак'
    of chapter II is kept under its chapter."""
    chapter = FIRST_CHAPTER
    for a in articles:
        part = a.get("part")
        if part is None:
            part = chapter
        elif part.startswith("ПОГЛАВЉЕ"):
            chapter = part
        elif part.startswith("Одјељак"):
            part = f"{chapter} / {part}"
        else:
            raise SystemExit(f"{a['article']}: part {part!r}")
        a["part"] = part
        order = ("article", "part", "section", "heading", "paragraphs")
        items = {k: a[k] for k in order if k in a}
        a.clear()
        a.update(items)


def build(slug: str, offline: bool) -> None:
    act = ACTS[slug]
    folder = tk.ROOT / "corpus" / tk.JURISDICTION / slug
    articles, report = tk.act_articles(fetch(act["issue"], folder, offline), act)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    (by_position if slug == SOCIAL else chapters)(articles)
    log = []
    if act["amendments"]:
        texts = {n: tk.amending_text(fetch(n, folder, offline), key, n) for n, key in act["amendments"]}
        edits = json.loads((HERE / "amendments" / f"{tk.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    joined = [j for j in report["joined"] if "пречишћени текст)" not in j and "prečišćeni tekst)" not in j
              and not j.startswith("'^'")]
    print(f"{slug}: {count_articles(articles)} articles; joined {len(joined)}; kept {report['kept']}; {len(log)} edits")
    meta = {
        "title": act["title"],
        "jurisdiction": tk.JURISDICTION,
        "rank": "law",
        "gazette": act["gazette"],
        "source_urls": [url(act["issue"])] + [url(n) for n, _ in act["amendments"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "published": act["published"],
        "consolidated": not act["amendments"],
        **({"consolidation": act["consolidation"]} if "consolidation" in act else {}),
        **({"paragraphs_by_position": True} if slug == SOCIAL else {}),
        "articles": count_articles(articles),
        "notes": NOTES[slug] + [
            SOURCES,
            "Text as extracted (scripts/corpus/tk_social_protection.py, the layout functions of tk_education.py): the "
            "issue's text layer; running headers and page numbers dropped; the Commission's enacting clause and signature "
            "above the title are left out.",
            f"Lines rejoined where the layout step broke a sentence ({len(joined)}): " + "; ".join(joined) + ".",
            "Hyphens at line ends kept, as compounds' (" + ", ".join(report["kept"]) + ")." if report["kept"] else
            "No line of the act ends in a hyphen.",
            CHECK[slug],
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    tk.issue_lines = issue_lines
    for slug in ACTS:
        if args.only in (None, slug):
            build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
