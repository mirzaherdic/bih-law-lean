#!/usr/bin/env python3
"""Ingests the state law on communications, Zakon o komunikacijama (MH-1638).

  python3 scripts/corpus/state_communications.py [--offline]        --offline: split the originals in raw/

Službeni glasnik BiH 31/03 with 75/06, 32/10 and 98/12 applied by amend.py. The base text is the copy of the Federal
Ministry of Culture and Sports; 75/06 is the copy of the state Ministry of Communications and Transport, whose PDF gives
its letters with diacritics as other signs (LETTERS); 32/10 and 98/12 are the act pages of the gazette's site. The build
is procurement.py's (build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
MINISTRY = "https://web.archive.org/web/2020id_/http://www.mkt.gov.ba/Content/OpenAttachment?id={}&lang=bs"
LETTERS = str.maketrans("þýãåüÅ", "čČšžćŽ")   # 75/06: "ýlan 1.", "Sluåbeni", "Vijeüe"
_text_lines = labour_bylaws.text_lines


def text_lines(act: dict, raw: bytes) -> list[str]:
    lines = _text_lines(act, raw)
    return [line.translate(LETTERS) for line in lines] if "ýlan 1." in lines else lines


labour_bylaws.text_lines = text_lines


def headings(act: dict, articles: list[dict]) -> list[str]:
    """Every article has a title on the line under 'Član N.'; čl. 13, 17, 23, 31, 41, 45 and 48 number no paragraph.
    čl. 43: a sentence broken after 'Poglavlja V.' is joined."""
    for a in articles:
        if not a.get("heading"):
            raise SystemExit(f"{a['article']}: no title")
    last = next(a for a in articles if a["article"] == "čl. 43")["paragraphs"]
    if "Poglavlja V.\nZakona" not in last[-1]:
        raise SystemExit("čl. 43: the line break after 'Poglavlja V.' is gone")
    last[-1] = last[-1].replace("Poglavlja V.\nZakona", "Poglavlja V. Zakona")
    return ["čl. 43, last paragraph: the line break of the source after 'Poglavlja V.', inside a sentence, was joined."]


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-komunikacijama",
    "title": "Zakon o komunikacijama",
    "gazette": "Službeni glasnik BiH 31/03, 75/06, 32/10, 98/12",
    "url": "https://fmks.gov.ba/wp-content/uploads/2013/06/41.pdf",
    "published": {"issue": "31/03", "date": "2003-10-21",
                  "source": "act list of Službeni glasnik BiH 31/03 on sluzbenilist.ba (gazette_toc.py, MH-1638)"},
    "start": "I - UVOD I OPĆE ODREDBE",
    "end": "PSBiH broj 82/03",
    "layout": {"numbered_paragraphs": True, "title_below": True},
    "fix": headings,
    "amendments": [
        {"act": "75/06", "file": "75-06.pdf", "url": MINISTRY.format("ab956751-48b0-40a8-9537-3f69d452db5b")},
        {"act": "32/10", "file": "32-10.html", "url": GAZETTE + "0LsYLohz4nh78h779L7ic="},
        {"act": "98/12", "file": "98-12.html", "url": GAZETTE + "vclwItzubYc="}],
    "also": [MINISTRY.format("04a112dc-2a46-42d7-9085-78ab2b2b94bd")],
    "notes": [
        "Base text 31/03: the copy of the Federal Ministry of Culture and Sports (a typeset document, not a gazette page), "
        "compared word by word with the copy of the state Ministry of Communications and Transport (the last of "
        "source_urls; the Ministry's site does not answer from the runner, so its files were read from the Internet "
        "Archive). The two agree but for one list label in čl. 2 st. 2 (here 'q)', in the Ministry's copy 'lj)', between "
        "'p)' and 'r)') and the bullet signs in čl. 23 d). The two were not compared with the gazette page.",
        "75/06: the Ministry's PDF shows letters with diacritics as other signs ('ýlan', 'Sluåbeni', 'Vijeüe'); they are "
        "put back letter by letter (LETTERS in the recipe). 32/10 and 98/12: the act pages of sluzbenilist.ba.",
        "čl. 39 st. 2 as inserted by 32/10 čl. 3 was replaced by 98/12 čl. 1; the text here is the later one.",
        "Kept as printed in the sources: 'kavliteta' (čl. 8 st. 4), 'neophode' (čl. 10 st. 2 a), 'nakadni' (čl. 22 st. 1), "
        "'odgovaran' (čl. 40 st. 1), 'u sljedećim st..' (čl. 43 st. 1). čl. 45 has two paragraphs without numbers; "
        "čl. 30 st. 2, čl. 40 st. 2 and čl. 44 st. 5 go on in a new line without a number.",
        "Amending acts looked for in the act lists of Službeni glasnik BiH 2003 to 2026 (gazette_toc.py --gazette bih "
        "--match KOMUNIKACIJ, 2026-12-25): 75/06, 32/10 and 98/12 only. "
        "Issues whose list was not conclusive: 2007: 17, 25; 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: "
        "27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, "
        "19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, "
        "69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5. The Agency's rule of 23. 9. 2026 "
        "(Službeni glasnik BiH 75/26, act page JcS2pZmZe9Y= of sluzbenilist.ba) cites the law as 31/03, "
        "75/06, 32/10 and 98/12, and all these issues are older.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
