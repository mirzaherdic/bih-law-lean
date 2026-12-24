#!/usr/bin/env python3
"""Ingests the FBiH Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (Službene novine FBiH
7/14) as amended by 74/20 (MH-1297).

  python3 scripts/corpus/fbih_juveniles.py [--offline]

No official consolidated text was found. The texts are the Government of FBiH's registers of laws (fbih_register.py), its
Bosnian copies of the acts as published, not gazette pages. The page breaks lines inside sentences; those that start with a
small letter are joined by fbih_register.unwrap, the others by JOINS below. The build is procurement.py's (build_act).
Python 3 standard library only.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
# Lines (their opening words) that continue the line above although they start with a capital, a digit or a parenthesis.
JOINS = [
    '("Službene novine Federacije BiH", br. 36/03', "69/04, 18/05", "Zakona o krivičnom postupku Federacije Bosne",
    '("Službene novine Federacije BiH", br. 35/03', "78/04, 28/05", "6/09), a u slučajevima", "(1) ovog člana ne smiju",
    "(1) ovog člana dužne su", "Zakona o krivičnom postupku.", "Zakona o krivičnom postupku ili kada sud",
    "Pogodnom odjećom", "Bosne i Hercegovine brinu",
]
TWICE = ["Odgojne preporuke imaju svrhu:", "Odgojne mjere i kazna maloljetničkog zatvora ne mogu imati"]
SECTION = "7. Primjena odredaba o maloljetnicima na punoljetne"


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = fbih_register.text_lines(labour_bylaws.source(act, offline))
    for start in JOINS:
        found = [i for i, line in enumerate(lines) if line.startswith(start)]
        if len(found) != 1:
            raise SystemExit(f"line {start!r} found {len(found)} times")
        lines[found[0] - 1:found[0] + 1] = [lines[found[0] - 1] + " " + lines[found[0]]]
    for start in TWICE:
        found = [i for i, line in enumerate(lines) if line.startswith(start)]
        if len(found) != 2 or found[1] != found[0] + 1 or lines[found[0]] != lines[found[1]]:
            raise SystemExit(f"line {start!r} is not printed twice in a row")
        del lines[found[1]]
    found = [i for i, line in enumerate(lines) if " " + SECTION in line]
    if len(found) != 1:
        raise SystemExit(f"section title {SECTION!r} found {len(found)} times")
    text, title = lines[found[0]].split(" " + SECTION)
    lines[found[0]:found[0] + 1] = [text, SECTION + title]
    return lines, [
        f"Lines the register's page breaks before a capital, a digit or a parenthesis joined ({len(JOINS)}×): "
        + "; ".join(repr(start) for start in JOINS) + ".",
        "The page prints the opening line of čl. 25 and of čl. 58 twice in a row (the Croatian page once): kept once. It prints "
        "the section title '7. Primjena odredaba o maloljetnicima na punoljetne i mlađe punoljetne osobe' on the last line of "
        "čl. 67: set as the section title of čl. 68 and 69.",
    ]


MEASURES = "4. Izvršenje odgojnih mjera"
# The lettered titles under MEASURES, with the article they stand after and the articles they cover.
LETTERED = [
    ("A) Izvršenje mjera posebnih obaveza", 136, range(137, 138)),
    ("B) Izvršenje mjere upućivanja u odgojni centar", 137, range(138, 140)),
    ("C) Izvršenje odgojnih mjera pojačanog nadzora", 139, range(140, 149)),
    ("D) Izvršenje zavodskih odgojnih mjera", 148, range(149, 176)),
]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Moves the titles 'A) …' to 'D) …', which the splitter leaves on the article above them, to the articles they head."""
    by = {a["article"]: a for a in articles}
    for title, after, covered in LETTERED:
        texts = by[f"čl. {after}"]["paragraphs"]
        if not texts[-1].endswith("\n" + title):
            raise SystemExit(f"čl. {after} does not end with the title {title!r}")
        texts[-1] = texts[-1][:-len(title) - 1]
        for number in covered:
            a = by[f"čl. {number}"]
            if not a["section"].startswith(MEASURES):
                raise SystemExit(f"čl. {number}: section {a['section']!r}")
            a["section"] = f"{MEASURES} / {title}" + a["section"][len(MEASURES):]
    return ["The lettered titles 'A)' to 'D)' under the section '4. Izvršenje odgojnih mjera' stand on lines the splitter reads into "
            "the article above; they are set as section titles of the articles they head."]


NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 7/14 (29. 1. 2014), as amended by 74/20 "
    "(16. 10. 2020; čl. 130 st. 1 only). In force on the eighth day after publication and applied from the end of a year after "
    "that (čl. 202), so from February 2015.",
    "Text: the Government of FBiH's registers of laws (fbihvlada.gov.ba, Bosnian), its copies of the acts as published, not "
    "gazette pages. Consolidated here: 74/20 applied by amend.py. The text of 7/14 was compared word by word with the "
    "Parliament's PDF of the law as adopted (parlamentfbih.gov.ba): the same articles and words, except about fifteen "
    "spellings ('steepen'/'stepen' in čl. 12, 33, 42, 'void'/'vodi' in čl. 49, 'dužnom'/'dužno' in čl. 99 st. 6, "
    "'primjena'/'primijena') and the paragraph numbers of čl. 116, where the PDF skips (3). The register's spellings are kept.",
    "The act lists of Službene novine FBiH 2010-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match MALOLJET, read "
    "2026-12-24, MH-1297) show 74/20 and no other amending act. Issues whose page lists no act and whose PDF was not conclusive "
    "are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005. The website of the FBiH Constitutional Court was not "
    "searched for judgments on this law.",
    "Kept as published, the same in the register's Croatian text and the Parliament's PDF: čl. 2 st. 3 defines the juvenile as "
    "a child of 16 to 18 at the time of the offence, though čl. 3 st. 1 counts those of 14 to 16 as younger juveniles; čl. 102 "
    "st. 1 and čl. 113 st. 2 cite čl. 298 tač. c), e) and f) of the criminal procedure law, which has had no f) since 9/09.",
]

ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku",
    "title": "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    "gazette": "Službene novine Federacije BiH 7/14, 74/20",
    "url": REGISTER + "2014/zakoni/4.html",
    "published": {"issue": "7/14", "date": "2014-01-29",
                  "source": "act list of Službene novine FBiH 7/14 on sluzbenilist.ba (gazette_toc.py, MH-1297)"},
    "consolidated": False,
    "reader": "fbih_register",
    "read": read,
    "start": "Dio prvi",
    "end_line": "Predsjedavajući",
    "keep": ("š)", "ž)"),
    "layout": {"title_below": True},
    "fix": fix,
    "amendments": [{"act": "74/20", "file": "74-20.html", "url": REGISTER + "2020/Zakoni/13.htm"}],
    "also": [REGISTER + "2014/zakoni/4h.html",
             "https://parlamentfbih.gov.ba/dom_naroda/bos/parlament/propisi/usvojeni_p/Zakon%20o%20maloljetnicima.pdf"],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
