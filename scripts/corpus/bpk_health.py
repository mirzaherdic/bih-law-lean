#!/usr/bin/env python3
"""Ingests the health insurance institute's law of Bosansko-podrinjski kanton Goražde (roadmap phase 5; MH-758).

  python3 scripts/corpus/bpk_health.py [--offline]

  * Zakon o Kantonalnom zavodu zdravstvenog osiguranja, 8/97 (item 203; 26 articles), with the amending laws 8/99 (item
    249) and 5/16 (item 274, printed only in Cyrillic), applied by amend.py
    (scripts/corpus/amendments/canton-bosansko-podrinjski-<slug>.json).

8/97 and 8/99 are not in the Government's gazette archive. The canton's Ministry for social policy and health posts the
law with both amendments as a 12-page scan with no text layer: pages 1-4 the gazette pages of 8/97, pages 5-8 a typescript
of 8/99, pages 9-12 the Assembly's Latin original of 5/16. This recipe:
  1. checks that the scan is the file transcribed (SHA-256, no text layer) and reads 8/97 and 8/99 from their hand
     transcriptions (scripts/corpus/transcribed/);
  2. reads 5/16 from the text layer of the whole issue in the Government's archive;
  3. checks that the words each edit inserts ('words', else 'text' or 'new'), and the words a deletion names, stand in
     the amending law's text, applies the edits and writes meta.json and articles.jsonl ("consolidated": false).

--offline uses the files already in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from bpk_education import ISSUES  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402
from pdf_text import pdf_lines, pypdf  # noqa: E402

JURISDICTION = "canton-bosansko-podrinjski"
SLUG = "zakon-o-kantonalnom-zavodu-zdravstvenog-osiguranja"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
BASE = HERE / "transcribed" / f"{JURISDICTION}-zakon-o-kantonalnom-zavodu-za-zdravstveno-osiguranje-8-97.txt"
AMENDING_99 = (HERE / "transcribed" /
               f"{JURISDICTION}-zakon-o-izmjenama-i-dopunama-zakona-o-kantonalnom-zavodu-zdravstvenog-osiguranja-8-99.txt")
SCAN = ("https://ms.bpkg.gov.ba/media/uploads_ms/2014/03/"
        "21.-Zakon-o-ZZO-BPK-Sl.novine-BPK-Gorazde-8-97-8-99-i-5-16.pdf")
SCAN_FILE = "ZZO_BPK_8-97_8-99_5-16.pdf"
SCAN_SHA256 = "7107c8f204e37086ce672f00ab604cb43e392f85394986202121dfb437b2ba2f"
ISSUE_FILE = "sluzbene-novine-5-16.pdf"

ARTICLE = re.compile(r"^Član (\d+)\.$")
PART = re.compile(r"^[IVX]+ - ")

NOTES = [
    "No consolidated text: the base is the law as published in 8/97 (1. 9. 1997, item 203, pp. 350-353; Assembly, 25. 8. "
    "1997; in force 9. 9. 1997, čl. 26), with the amending laws 8/99 (10. 6. 1999, item 249, p. 213; Assembly, 9. 6. 1999; "
    "čl. 14: in force on the eighth day after publication, 18. 6. 1999) and 5/16 (28. 4. 2016, item 274, p. 903; Assembly, 25. 4. "
    "2016; čl. 8: in force on the eighth day after publication, 6. 5. 2016) applied by scripts/corpus/amend.py from "
    f"scripts/corpus/amendments/{JURISDICTION}-{SLUG}.json, each edit's words found in the amending law's text.",
    "Sources: 8/97 and 8/99 are not in the Government's gazette archive (it holds a few scanned pages for each of the years "
    "1997-2004; the pages of 1999 include the first page and the table of contents of 8/99, which give its date and the "
    "item). Both were transcribed by hand from the 12-page scan without a text layer that the canton's Ministry for social "
    "policy, health, displaced persons and refugees posts ('Zakoni i propisi', no. 21; SHA-256 {sha}): pages 1-4 are the "
    "gazette pages of 8/97; pages 5-8 are NOT the gazette page of 8/99 but a typescript of the law with the Assembly's "
    "number (01-02-145/99) and date, marked '8/99' by hand, so the gazette's wording of 8/99 was not read; pages 9-12 are the "
    "Assembly's signed Latin original of 5/16. The transcriptions (scripts/corpus/transcribed/) were read twice against the "
    "scan by the same session, not by a second reader. 5/16 is read from the text layer of the whole issue in the archive, "
    "which prints the law once, in Cyrillic; the words it inserts keep that script, so čl. 3, 6, 17 and 22 mix scripts.",
    "Title: 8/97 prints 'Zakon o kantonalnom Zavodu za zdravstveno osiguranje'; 8/99 čl. 1 changed the name to 'Kantonalni "
    "zavod zdravstvenog osiguranja'. The titles of 8/99 and 5/16 add 'Goražde', which no provision adds to the law's title.",
    "Lost text: in čl. 6 st. 2 indent 7 a punched hole in the scan covers part of the word before 'ugovorima' (an 'o' is "
    "left, with room for about three letters); given as 'o[…] ugovorima', not guessed ('ovim' would fit).",
    "Readings of the scan: the page types the letter 'o' for the digit 0 ('Član 1o.', 'u roku od 3o dana', '6o dana'), read "
    "as 0; some commas print without their tail and are read as commas (čl. 10 'osnivača,', čl. 23 'zakonom,'). Pencil and "
    "pen marks on the pages are left out.",
    "Paragraphs: the law numbers no paragraph and cites them by position (8/99: 'stav 2.', 'alineja 5.'); each line that is "
    "not a dash item starts a paragraph and its items follow it (paragraphs_by_position). The activity code of čl. 6 st. 1 "
    "('84.30 - …') is a line of the sentence that introduces it.",
    "Readings of 8/99: čl. 1 names 'i članu' with no number, read as čl. 1; čl. 5 types 'U članu 5.', corrected by hand to 6 "
    "(čl. 5 has no indents); in čl. 6 indent 6 the words are added after the first 'plate' (8/99 quotes 'plaće'); čl. 10 "
    "names indent 3 of čl. 15 for words that stand in indent 2; čl. 13 changes 'Pravila' to 'Statut' in čl. 23 st. 1 and 2 and čl. "
    "25, put in the sentence's case.",
    "Left inconsistent by the amendments, kept: čl. 13 st. 2 has nine members since 8/99, while the indents of čl. 14 st. 2 "
    "still add up to seven; čl. 23 st. 3 still has the Government consent to the 'Pravila Zavoda', while čl. 15 st. 1 indent 3 has "
    "the board adopt the Statute with the Assembly's consent since 8/99.",
    "Not part of the text: 5/16 čl. 6 (the governing board adopts the Statute or its amendments within 30 days of 5/16's entry "
    "into force) and čl. 7 (the institute enters the changes in the court register).",
    "Kept as printed: 'Goraždžde' (čl. 2 st. 2), 'Zvoda' (čl. 3, 23), 'prvnog', 'odgovornošćuu' (čl. 4), 'na teret Zavod', "
    "'djelu', 'obaveznbog', 'organi , odnosno' (čl. 6), 'raspolagnja', 'poslovnjem' (čl. 9), 'Višak prihod', 'saglsnost' (čl. 11), "
    "'osnivča' (čl. 12), 'odobr' (čl. 14), 'Uprtavni', 'zdrvstvenih', 'sardjuje', 'osigurnja' (čl. 15), 'upustva' (čl. 16), "
    "'osigurnja' (čl. 21), 'su Statut', 'sglasnost' (čl. 23); 'dj' for 'đ' throughout 8/97 and 8/99.",
    "Amendment check (2026-12-22): the text of the issues in the Government's archive (2005 to 15/26, and the few pages of "
    "1997-2004; read for MH-186) searched in Latin and Cyrillic for the law's title. No other amending, repealing or "
    "consolidated text; later acts cite the law as '8/97 i 8/99' (5/12, 8/15, 10/15) and '8/97, 8/99 i 5/16' (6/16, 9/16, 4/17, "
    "3/18, 10/19), and 2/23 still applies its čl. 15. The citation in 5/12 leaves no amendment between 1999 and 2005 open. "
    "Not searchable: the scanned pages of 4/16 and 7/16 and a few issues of 2005 (corpus/sources/canton-bosansko-podrinjski.md).",
]


def fetch(url: str, name: str, offline: bool) -> bytes:
    path = FOLDER / "raw" / name
    if offline:
        return path.read_bytes()
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=300) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def check_file(raw: bytes, name: str, expected: str) -> None:
    digest = hashlib.sha256(raw).hexdigest()
    if digest != expected:
        raise SystemExit(f"{name}: SHA-256 {digest}, not {expected}: read the new file again")


def check_scan(raw: bytes) -> None:
    check_file(raw, SCAN_FILE, SCAN_SHA256)
    pages = pypdf.PdfReader(io.BytesIO(raw)).pages
    if len(pages) != 12 or any(p.extract_text().strip() for p in pages):
        raise SystemExit(f"{SCAN_FILE}: not 12 pages without a text layer")


def transcribed(path: Path) -> list[str]:
    lines = [x for x in path.read_text(encoding="utf8").split("\n")
             if x.strip() and not x.startswith("#") and not x.startswith("=== str. ")]
    return [re.sub(r"(?<=\d)o\b", "0", x) for x in lines]


def articles_of(lines: list[str]) -> list[dict]:
    start = lines.index("O KANTONALNOM ZAVODU ZA ZDRAVSTVENO OSIGURANJE") + 1
    end = next(i for i, x in enumerate(lines) if x.startswith("Broj: "))
    articles: list[dict] = []
    part = ""
    for line in lines[start:end]:
        m = ARTICLE.match(line)
        if m:
            articles.append({"article": f"čl. {m.group(1)}", "part": part, "paragraphs": []})
        elif PART.match(line):
            part = line
        elif line.startswith("- "):
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def text_5_16(raw: bytes) -> str:
    """The amending law 5/16 (item 274) in the issue, from its first article to the signature."""
    text = " ".join(" ".join(pdf_lines(raw)).split())
    start = text.index("Овим се Законом врши измјена и допуна Закона о кантоналном Заводу здравственог осигурања")
    return text[start:text.index("Број:01-02-319/16", start)]


def check_edits(edits: list[dict], texts: dict[str, str]) -> None:
    for e in edits:
        source = texts[e["by"].split()[0]]
        for line in (e.get("words") or e.get("text") or e["new"]).split("\n"):
            words = " ".join(line.split())
            if words not in source and words.rstrip(".") not in source:
                raise SystemExit(f"{e['by']}: {words!r} is not in the amending law's text")


def build(offline: bool) -> int:
    scan = fetch(SCAN, SCAN_FILE, offline)
    check_scan(scan)
    url, _, _, sha = ISSUES["5/16"]
    issue = fetch(url, ISSUE_FILE, offline)
    check_file(issue, ISSUE_FILE, sha)
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    check_edits(edits, {"8/99": " ".join(" ".join(transcribed(AMENDING_99)).split()), "5/16": text_5_16(issue)})
    articles = articles_of(transcribed(BASE))
    log = amend.apply(articles, edits)
    problems = check_sequence(articles)
    if problems or len(articles) != 26:
        raise SystemExit(f"{len(articles)} articles; {problems}")
    meta = {
        "title": "Zakon o Kantonalnom zavodu zdravstvenog osiguranja",
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": "Službene novine Bosansko-podrinjskog kantona Goražde 8/97, 8/99, 5/16",
        "source_urls": [SCAN, url],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": [n.replace("{sha}", SCAN_SHA256) for n in NOTES] + ["Edits applied: " + "; ".join(log) + "."],
        "published": {"issue": "8/97", "date": "1997-09-01",
                      "source": "the running head of the gazette pages ('Broj 8 - strana 350', '01. septembar 1997.')"},
        "paragraphs_by_position": True,
    }
    FOLDER.mkdir(parents=True, exist_ok=True)
    (FOLDER / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles),
                                           encoding="utf8")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles; {len(log)} edits")
    return 0


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    sys.exit(build(parser.parse_args().offline))
