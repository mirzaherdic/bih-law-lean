#!/usr/bin/env python3
"""Ingests an excerpt of the decision implementing the state customs policy law, Odluka o provođenju Zakona o carinskoj
politici u Bosni i Hercegovini (MH-2236).

  python3 scripts/corpus/state_customs_decision.py [--offline]        --offline: split the pages in raw/

Službeni glasnik BiH 13/19 from its act page on sluzbenilist.ba (about 110 MB, as it holds the annexes as pictures), with its
nine amending acts applied by amend.py (scripts/corpus/amendments/state-<slug>.json). The whole text is split and its article
sequence checked; then only the chapters that hold an article fined by the customs misdemeanours law 28/22 čl. 30 to 32 (FINED), and
the final provisions, are kept (meta.json 'excerpt'). The build is procurement.py's (build_act). Python 3 standard library.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
UIO = "https://www.uino.gov.ba/portal/wp-content/uploads/PROPISI/3_Carina/4_Odluke/B/"
START = "DIO PRVI - OPĆE ODREDBE"
END = "VM broj 290/18"

# the articles of this decision whose breach 28/22 čl. 30, 31 and 32 fine, and čl. 566 (day of application)
FINED = [*range(28, 33), 41, 106, 107, 112, 184, 203, 210, 222, 225, 272, 277, 279, 280, 288, 316, 374, 410, 411, 413, 414,
         *range(417, 432), 448, 449, 452, 462, *range(492, 495), 566]

# the title lines, outermost first: part, chapter, section ('Odjeljek B.' is printed so once), sub-section, "5.1.", "1.1.1."
LEVELS = [re.compile(p) for p in (r"DIO [A-ZČĆŽŠĐ]+ - ", r"GLAVA [IVX]+ - ", r"Odjelj[ae]k [A-Z]\.", r"Pododjeljak \d+\. ",
                                  r"\d\. ?\d\. [A-ZČĆŽŠĐ]", r"\d\.\d\.\d\. [A-ZČĆŽŠĐ]")]
ARTICLE = re.compile(r"Član\.? (\d+)\.$")
# the act page breaks this title off inside a word; its end is on the gazette page
CUT_TITLE = ("roba za testiranje; uzorci; zamje", "njska sredstva za proizvodnju")


def level(line: str) -> int | None:
    return next((k for k, pattern in enumerate(LEVELS) if pattern.match(line)), None)


def take_titles(lines: list[str]) -> tuple[list[str], dict[str, dict]]:
    """The act's lines without its division titles, and the titles in force at each article: {"čl. 1": {"part", "section"}}.
    A title is a line of LEVELS' form with only such lines between it and the next 'Član N.'."""
    out, pending, current, titles = [], [], [""] * len(LEVELS), {}
    for line in lines:
        k = level(line)
        if k is not None:
            pending.append((k, line))
            continue
        m = ARTICLE.match(line)
        if pending and not m:
            raise SystemExit(f"a title is not followed by an article: {pending[-1][1]!r}")
        for k, title in pending:
            current[k:] = [title] + [""] * (len(LEVELS) - k - 1)
        pending = []
        if m:
            titles[f"čl. {m[1]}"] = {"part": " / ".join(filter(None, current[:3])), "section": " / ".join(filter(None, current[3:]))}
            line = f"Član {m[1]}."   # 'Član. 541.' once
        out.append(line)
    return out, titles


def chapter(part: str) -> str:
    """The part and chapter of a 'part' string, without the section ('Odjeljak')."""
    return " / ".join(t for t in part.split(" / ") if not LEVELS[2].match(t))


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    lines = lines[lines.index(START):next(i for i, line in enumerate(lines) if line.startswith(END)) + 1]
    broken = [i for i, line in enumerate(lines) if line.endswith(CUT_TITLE[0])]
    if len(broken) != 1:
        raise SystemExit("the title 2.5. before čl. 424 is no longer cut off on the act page")
    lines[broken[0]] += CUT_TITLE[1]
    lines, act["titles"] = take_titles(lines)
    return lines, []


def excerpt(act: dict, articles: list[dict]) -> list[str]:
    """Sets the titles, then keeps only the chapters of FINED and records the rest in act['excerpt']."""
    for i, a in enumerate(articles):
        titles = {k: v for k, v in act["titles"][a["article"]].items() if v}
        articles[i] = {"article": a["article"], **titles, "heading": a["heading"], "paragraphs": a["paragraphs"]}
    keep = {chapter(act["titles"][f"čl. {n}"]["part"]) for n in FINED}
    left_out, chapters = [], []
    for n, a in enumerate(articles, 1):
        title = chapter(a["part"])
        if title in keep:
            if title not in chapters:
                chapters.append(title)
        elif left_out and left_out[-1][1] == n - 1:
            left_out[-1][1] = n
        else:
            left_out.append([n, n])
    articles[:] = [a for a in articles if chapter(a["part"]) in keep]
    act["excerpt"] = {"chapters": chapters, "left_out": left_out,
                      "note": "Only the chapters that hold an article whose breach the customs misdemeanours law 28/22 čl. 30 to 32 fines, and the final "
                              "provisions, are ingested; the articles numbered in 'left_out' (from, to) and the annexes (Prilozi) are not."}
    return []


ACT = {
    "jurisdiction": "state",
    "slug": "odluka-o-provodjenju-zakona-o-carinskoj-politici-u-bosni-i-hercegovini",
    "title": "Odluka o provođenju Zakona o carinskoj politici u Bosni i Hercegovini",
    "rank": "bylaw",
    "gazette": "Službeni glasnik BiH 13/19, 54/19, 21/20, 47/21, 49/21, 4/22, 23/22, 6/23, 28/26",
    "url": GAZETTE + "WUZrKpU9vmY=",
    "published": {"issue": "13/19", "date": "2019-02-21",
                  "source": "act list of Službeni glasnik BiH 13/19 on sluzbenilist.ba (gazette_toc.py, MH-2236)"},
    "read": read,
    "start": "Član 1.",
    "end": END,
    "fix": excerpt,
    # 47/21 holds two amending acts, told apart by their numbers (VM broj)
    "amendments": [
        {"act": "54/19", "file": "54-19.html", "url": GAZETTE + "lEMqM2LDW5E="},
        {"act": "21/20", "file": "21-20.html", "url": GAZETTE + "AaxEgztz5k76kjn45hhm5Q3w="},
        {"act": "47/21-VM-142/21", "file": "47-21-142.html", "url": GAZETTE + "XD3cREcZOs8="},
        {"act": "47/21-VM-138/21", "file": "47-21-138.html", "url": GAZETTE + "LrKkohz4nh78h7745ApM4="},
        {"act": "49/21", "file": "49-21.html", "url": GAZETTE + "maayoqfwnJs="},
        {"act": "4/22", "file": "4-22.html", "url": GAZETTE + "2ytkwGqz3qU="},
        {"act": "23/22", "file": "23-22.html", "url": GAZETTE + "MkyE1gagztz5k76kjn45hAhk="},
        {"act": "6/23", "file": "6-23.html", "url": GAZETTE + "gztz5k76kjn45hgSr0Qpg22E="},
        {"act": "28/26", "file": "28-26.html", "url": GAZETTE + "L0cRasgGSVQ="},
    ],
    "also": [UIO + "B-H-S-1-Odluka-o-sprovodenju-carinske-politike-13-19.pdf"],
    "notes": [
        "Decision of the Council of Ministers of BiH, VM broj 290/18 of 3. 12. 2018, on the proposal of the Governing Board of the Indirect Taxation Authority, under čl. 276 st. 1 of the Zakon o carinskoj "
        "politici u BiH (58/15); Službeni glasnik BiH 13/19 (21. 2. 2019). An excerpt: 320 of 568 articles (566 numbered, with čl. 277a and 288a inserted by 28/26 and 47/21 (VM broj 142/21)); see 'excerpt'.",
        "Text: the act page on sluzbenilist.ba, which says that the act 'was not entered in Bosnian' though the text on it is the Bosnian one. All 566 articles were compared word by word with the Bosnian "
        "gazette pages (text layer) posted by the Indirect Taxation Authority (uino.gov.ba): no word differs, but the act page breaks off the title 2.5. before čl. 424 ('zamje'), completed here from the gazette page.",
        "Not an official consolidated text: the nine amending acts were applied here. Those that change the kept chapters beyond čl. 566: 47/21 (VM broj 142/21, in force 1. 7. 2021), 6/23 (published 27. 1. 2023, in force on "
        "the eighth day) and 28/26 (published 21. 4. 2026, in force on the eighth day); their inserted words were also found in the gazette pages. 47/21 prints two amending acts, VM broj 142/21 and 138/21. The change of čl. 133 by "
        "47/21 (142/21) čl. 1 falls outside the excerpt.",
        "Applied from 1. 8. 2022: čl. 566 st. 1 was put off six times (54/19, 21/20, 47/21 (VM broj 138/21), 49/21, 4/22, 23/22). The rules on the entry and exit summary declarations (čl. 103 to 114, 452, 491 to 496) apply from "
        "the day of čl. 279 st. 2 tač. a of the law (čl. 566 st. 2), which is not known here.",
        "NOT YET APPLIED WORDING: under 28/26 čl. 20 st. 2 its provisions on the new annexes in its čl. 2, 3, 5 and 6 apply only from the day the new version of the electronic transit system is set up, which the Authority announces by a decision in the "
        "gazette; no such decision is in the act lists to the end of 2026. The text here has the new wording. Until that day the old annexes stay in use (st. 3): čl. 261 st. 2 'u Prilogu 38. i Prilogu 39.' (twice), čl. 262 st. 1 'iz Priloga 17.', "
        "čl. 265 st. 2 tač. a 'u Prilogu 38., 39., 40., 41., 42. i 43.', and čl. 276 as 47/21 left it: '(1) Polazni carinski ured deklarantu izdaje provozni prateći dokument ili provozni/sigurnosni prateći dokument. Provozni prateći dokument odgovara "
        "obrascu i podacima provoznog pratećeg dokumenta iz Priloga 40. ove odluke ili, u situacijama kada se pored podataka o provozu unose i sigurnosni podaci iz Priloga 15. ove odluke, obrascu i podacima provoznog/sigurnosnog pratećeg dokumenta iz "
        "Priloga 42. ove odluke.' (st. 2 and 3: 47/21 (142/21) čl. 5). How much of čl. 2, 3 and 6 'relates to the new annexes' is a reading.",
        "How amendments were read: 47/21 (142/21) čl. 10 changes in čl. 284 st. 9 the words 'u roku 40 dana od dana njegovog prijema', printed there 'u roku od 40 dana od dana njegova prijema'; čl. 14 gives the new sentence of čl. 303 st. 9 without a full stop, "
        "added here; 28/26 čl. 1 names 'Odluka o izmjenama i dopunama Odluke …' where it amends the decision itself.",
        "References the amendments left behind, kept as printed: čl. 289 st. 8 and čl. 331 st. 1 cite čl. 289 st. 3 tač. d, which became tač. c (LINT-00320, LINT-00321); čl. 331 st. 1 'tač. a), c) i d)' now means a), b) and c).",
        "Kept as printed: 'Odjeljek B.' (before čl. 249), 'Odjeljak E.Privremeni uvoz', '5. 5.' (before čl. 372); full stops after čl. 279 st. 1 tač. f, čl. 280 st. 1 tač. b and čl. 245 tač. s, inside their lists; 'intemodalna' (čl. 279 st. 1 tač. h), "
        "'prijevozog' (čl. 335 st. 3); single Cyrillic letters in čl. 195 ('carinе'), 276 ('је'), 428 ('oslobаđanje') and 564 ('dо').",
        "The act lists of Službeni glasnik BiH 2019–2026 on sluzbenilist.ba (gazette_toc.py --gazette bih --match 'CARINSKOJ POLITICI', 2026-12-26) show these nine amending acts and no other. Issues whose list was not conclusive: "
        "2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the pages in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
