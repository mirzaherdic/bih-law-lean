#!/usr/bin/env python3
"""Ingests the law of Srednjobosanski kanton on fire protection and firefighting (15/12; MH-1726, MH-1731).

  python3 scripts/corpus/sbk_fire_protection.py [--offline]

Text: the whole issue Službene novine Srednjobosanskog kantona 15/12 of 7. 12. 2012 (items 470, 471), which the canton's own
civil protection administration posts; its site often does not answer, so the file is read from the Wayback Machine. Each page
prints the Bosnian edition in the left column and the Croatian one in the right; the left one is read. A paragraph, an item
and a title start with an indent, a chapter title at the margin. --offline uses the file in the act's raw/ folder.
Before MH-1731 the act was the copy sent to the vote (Kanton Sarajevo's civil protection administration), which differs.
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
import pdf_text  # noqa: E402
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles, split_articles  # noqa: E402

FOLDER = ROOT / "corpus" / "canton-srednjobosanski" / "zakon-o-zastiti-od-pozara-i-vatrogastvu"
ORIGINAL = "https://kucz.sbk-ksb.gov.ba/wp-content/uploads/2024/05/ZAKON-KSB-O-ZOP-i-VATROGASTVU.pdf"
URL = "https://web.archive.org/web/20260110142920id_/" + ORIGINAL
JUDGMENT = "https://www.sbk-ksb.gov.ba/media/documents/Binder_6.pdf"
NAME = "sn-sbk-15-2012.pdf"
SHA256 = "f6b5e22b18b12cb176eafdbe10759091442fded8193fe189332c7fe7f84286f7"
PAGES = (3, 69)          # of the file: the law, issue pp. 1363-1429
MIDDLE, TOP = 300, 760   # the left column; the running header is above TOP
TITLE = re.compile(r"(POGLAVLJE [IVX]+\.|Odjeljak [A-Z]\.) ")
HEADING = re.compile(r"Član \d+\.$")

NOTES = [
    "Law of the Assembly of Srednjobosanski kanton, Službene novine Srednjobosanskog kantona 15/12 of 7. 12. 2012 (item 471, pp. 1363-1429, "
    "Broj: 01-02-531/12 of 2. 11. 2012; adopted at the XVIII session on 30. 10. 2012; promulgated by the Ukaz of 2. 11. 2012, item 470, p. 1362, "
    "Broj: 01-02-530/12). In force on the eighth day after publication (čl. 165), 15. 12. 2012. Bosnian edition, the left column of the "
    "issue. The whole issue is posted by the canton's civil protection administration; read from its copy in the Wayback Machine.",
    "Until MH-1731 the act was the text sent to the vote (posted by Kanton Sarajevo's civil protection administration), with čl. 1, 112 and "
    "114 as the Constitutional Court of the FBiH quotes them. The two texts have the same 165 articles, paragraphs and items; the published one is "
    "edited in language throughout. What it changes in substance: čl. 37 st. (2) no longer asks for the expert opinion beside the inspection's "
    "certificate; čl. 49 drops 'a najmanje dva puta godišnje'; čl. 50 st. (2) adds the voluntary unit to those informed; čl. 73 st. (3) has the "
    "commander of the unit, not the Kantonalna uprava, issue the card; čl. 78 st. (3) asks for the commander's consent ('uz saglasnost'), not an "
    "agreement; čl. 104 cites the canton's law taking over the civil service law (7/11); čl. 112 st. (1) has 10%, not 15%.",
    "Judgment U-54/23 of 4. 4. 2024 (Službene novine SBK 6/24, 29. 5. 2024, item 771): čl. 112 and 114 of this law violated the right to "
    "local self-government of Općina Travnik, since they impose obligations without the funds to carry them out. The same judgment dismisses the "
    "request against čl. 112 and 114 of the FBiH law 64/09 as already decided. The articles stay in the text as printed. The judgment quotes čl. 1, "
    "112 and 114 with the same rules and numbers as the issue, in slightly other words ('uređuju se organizovanje', 'uslova', 'plate').",
    "Kept as printed, among others: 'registovano' (čl. 31), 'općinski organa' (čl. 45), 'Zakon o preuzimanja Zakona' (čl. 104), 'pasivnog "
    "dežurstvu' (čl. 112). Čl. 39 cites 'Zakon o građenju' 11/05 and čl. 145 the ZUP of 2/98 and 48/99. The deadlines of čl. 159 and 160 run from "
    "the entry into force of the FBiH law 64/09, that is from 2009. 8/19 cites 'stava (1) člana 12.', but čl. 12 is printed with one unnumbered "
    "paragraph.",
    "Amendment check (2026-12-25, MH-1726): the texts of the issues of 2013 to 13/26 that the Government posts (225 files) were "
    "searched for the title in Bosnian and Croatian: no amending law, correction or repeal, and acts of 2026 cite 15/12 alone. Not "
    "read: 16/12 to the end of 2012 and the issues not posted; the correction in 17/12, which acts cite for another law of 15/12 (item 473), was "
    "not found (MH-1731), and no act cites it for this law.",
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


def bosnian_lines(raw: bytes) -> list[str]:
    """The law's paragraphs in the left column, from 'POGLAVLJE I.' to the signature."""
    out: list[str] = []
    for _, _, lines in pdf_text.page_lines(raw, skip_white=True)[PAGES[0] - 1:PAGES[1]]:
        column = sorted((line for line in lines if line.x0 < MIDDLE and line.y < TOP), key=lambda line: -line.y)
        margin = min(line.x0 for line in column)
        for line in column:
            text = line.text
            if not out and not text.startswith("POGLAVLJE I."):
                continue
            if text.startswith("Broj: 01-02-"):
                return out
            previous = out[-1] if out else ""
            title = previous.startswith("(") and len(out) > 1 and HEADING.match(out[-2]) and not re.match(r"\(\d+\)", previous)
            open_title = title and previous.count("(") > previous.count(")")
            continues = open_title or (line.x0 - margin < 4 and not TITLE.match(text) and not HEADING.match(previous))
            if continues and previous:
                # the gazette divides no word: a hyphen at a line end is a compound's own
                out[-1] = previous + ("" if previous.endswith("-") else " ") + text
            else:
                out.append(text)
    raise SystemExit("the law's signature was not found")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    articles = split_articles(bosnian_lines(fetch(args.offline)))
    if check_sequence(articles) or count_articles(articles) != 165:
        raise SystemExit(f"{count_articles(articles)} articles, expected 165: {check_sequence(articles)[:5]}")
    if any(not article.get("heading") for article in articles):
        raise SystemExit("an article without its title")
    path = FOLDER / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": "Zakon o zaštiti od požara i vatrogastvu Srednjobosanskog kantona", "jurisdiction": "canton-srednjobosanski",
        "rank": "law", "gazette": "Službene novine Srednjobosanskog kantona 15/12",
        "published": {"issue": "15/12", "date": "2012-12-07",
                      "source": "the masthead and running headers of the issue ('7. decembra/prosinca 2012. godine')"},
        "source_urls": [URL, ORIGINAL, JUDGMENT],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": 165, "notes": NOTES,
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (FOLDER / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
