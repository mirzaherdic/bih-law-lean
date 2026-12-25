#!/usr/bin/env python3
"""Ingests the state law on the Agency for Identification Documents, Registers and Data Exchange (IDDEEA), 56/08 (MH-1383).

  python3 scripts/corpus/state_identification_agency.py [--offline]

The text is the Agency's own PDF copy of the Bosnian text; no amending act was found. The build is procurement.py's
(build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

NOTES = [
    "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 56/08 (14. 7. 2008), PSBiH 199/08 of 17. 6. 2008; in force on "
    "the eighth day after publication (čl. 26), 22. 7. 2008. It replaced the Zakon o centralnoj evidenciji i razmjeni podataka "
    "(32/01, 16/02, 32/07, 44/07; čl. 25).",
    "Text: the PDF copy of the Bosnian text on the Agency's own site (iddeea.gov.ba, 'Zakonodavstvo'), not a gazette page; it "
    "was not compared with the gazette.",
    "Amendments: the act lists of Službeni glasnik BiH 2008–2026 (gazette_toc.py --gazette bih, pattern 'AGENCIJI ZA "
    "IDENTIFIKACION', read 2026-12-25) list the law and no act that amends or repeals it, only decisions of the Council of "
    "Ministers about the Agency. Issues whose page lists no act and whose PDF was not conclusive are not covered: 2013/016; "
    "2014/091; 2015/015, 047, 049, 064, 066; 2016/027, 050, 073; 2017/031, 061, 063, 065; 2018/073; 2019/018, 031, 047, 049, "
    "051, 057, 058, 067, 071; 2020/003, 005, 009, 011, 019, 037, 042, 050; 2021/037, 055, 072; 2022/002, 007, 009, 020, 032, "
    "034, 036, 048, 052, 058, 061, 063, 088; 2023/033, 067, 069, 073, 089; 2024/001, 030, 045, 076; 2025/019, 027, 055, 061, "
    "080; 2026/001, 005.",
    "Kept as printed: 'rapolaganje' (čl. 9 st. 3 tač. f). The title says 'identifikacione dokumente'; other acts cite the law as "
    "'… za identifikaciona dokumenta …'.",
]


def lines(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The copy's lines, with the three places repaired where its layout or font misleads the reader."""
    import labour_bylaws
    out = list(procurement.reader(act)(labour_bylaws.source(act, offline)))
    text = "\n".join(out)
    for old, new in REPAIRS:
        if text.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text.split("\n"), [
        "Repaired from the copy's text layer: 'RUKOVO\\ENJE' read 'RUKOVOĐENJE' (font), the line broken inside čl. 2 tač. k "
        "joined, the heading of čl. 10 parted from its text."]


REPAIRS = [
    ("RUKOVO\\ENJE", "RUKOVOĐENJE"),
    ("na engleskom:\nInternational", "na engleskom: International"),
    ("(Pružanje podrške i službena saradnja) Prilikom", "(Pružanje podrške i službena saradnja)\nPrilikom"),
]

ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-agenciji-za-identifikacione-dokumente-evidenciju-i-razmjenu-podataka-bosne-i-hercegovine",
    "title": "Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 56/08",
    "url": "https://www.iddeea.gov.ba/wp-content/uploads/WEB/O%20NAMA/Zakon%20o%20agenciji/zakon_o_agenciji_bos.pdf",
    "published": {"issue": "56/08", "date": "2008-07-14",
                  "source": "the act list of the issue on sluzbenilist.ba ('broj 56/08 [14.7.2008.]')"},
    "consolidated": False,
    "start": "POGLAVLJE I. OPĆE ODREDBE",
    "end_line": "PSBiH broj 199/08",
    "read": lines,
    "amendments": [],
    "also": ["https://www.iddeea.gov.ba/bs/zakonodavsvo/"],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
