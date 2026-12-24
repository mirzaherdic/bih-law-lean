#!/usr/bin/env python3
"""Ingests the FBiH Zakon o ustanovama socijalne zaštite Federacije BiH, Službene novine FBiH 64/22 (MH-1549).

  python3 scripts/corpus/fbih_social_institutions.py [--offline] [--dump]

Source: the gazette pages posted by the Federal Ministry of Labour and Social Policy: the whole Bosnian text and the
beginning of the Croatian one (to čl. 3). The text layer is Unicode; the script joins the lines the columns and pages
break and puts back the hyphens of two compounds. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import re
import ssl
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pdf_text  # noqa: E402
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles  # noqa: E402

URL = "https://api.fmrsp.gov.ba/files/98090831-b9be-4e14-80d3-872682bea259"
# The server does not send its intermediate certificate; it is added, and the chain is verified as usual.
INTERMEDIATE = "http://crt.sectigo.com/SectigoPublicServerAuthenticationCADVR36.crt"
SLUG = "zakon-o-ustanovama-socijalne-zastite-federacije-bosne-i-hercegovine"
TITLE = "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine"
FIRST = "I. OPŠTE ODREDBE"
ARTICLES = 94
# Compounds hyphenated at a line end, which the text layer joins without their hyphen; (old, new, times).
FIXES = [
    ("dijagnostičkoopservacijskog", "dijagnostičko-opservacijskog", 2),   # as in čl. 17 st. 1
    ("radnookupacionih", "radno-okupacionih", 1),                         # as in čl. 18 st. 3
]
HEADING = re.compile(r"Član (\d+)\.")
PART = re.compile(r"[IVX]+\. [A-ZČĆŽŠĐ ]+")
TITLE_LINE = re.compile(r"\((?!\d+\))([^()]+)\)(?: (.+))?")
PARAGRAPH = re.compile(r"\(\d+\) ")
ITEM = re.compile(r"[a-z]\) ")
NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 64/22 of 12. 8. 2022 (act 1502), in force on the "
    "eighth day after publication (čl. 94), 20. 8. 2022. It governs the five federal institutions of čl. 4 only; what it does not "
    "regulate falls under the Zakon o osnovama socijalne zaštite (36/99) and the Zakon o ustanovama of RBiH (6/92, 8/93, 13/94) (čl. 86 "
    "st. 1). It ended the Zakon o preuzimanju prava i obaveza osnivača nad ustanovama socijalne zaštite u FBiH 31/08, 27/12 (čl. 93).",
    "Text: gazette pages with a Unicode text layer posted by the Federal Ministry of Labour and Social Policy, as published "
    "(scripts/corpus/fbih_social_institutions.py). The Bosnian text is taken; the file goes on with the Croatian text only to čl. 3, so "
    "the other language versions were not compared.",
    "Amendments: none found in the act lists of Službene novine FBiH 2022–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match "
    "'(UKAZ|ZAKON|ISPRAVK|TUMAČENJ|PRESUD).*(SOCIJALN|USTANOVA)', read 2026-12-24, MH-1549; issues 2022/004 and 005, before this law, "
    "are the only ones not conclusive). The lists give titles only, so a change made inside another act would not show.",
    "Corrected: the hyphens of 'dijagnostičko-opservacijskog' (čl. 11 st. 2, 89 st. 3) and 'radno-okupacionih' (čl. 6 st. 3), printed at "
    "a line end. Kept as printed: a second paragraph '(3)' in čl. 15 and a second '(2)' in čl. 62 (followed by '(3)' and '(4)'); "
    "'stručni rad koje se realizuje' (čl. 6 st. 3), 'u čije se nadzorni odbor' (čl. 56 i)), 'se dužne' (čl. 71 st. 1), 'podake' (čl. 83 n)).",
    "References wrong as printed: čl. 86 st. 1 cites the amendment 54/04 of 36/99 as '59/04'; čl. 89 st. 1 cites čl. 6 st. 6 (it has "
    "five; the rulebook is in st. 5); čl. 66 st. 6 cites 'registra iz stava (2)' (it is in st. 5); čl. 69 st. 9, 10 and 11 cite st. 7, "
    "7 and 8 where the plan is in st. 8 and the consent in st. 9 and 10; čl. 79 st. 2 cites tačka d) for the preventive activities of f); čl. 38 st. 6 "
    "gives the objection to the person 'iz stava (4)' where st. 5 names the persons; čl. 86 st. 2, 7, 8 and 14 cite čl. 26, 65, 71 and "
    "21 for the subjects of čl. 27, 66, 72 and 22 (coercion, financing, audit, purchase of medicines).",
]


def fetch() -> bytes:
    context = ssl.create_default_context()
    with urllib.request.urlopen(INTERMEDIATE, timeout=60) as response:
        context.load_verify_locations(cadata=ssl.DER_cert_to_PEM_cert(response.read()))
    request = urllib.request.Request(URL, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180, context=context) as response:
        return response.read()


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part, k = "", 0
    while k < len(lines):
        line = lines[k]
        k += 1
        if PART.fullmatch(line):
            part = line
            while not HEADING.fullmatch(lines[k]):   # a title set in two lines
                part += " " + lines[k]
                k += 1
        elif m := HEADING.fullmatch(line):
            title = TITLE_LINE.fullmatch(lines[k])
            if not title:
                raise SystemExit(f"čl. {m[1]}: no title in {lines[k][:60]!r}")
            articles.append({"article": f"čl. {m[1]}", "part": part, "heading": f"({title[1]})",
                             "paragraphs": [title[2]] if title[2] else []})
            k += 1
        elif PARAGRAPH.match(line):
            articles[-1]["paragraphs"].append(line)
        elif ITEM.match(line):
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:   # a paragraph or item continued in the next column or page
            articles[-1]["paragraphs"][-1] += " " + line
    return articles


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDF in raw/ instead of downloading it")
    parser.add_argument("--dump", action="store_true", help="print the lines joined to the one before and the odd numberings")
    args = parser.parse_args()
    folder = ROOT / "corpus" / "fbih" / SLUG
    raw_path = folder / "raw" / "64-22.pdf"
    if not args.offline:
        raw_path.parent.mkdir(parents=True, exist_ok=True)
        raw_path.write_bytes(fetch())
    text = "\n".join(pdf_text.pdf_lines(raw_path.read_bytes()))
    text = text[text.index("\n" + FIRST + "\n") + 1:text.index("\nPredsjedavajući Doma naroda")]
    for old, new, times in FIXES:
        if text.count(old) != times:
            raise SystemExit(f"{old!r} occurs {text.count(old)} times, expected {times}")
        text = text.replace(old, new)
    articles = split(text.split("\n"))
    if check_sequence(articles) or len(articles) != ARTICLES:
        raise SystemExit("irregular article sequence")
    if args.dump:
        for line in text.split("\n"):
            if not (HEADING.fullmatch(line) or PART.fullmatch(line) or PARAGRAPH.match(line) or ITEM.match(line) or TITLE_LINE.fullmatch(line)):
                print("joined:", line[:110])
        for a in articles:
            numbers = [int(m[1]) for p in a["paragraphs"] if (m := re.match(r"\((\d+)\)", p))]
            if numbers != list(range(1, len(numbers) + 1)) or numbers and len(numbers) != len(a["paragraphs"]):
                print(a["article"], "paragraphs", numbers)
            for p in a["paragraphs"]:
                labels = "".join(re.findall(r"\n([a-z])\) ", p))
                if labels != "abcdefghijklmnopqrstuvwxyz"[:len(labels)]:
                    print(a["article"], "items", labels)
        return 0
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": TITLE, "jurisdiction": "fbih", "rank": "law", "gazette": "Službene novine Federacije BiH 64/22",
        "source_urls": [URL],
        "fetched_at": old["fetched_at"] if args.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES,
        "published": {"issue": "64/22", "date": "2022-08-12",
                      "source": "act list of Službene novine FBiH 64/22 on sluzbenilist.ba (gazette_toc.py, MH-1549)"},
    }
    for key in ("validity", "norms_partial"):
        if key in old:
            meta[key] = old[key]
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
