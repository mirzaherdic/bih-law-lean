#!/usr/bin/env python3
"""Ingests the state customs policy law, Zakon o carinskoj politici u Bosni i Hercegovini (MH-2227).

  python3 scripts/corpus/state_customs_policy.py [--offline]        --offline: split the page in raw/

Službeni glasnik BiH 58/15, from its act page on sluzbenilist.ba. The build is procurement.py's (build_act).
Python 3 standard library.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
UIO = "https://www.uino.gov.ba/portal/wp-content/uploads/PROPISI/3_Carina/1_Zakoni/B/"

ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-carinskoj-politici-u-bosni-i-hercegovini",
    "title": "Zakon o carinskoj politici u Bosni i Hercegovini",
    "gazette": "Službeni glasnik BiH 58/15",
    "url": GAZETTE + "tXsn4zVFCEA=",
    "published": {"issue": "58/15", "date": "2015-07-21",
                  "source": "act list of Službeni glasnik BiH 58/15 on sluzbenilist.ba (gazette_toc.py, MH-2227)"},
    "start": "DIO PRVI - OPĆE ODREDBE",
    "end": "Broj 01,02-02-1-35/14",
    "layout": {"numbered_subtitles": True},
    "amendments": [],
    "also": [UIO + "B-1-Zakon-o-car-pol-58-15-b.pdf"],
    "notes": [
        "Law of the Parliamentary Assembly of BiH, Broj 01,02-02-1-35/14 of 15. 7. 2015, Službeni glasnik BiH 58/15 (21. 7. 2015). It replaced the Zakon o carinskoj politici Bosne "
        "i Hercegovine, 57/04, 51/06, 93/08, 54/10 and 76/11, from the day it began to apply (čl. 277); that law is not in corpus/.",
        "Text: the act page of Službeni glasnik BiH on sluzbenilist.ba, which says that the act 'was not entered in Bosnian' ('Ovaj akt nije unešen na bosanskom jeziku') though the "
        "text on it is the Bosnian one. It was compared word by word with the Bosnian gazette pages posted by the Indirect Taxation Authority (uino.gov.ba, a scan with an OCR text "
        "layer): the only differences are misread letters of the scan and its page headers.",
        "Dates: in force on the eighth day after publication (29. 7. 2015), applied from the day its implementing decision applies (čl. 279 st. 1): the Odluka o provođenju Zakona o "
        "carinskoj politici u BiH, 13/19, whose čl. 566 st. 1 was last put off by 23/22 from '01. aprila 2022.' to '01. avgusta 2022.', so from 1. 8. 2022. The Authority announced the "
        "same day (uino.gov.ba, notice of 1. 8. 2022). 13/19 is in corpus/ as an excerpt with its amendments (MH-2236).",
        "čl. 207 (exemption from import duties) applies from the day the decision under čl. 208 applies (čl. 279 st. 2 tač. b): the Odluka o uvjetima i postupku ostvarivanja prava na "
        "oslobađanje od plaćanja uvoznih i izvoznih dažbina, 24/18 (17. 4. 2018; amended by 79/26), in force on the eighth day after publication (its čl. 104) with no other day of "
        "application, so from 25. 4. 2018, before the rest of the law. Read on its act page; not in corpus/.",
        "čl. 45 to 47 and 203 to 206 (entry and exit summary declarations) apply from the day the information system for them is set up, which the Authority announces by a decision in the "
        "gazette (čl. 279 st. 2 tač. a). No act list of 2015 to 2026 shows a decision whose title names it; the day is not known here.",
        "The act lists of Službeni glasnik BiH 2015–2026 on sluzbenilist.ba (gazette_toc.py --gazette bih --match CARINSK, 2026-12-26, MH-2227) show no act amending this law. Issues whose "
        "list was not conclusive: 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, 57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; "
        "2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; 2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.",
        "Kept as printed: a Cyrillic 'а' in 'obаvezuje' (čl. 169); the section number '2. 1.' (before čl. 105) beside '2.2.'; no comma after čl. 25 st. 5 tač. a; 'Hercegovni' (čl. 207 tač. a, 9).",
        "References that do not fit, kept as printed: čl. 4 tač. d and čl. 276 st. 2 name the regulation 'iz člana 32. stav (3)', but it is st. 2 that provides for one (st. 3 is on supervision); "
        "čl. 4 tač. d names čl. 207 where čl. 208 provides for the regulation.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the page in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
