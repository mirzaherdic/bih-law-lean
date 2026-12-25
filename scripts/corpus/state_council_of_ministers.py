#!/usr/bin/env python3
"""Ingests the state law on the Council of Ministers and the decision that founds its Appeals Council (MH-2116).

  python3 scripts/corpus/state_council_of_ministers.py [--offline] [--only law|appeals]

law      Zakon o Vijeću ministara Bosne i Hercegovine: the Parliamentary Assembly's unofficial consolidated text (November
         2022). Three passages it prints struck through (struck_text.py) are taken out by amend.py.
appeals  Odluka o formiranju Žalbenog vijeća pri Vijeću ministara Bosne i Hercegovine 75/18, with 20/19 and 24/24 applied,
         from the act pages of sluzbenilist.ba.
The build is procurement.py's (build_act), the edits are in scripts/corpus/amendments/. --offline splits the originals in
raw/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

PARLIAMENT = "https://www.parlament.ba/law/"
GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
MPR = ("https://web.archive.org/web/2020id_/http://www.mpr.gov.ba/userfiles/file/Biblioteka/zakoni/bh/"
       "ZAKON%20O%20VIJECU%20MINISTARA%2030-03/")
OHR = "https://www.ohr.int/"
OHR_81_07 = OHR + "odluka-o-donosenju-zakona-o-izmjenama-i-dopunama-zakona-o-vijecu-ministara-bosne-i-hercegovine/"
OHR_94_07 = OHR + "odluka-o-donosenju-autenticnog-tumacenja-zakona-o-izmjenama-i-dopunama-zakona-o-vijecu-ministara-bosne-i-hercegovine/"
UNREAD = ("2007: 17, 25; 2012: 72; 2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; "
          "2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, "
          "48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5")
# (article, end of a line, start of the next): line breaks inside a paragraph, as the 30/03 text and the amending laws print it
JOINS = [
    ("čl. 5", "članom III Aneksa", "4. toga sporazuma"),
    ("čl. 9", "(u daljem tekstu:", "Predstavnički dom) u novom sastavu."),
    ("čl. 22", "Stalna tijela su:", "Direkcija za EU integracije, Generalni sekretarijat"),
    ("čl. 27", "slijedećih ministarstava:", "Ministarstvo za vanjsku trgovinu"),
    ("čl. 43a", "prema odredbama Glave", "14. Uputstva stranama"),
]
# (article whose last lines are the titles, new division or None, section title, the articles it covers)
OFFICES = "UREDI, SLUŽBE I RADNA TIJELA"
RELATIONS = "ODNOSI VIJEĆA MINISTARA I DRUGIH TIJELA U BiH"
TITLES = [
    ("čl. 22", None, "Direkcija za EU integracije", ["čl. 23"]),
    ("čl. 23", None, "Generalni sekretarijat", ["čl. 24"]),
    ("čl. 24", None, "Ured za zakonodavstvo", ["čl. 25"]),
    ("čl. 25", None, "Odbor za unutrašnju politiku", ["čl. 26"]),
    ("čl. 26", None, "Odbor za ekonomiju", ["čl. 27"]),
    ("čl. 33", RELATIONS, "Odnosi sa Parlamentarnom skupštinom Bosne i Hercegovine", ["čl. 34", "čl. 35", "čl. 36", "čl. 37", "čl. 38"]),
    ("čl. 38", RELATIONS, "Odnosi s drugim tijelima", ["čl. 39", "čl. 40", "čl. 41", "čl. 42"]),
]


def pop(article: dict, line: str) -> None:
    if article["paragraphs"].pop() != line:
        raise SystemExit(f"{article['article']}: does not end with the line {line!r}")


def titles(articles: list[dict]) -> None:
    """Puts titles printed in small letters, read as paragraphs, on the articles they stand over; restores the first division."""
    by_id = {a["article"]: a for a in articles}
    for ident, part, section, covered in TITLES:
        pop(by_id[ident], section)
        if part and ident == "čl. 33":
            pop(by_id[ident], part)
        for name in covered:
            if part:
                by_id[name]["part"] = part
            by_id[name]["section"] = section
    for name in ("čl. 1", "čl. 2", "čl. 3", "čl. 4"):
        by_id[name]["part"] = LAW["start"]


def second_pair(articles: list[dict]) -> None:
    """'Član 27.a' and 'Član 27.b', read as lines of čl. 27b, become entries of their own after it."""
    i = next(k for k, a in enumerate(articles) if a["article"] == "čl. 27b")
    lines = articles[i]["paragraphs"]
    a, b = lines.index("Član 27.a"), lines.index("Član 27.b")
    articles[i]["paragraphs"] = lines[:a]
    articles[i + 1:i + 1] = [{"article": "čl. 27a", "part": OFFICES, "paragraphs": lines[a + 1:b]},
                             {"article": "čl. 27b", "part": OFFICES, "paragraphs": lines[b + 1:]}]


def order(articles: list[dict]) -> None:
    """The fields of each entry in the order of corpus/README.md."""
    keys = ("article", "part", "section", "heading", "paragraphs")
    articles[:] = [{k: a[k] for k in keys if k in a} for a in articles]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Joins the paragraphs a line break of the source splits (JOINS), places the titles and the second čl. 27a, 27b."""
    titles(articles)
    second_pair(articles)
    order(articles)
    for ident, end, start in JOINS:
        a = next(a for a in articles if a["article"] == ident)
        text = "\0".join(a["paragraphs"])
        found = [mark for mark in ("\0", "\n") if text.count(end + mark + start) == 1]
        if len(found) != 1:
            raise SystemExit(f"{ident}: no line break between {end!r} and {start!r}")
        a["paragraphs"] = text.replace(end + found[0] + start, end + " " + start).split("\0")
    return ["Line breaks of the source inside a paragraph joined: " + "; ".join(f"{i} ('{e} | {s}')" for i, e, s in JOINS) + "."]


LAW = {
    "jurisdiction": "state",
    "slug": "zakon-o-vijecu-ministara-bosne-i-hercegovine",
    "title": "Zakon o Vijeću ministara Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 38/02, 30/03, 42/03, 81/06, 76/07, 81/07, 94/07, 24/08",
    "url": PARLIAMENT + "DownloadDocument?lawDocumentId=b6d409a8-c14a-41f7-85f7-931d27ec058d&langTag=bs",
    "published": {"issue": "38/02", "date": "2002-12-18",
                  "source": "act list of Službeni glasnik BiH 38/02 on sluzbenilist.ba (gazette_toc.py, MH-2116)"},
    "consolidated": True,
    "start": "PRAVA I DUŽNOSTI VIJEĆA MINISTARA",
    "end": "*",
    "layout": {"line_paragraphs": True},
    "fix": fix,
    "amendments": [
        {"act": "81/06", "file": "81-06.pdf", "url": MPR + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20Vijecu%20ministara%20-%2081-.pdf"},
        {"act": "81/07", "file": "81-07.html", "url": OHR_81_07},
    ],
    "also": [PARLIAMENT + "LawDetails?lawId=1192", MPR + "Zakon%20o%20Vijecu%20ministara%20BiH%20-%2030-03.pdf",
             MPR + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20Vijecu%20ministara%20-%2042-.pdf",
             MPR + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20VMBiH%20-%2076-07.pdf",
             MPR + "Zakon%20o%20izmjeni%20Zakona%20o%20VMBiH%20-%2024-08.pdf", OHR_94_07],
    "notes": [
        "Enacted by the High Representative (38/02, 18. 12. 2002, in force from 3. 12. 2002, čl. 47) and adopted by the Parliamentary Assembly of BiH "
        "(30/03, 10. 10. 2003); amended by 42/03, two laws in 81/06, 76/07, the High Representative's decision in 81/07 and 24/08.",
        "The text is the Parliamentary Assembly's 'Neslužbeni prečišćeni tekst' (novembar 2022., parlament.ba, law 1192), an unofficial "
        "text for internal use.",
        "It prints three deleted passages struck through (struck_text.py); they are taken out here by the edits below: čl. 9 st. 5 and čl. 10 st. 3 "
        "(81/06 čl. 1, 2) and the end of čl. 16 st. 3 (81/07 čl. 4).",
        "Compared word by word with the Ministry of Justice's copy of 30/03 (its law library, through the Wayback Machine; a retyped copy, not a gazette "
        "page) and, for the differences, with the same library's copies of 42/03, 81/06 (the law on appointments), 76/07 and 24/08 and the Bosnian text of "
        "81/07 on ohr.int: every difference is one those acts make, but for a comma after 'ovim Zakonom' that 81/07 čl. 1 has in čl. 7 st. 3, 'koju' for "
        "'koje' in 30/03 čl. 7 st. 4 and a slip of 30/03 in čl. 18 st. 2 ('konsensusoma'). Not read: the second law in 81/06, which wrote the first "
        "čl. 27a and 27b and the words 'Direkcija za ekonomsko planiranje' in čl. 22 st. 2.",
        "94/07 (10. 12. 2007) is the High Representative's authentic interpretation of 81/07. It changes no words of the law but has the force of law: it "
        "reads čl. 14, 15, 16, 18 and 32 (the chair's replacement is for temporary absence only; quorum; when a session may be put off). Read on ohr.int; "
        "whoever builds on those articles must read it too.",
        "Two pairs of articles have the same numbers: 'Član 27a.', 'Član 27b.' (Direkcija za ekonomsko planiranje, 81/06) and 'Član 27.a', 'Član 27.b' "
        "(Ured koordinatora Brčko Distrikta, 76/07 čl. 4). The first pair comes first. 24/08 replaces st. 3 of the first čl. 27b.",
        "Paragraphs are numbered only where 81/07 wrote them (čl. 14 st. 4, 5, čl. 15 st. 3, 4, čl. 18 st. 4); the others are counted by position, "
        "as the law cites them.",
        "čl. 22 st. 1 is the ground on which the Council of Ministers founds other bodies; the Žalbeno vijeće is not among the permanent bodies of st. 2. It is "
        "founded by the decision 75/18 (corpus/state/odluka-o-formiranju-zalbenog-vijeca-pri-vijecu-ministara-bosne-i-hercegovine). The law does not "
        "mention appeals.",
        "Kept as printed: 'ministarstava' (čl. 8), 'prezume' (čl. 14 st. 4 tač. b, so in 81/07), 'Vijeća ministra' (čl. 16 st. 2, so in 81/07), "
        "'untrašnjoj' (čl. 46), 'članova Vijeća ministara.' and 'konsensus' beside 'konsenzus' (čl. 18).",
        "Amending acts looked for in the act lists of Službeni glasnik BiH 1997 to 2026 (gazette_toc.py --gazette bih --match 'O VIJECU MINISTARA' --match "
        "'O SAVJETU MINISTARA', 2026-12-25): those named here. Issues whose list was not conclusive: 2000: 25; " + UNREAD + ".",
    ],
}
APPEALS = {
    "jurisdiction": "state",
    "slug": "odluka-o-formiranju-zalbenog-vijeca-pri-vijecu-ministara-bosne-i-hercegovine",
    "title": "Odluka o formiranju Žalbenog vijeća pri Vijeću ministara Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 75/18, 20/19, 24/24",
    "rank": "bylaw",
    "url": GAZETTE + "3rT20ohz4nh78h774X2R4=",
    "published": {"issue": "75/18", "date": "2018-10-26",
                  "source": "act list of Službeni glasnik BiH 75/18 on sluzbenilist.ba (gazette_toc.py, MH-2116)"},
    "start": "O FORMIRANJU ŽALBENOG VIJEĆA PRI VIJEĆU MINISTARA BOSNE I HERCEGOVINE",
    "end": "VM broj 189/18",
    "amendments": [
        {"act": "20/19", "file": "20-19.html", "url": GAZETTE + "qmuSohz4nh78h77tnJ1vw="},
        {"act": "24/24", "file": "24-24.html", "url": GAZETTE + "AQBB34x8KSs="},
    ],
    "notes": [
        "Decision of the Council of Ministers of BiH, VM 189/18 of 25. 9. 2018, under čl. 17 and čl. 22 st. 1 of the Zakon o Vijeću ministara and čl. 215 of the "
        "Zakon o upravnom postupku; in force on the day it was adopted (čl. 11), published on 26. 10. 2018. It ended the decision of the same title 73/07 "
        "(čl. 10 st. 3).",
        "Text: the act pages of sluzbenilist.ba (Bosnian wording, though the page says 'Ovaj akt nije unešen na bosanskom jeziku'). Not a consolidated text: "
        "20/19 (VM 25/19 of 26. 2. 2019) and then 24/24 (VM 50/24 of 12. 3. 2024) replace čl. 5, each in force on the day it was adopted.",
        "čl. 2 limits the Appeals Council to appeals for which no law names another body, so it does not decide an appeal a law sends to the Council of "
        "Ministers (BIH-1881, BIH-1898).",
        "Earlier decisions, not in corpus/ since the act lists give titles only: 12/01 (founding and composition of a Žalbeno vijeće), 35/03 (mandates "
        "renewed), 73/07. The rulebooks of 2009 (55/09) and 2016 (65/16) on travel documents were made while 73/07 applied; its text was not read.",
        "Amending acts looked for in the act lists of Službeni glasnik BiH 1997 to 2026 (gazette_toc.py --gazette bih --match 'ALBEN\\w+ VIJE' --match "
        "'ALBEN\\w+ SAVJET', 2026-12-25): 20/19 and 24/24; the other hits are appointments. Issues whose list was not conclusive: " + UNREAD + ".",
    ],
}
CONSOLIDATION = {
    "status": "unofficial",
    "by": "Parliamentary Assembly of BiH",
    "by_bs": "Parlamentarna skupština BiH",
    "label": "Neslužbeni prečišćeni tekst",
    "evidence": "an unofficial text for internal use",
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=("law", "appeals"))
    args = parser.parse_args()
    if args.only != "appeals":
        procurement.build_act(LAW, args.offline)
        path = procurement.folder(LAW) / "meta.json"
        meta = json.loads(path.read_text(encoding="utf8"))
        meta["consolidation"] = CONSOLIDATION
        path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    if args.only != "law":
        procurement.build_act(APPEALS, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
