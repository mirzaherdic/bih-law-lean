#!/usr/bin/env python3
"""Ingests the law of Srednjobosanski kanton on communal services (Zakon o komunalnim djelatnostima, 13/13; MH-1453).

  python3 scripts/corpus/sbk_communal.py [--offline]

Why: SBK Zakon o građenju čl. 45 st. 2 lets a building without a building permit be connected to the public water supply
'u skladu sa zakonskim propisima iz navedenih oblasti' (BIH-0770); čl. 32 of this law governs connections.

Text: the Ministry's extract of the issue (Ukaz and law, a text-layer PDF, Bosnian edition) in the Wayback Machine; the
issue is not among those the Government posts. A title printed on the line before an unnumbered paragraph comes out of
the PDF joined to it and is set as the article's heading. --offline uses the file in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles, lines_of, split_articles  # noqa: E402

FOLDER = ROOT / "corpus" / "canton-srednjobosanski" / "zakon-o-komunalnim-djelatnostima"
URL = ("https://web.archive.org/web/20191015170851id_/http://sbk-ksb.gov.ba/images/Propisi_Min.Obnove/"
       "Zakon_o_komunalnim_djelatnostima_SBK_SN_13_2013.pdf")
NAME = "sn-sbk-13-2013-zakon.pdf"
SHA256 = "2850d4ce76c629956eed99d653e187d01a838901a2fb21a2ceed3fa9d960f743"
# sentences the page breaks into two lines: (end of the first line, start of the second)
JOINS = [("projekte prema stavovima (2) i", "(3) člana 34. ovoga zakona."),
         ("KM kaznit će se za prekršaj", "pravno lice – davalac komunalne usluge te upravitelj")]
TITLE = re.compile(r"(\([^()\d][^()]*\)) (.+)", re.S)

NOTES = [
    "Law of the Assembly of Srednjobosanski kanton (XXIX session, 22. 10. 2013; Broj: 01-02-437/13 of 31. 10. 2013, item 455; Ukaz "
    "01-02-436/13, item 454), Službene novine Srednjobosanskog kantona 13/13; in force on the eighth day after publication (čl. 61). "
    "From that day the Zakon o komunalnim djelatnostima of SR BiH (Službeni list SR BiH 20/90) is no longer applied in the canton "
    "(čl. 60).",
    "Text: the extract with the Ukaz and the law posted by the cantonal ministry (Bosnian edition, text layer), read in the Wayback "
    "Machine (capture of 15. 10. 2019; split by scripts/corpus/sbk_communal.py). It prints no issue number or date: '13/13' is in "
    "its file name, and later acts cite 13/13 for other acts of October 2013. `published` is left out. No second copy was "
    "found to compare it with.",
    "Kept as published: 'prirodnim pinom' (čl. 18 st. (1) tač. c)); 'dužni' (čl. 13 st. (3)); 'stavovima (2) i (3) člana 34.' "
    "(čl. 19 st. (2)), though čl. 34 is on meters; no titles on čl. 36 to 40 and 54 to 56.",
    "Amendment check (2026-12-24, MH-1453): the text of the issues of 2013 to 14/26 posted by the Government (1, 2, 4 and 5 only of "
    "2013), extracted in MH-199 and MH-1365, was searched for the title in Bosnian and Croatian ('komunalnim djelatnostima', "
    "'komunalnoj djelatnosti', 'komunalnom gospodarstvu'): no amending or repealing law. Not read: the issues of late 2013 "
    "not posted; 2/17 parts II and III (no text layer).",
    "Connections (čl. 32): the owner must connect the building under the conditions of the regulations on spatial planning and "
    "building, other regulations and the municipal decisions; the request encloses proof of ownership or right of use, 'kao što su' "
    "the building permit, a land-register extract or a contract. The law does not forbid connecting a building without a permit; "
    "the municipal decisions (čl. 14, 59) were not read.",
]


def fetch(offline: bool) -> bytes:
    path = FOLDER / "raw" / NAME
    if offline:
        raw = path.read_bytes()
    else:
        with urllib.request.urlopen(urllib.request.Request(URL, headers={"User-Agent": USER_AGENT}), timeout=60) as response:
            raw = response.read()
    if hashlib.sha256(raw).hexdigest() != SHA256:
        raise SystemExit("the file is not the one that was read")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    lines = lines_of(fetch(args.offline), NAME, "application/pdf")
    lines = lines[next(i for i, line in enumerate(lines) if line.startswith("DIO PRVI")):]
    lines = lines[:next(i for i, line in enumerate(lines) if line.startswith("Broj: 01-02-437/13"))]
    for end, start in JOINS:
        found = [i for i in range(len(lines) - 1) if lines[i].endswith(end) and lines[i + 1].startswith(start)]
        if len(found) != 1:
            raise SystemExit(f"{end!r} / {start!r} found {len(found)} times")
        lines[found[0]:found[0] + 2] = [lines[found[0]] + " " + lines[found[0] + 1]]
    articles = split_articles(lines)
    if check_sequence(articles) or count_articles(articles) != 61:
        raise SystemExit(f"{count_articles(articles)} articles, expected 61: {check_sequence(articles)[:5]}")
    for at, article in enumerate(articles):
        title = TITLE.fullmatch(article["paragraphs"][0])
        if "heading" not in article and title:
            article["paragraphs"][0] = title.group(2)
            rest = {"heading": title.group(1), "paragraphs": article.pop("paragraphs")}
            articles[at] = {**article, **rest}
    path = FOLDER / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": "Zakon o komunalnim djelatnostima", "jurisdiction": "canton-srednjobosanski", "rank": "law",
        "gazette": "Službene novine Srednjobosanskog kantona 13/13", "source_urls": [URL],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": 61, "notes": NOTES,
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity", "published") if key in previous})
    (FOLDER / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
