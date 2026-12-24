#!/usr/bin/env python3
"""Ingests the FBiH Zakon o električnoj energiji Federacije Bosne i Hercegovine (60/23; MH-1453).

  python3 scripts/corpus/fbih_electricity.py [--offline] [--compare]

Why: SBK Zakon o građenju čl. 45 st. 2 lets a building without a building permit be connected to the electricity network
'u skladu sa zakonskim propisima iz navedenih oblasti' (BIH-0770); čl. 78 of this law says when that may be done.

Text: the HTML page of the law in the Government's 2023 register, split by fetch_act.split_articles. The page prints a
part and its first chapter as one centred paragraph; they are put on lines of their own.
--compare prints every word or punctuation mark in which the gazette pages (Elektroprivreda BiH's copy, a text-layer
PDF) differ from it. --offline uses the files in the act's raw/ folder.
"""
import argparse
import datetime as dt
import difflib
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles, lines_of, split_articles  # noqa: E402

FOLDER = ROOT / "corpus" / "fbih" / "zakon-o-elektricnoj-energiji-federacije-bosne-i-hercegovine"
TITLE = "Zakon o električnoj energiji Federacije Bosne i Hercegovine"
PAGE = "https://fbihvlada.gov.ba/bs/8-zakon-o-elektricnoj-energiji-federacije-bosne-i-hercegovine"
GAZETTE_PAGES = ("https://www.epbih.ba/upload/documents/Zakon%20o%20elektricnoj%20energiji%20FBiH_%20br.%2060_2023"
                 "%20od%2009.08.2023.pdf")
GAZETTE_SHA256 = "010a63fb6df99dbfb12e5d41b015c75385fe33a8b23c17638c48cc367a456492"
START, FORCE, SIGNATURE = "DIO PRVI", "Ovaj zakon stupa na snagu", " Predsjedavajuća"

NOTES = [
    "Law of the Parliament of the Federation of BiH (House of Representatives 6. 7. 2023, House of Peoples 31. 7. 2023; Ukaz "
    "01-02-1-360-01/23 of 4. 8. 2023), Službene novine Federacije BiH 60/23 of 9. 8. 2023, in force on the eighth day after "
    "publication (čl. 174). It repealed the Zakon o električnoj energiji u Federaciji BiH 66/13, 94/15, 54/19, 1/22 and 61/22 "
    "except its čl. 42 (čl. 173, not ingested).",
    "Text: the law's page in the Government of FBiH's register for 2023 (fbihvlada.gov.ba), not a gazette page; split by "
    "scripts/corpus/fbih_electricity.py. Compared word by word (--compare) with the gazette pages 60/23 (text-layer PDF posted by "
    "the public company Elektroprivreda BiH): only the hyphens of 'odgojno-obrazovnih' and 'stambeno-poslovne', which the page breaks at a line end, differ. The State Electricity Regulatory Commission's copy of the same pages "
    "(derk.ba, to čl. 170 st. (1)) agrees too.",
    "Kept as published: čl. 166 'v) ovog zakonai'; no title on čl. 163 to 165; no comma after two items of čl. 171.",
    "Amendment check (2026-12-24, MH-1453): the act lists of Službene novine FBiH 2002 to 2026 on sluzbenilist.ba "
    "(gazette_toc.py --gazette fbih --match ELEKTRIČN) show no act amending 60/23.",
    "Connections: čl. 78 forbids connecting a building without a building permit to the distribution network (st. (1)) and allows a "
    "temporary connection where no planning documents were adopted or the building is being legalised (st. (2)). The Opšti uslovi "
    "za isporuku i snabdijevanje električnom energijom (59/24, 43/25; čl. 112), ingested in MH-1456, repeat both rules (their čl. 44).",
]


def source(name: str, url: str, offline: bool) -> bytes:
    path = FOLDER / "raw" / name
    if offline:
        return path.read_bytes()
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": USER_AGENT}), timeout=60) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def law_lines(raw: bytes, name: str, content_type: str) -> list[str]:
    lines = lines_of(raw, name, content_type)
    lines = lines[next(i for i, line in enumerate(lines) if line.startswith(START)):]
    last = lines.index("Član 174.")
    ending = next(i for i in range(last, len(lines)) if FORCE in lines[i])
    return lines[:ending] + [lines[ending].split(SIGNATURE)[0]]


def words(lines: list[str]) -> list[str]:
    return re.findall(r"\w+|[^\w\s]", " ".join(lines))


def compare(lines: list[str], offline: bool) -> None:
    raw = source("sn-fbih-60-2023.pdf", GAZETTE_PAGES, offline)
    if hashlib.sha256(raw).hexdigest() != GAZETTE_SHA256:
        raise SystemExit("the gazette pages are not the file that was read")
    ours, theirs = words(lines), words(law_lines(raw, "sn-fbih-60-2023.pdf", "application/pdf"))
    for kind, a, b, c, d in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
        if kind != "equal":
            print(" ".join(ours[max(0, a - 5):a]), "[", " ".join(ours[a:b]), "|", " ".join(theirs[c:d]), "]", " ".join(ours[b:b + 3]))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--compare", action="store_true")
    args = parser.parse_args()
    lines = law_lines(source("fbihvlada.html", PAGE, args.offline), "fbihvlada.html", "text/html")
    if args.compare:
        compare(lines, args.offline)
        return 0
    split = [part for line in lines
             for part in (re.split(r" (?=POGLAVLJE [IVX]+\.)", line) if line.startswith("DIO ") else [line])]
    articles = split_articles(split)
    if check_sequence(articles) or count_articles(articles) != 174:
        raise SystemExit(f"{count_articles(articles)} articles, expected 174: {check_sequence(articles)[:5]}")
    path = FOLDER / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": TITLE, "jurisdiction": "fbih", "rank": "law", "gazette": "Službene novine Federacije BiH 60/23",
        "source_urls": [PAGE, GAZETTE_PAGES],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": 174, "notes": NOTES,
        "published": {"issue": "60/23", "date": "2023-08-09",
                      "source": "sluzbenilist.ba act list ('60/23 [9.8.2023.]') and the gazette pages (MH-1453)"},
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (FOLDER / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
