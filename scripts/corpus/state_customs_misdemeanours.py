#!/usr/bin/env python3
"""Ingests the state law on customs misdemeanours, Zakon o carinskim prekršajima Bosne i Hercegovine (MH-2203).

  python3 scripts/corpus/state_customs_misdemeanours.py [--offline]        --offline: split the page in raw/

Službeni glasnik BiH 28/22, from its act page on sluzbenilist.ba. The build is procurement.py's (build_act). The norms are
written by state_customs_misdemeanours_norms.py. Python 3 standard library.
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
    "slug": "zakon-o-carinskim-prekrsajima-bosne-i-hercegovine",
    "title": "Zakon o carinskim prekršajima Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 28/22",
    "url": GAZETTE + "aaSOa8R2btI=",
    "published": {"issue": "28/22", "date": "2022-05-06",
                  "source": "act list of Službeni glasnik BiH 28/22 on sluzbenilist.ba (gazette_toc.py, MH-2203)"},
    "start": "POGLAVLJE I - OPĆE ODREDBE",
    "end": "Broj 01,02-02-1-1223/21",
    "amendments": [],
    "also": [UIO + "B-8-Zakon-o-carinskim-prekrsajima-s-list-28-22-06-05-22.pdf",
             GAZETTE + "tXsn4zVFCEA=", GAZETTE + "MkyE1gagztz5k76kjn45hAhk="],
    "notes": [
        "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 28/22 (6. 5. 2022). It replaced the law of the same title, 88/05 (čl. 45), which čl. 44 keeps "
        "for proceedings begun before, unless this law is more favourable; 88/05 is not in corpus/.",
        "Text: the act page of Službeni glasnik BiH on sluzbenilist.ba, which says that the act 'was not entered in Bosnian' ('Ovaj akt nije unešen na bosanskom "
        "jeziku') though the text on it is the Bosnian one. It was compared word by word with the Bosnian text of the gazette pages posted by the Indirect Taxation "
        "Authority (uino.gov.ba, a scan with an OCR text layer): the only differences are misread letters and digits of the scan ('5^0,00 KM' for 500,00 KM).",
        "Dates: in force on the eighth day after publication (14. 5. 2022), applied from the day the Zakon o carinskoj politici u BiH, 58/15, began to apply (čl. 46 st. 1). "
        "That law applies from the day its implementing decision applies (58/15 čl. 279 st. 1), the Odluka o provođenju Zakona o carinskoj politici u BiH, 13/19, whose čl. "
        "566 st. 1 was last put off by 23/22 čl. 1, from '01. aprila 2022.' to '01. avgusta 2022.': so from 1. 8. 2022. Read on the act pages; neither act is in corpus/.",
        "čl. 30 st. 1 tač. d applies only from the day in 58/15 čl. 279 st. 2 tač. a, when the information system for entry and exit summary declarations is set up; "
        "the Authority announces it by a separate decision, which was not looked for.",
        "The act lists of Službeni glasnik BiH 2005–2026 on sluzbenilist.ba (gazette_toc.py --gazette bih --match 'CARINSKIM PREKR', read 2026-12-26, MH-2203) list "
        "88/05 and 28/22 and no amending act. Issues since 28/22 whose page lists no act and whose PDF was not conclusive are not covered: 2022/032, 034, 036, 048, 052, "
        "058, 061, 063, 088, 2023/033, 067, 069, 073, 089, 2024/001, 030, 045, 076, 2025/019, 027, 055, 061, 080, 2026/001, 005.",
        "References that do not fit, kept as printed: čl. 34 st. 1 and 2 cite 'člana 16. stav (1) tačka a)', but čl. 16 has one paragraph without a number.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the page in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
