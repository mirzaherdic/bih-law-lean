#!/usr/bin/env python3
"""Ingests the FBiH Zakon o zaštiti od klevete Federacije Bosne i Hercegovine (19/03, amended by 73/05) (MH-2030).

  python3 scripts/corpus/fbih_defamation.py [--offline]

Both texts are the Government of FBiH's old register of laws (fbih_register.py), its Bosnian copies of the acts as published, not
gazette pages, read in the Internet Archive's copies: on 2026-12-25 the Government's site answered scripts with a waiting page.
The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

REGISTER = "http://www.fbihvlada.gov.ba/bosanski/zakoni/"
ARCHIVE = "https://web.archive.org/web/"
OHR = "https://www.ohr.int/odluka-kojom-se-proglasava-zakon-o-zastiti-od-klevete-federacije-bosne-i-hercegovine/"

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 19/03 (13. 5. 2003), in force on the day after "
    "publication (čl. 17), amended by 73/05 (28. 12. 2005), in force on the day after publication (its čl. 3). 73/05 made the municipal "
    "court competent in čl. 13 (before: the cantonal court) and added čl. 16 st. 5 and 6; 'ovog Zakona' in the dates of these two "
    "paragraphs means 73/05, whose words they are.",
    "Before it the High Representative had enacted a law of the same title by a Decision of 1. 11. 2002, Službene novine Federacije BiH "
    "59/02 (28. 11. 2002). Its text on ohr.int was compared word by word with 19/03: the same words, except 'Zakon' in capitals (čl. 3), 'broj' "
    "for 'br.' (čl. 15) and 'članovi' for 'čl.' (čl. 16). 59/02 is not ingested as an act of its own.",
    "Text: the Government of FBiH's old register of laws (Bosnian pages), its copy of the acts as published, not gazette pages, in the "
    "Internet Archive's copies of 8. 9. 2019 (19/03) and 28. 1. 2023 (73/05). The Croatian page of 19/03 (13hrv.htm) prints the same "
    "numbers throughout; that of 73/05 (46hrv.htm) was read and has the same provisions.",
    "Amendment check: the act lists of Službene novine FBiH 1999-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match KLEVET, "
    "read 2026-12-25) name 59/02, 19/03, 73/05 and the High Representative's decision on freedom of information and the abolition of "
    "criminal penalties for insult and defamation (37/99), no other act. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 were "
    "not conclusive. Judgments of constitutional courts on this law were not searched.",
    "Kept as published: 'izenesenu' (čl. 6 st. 2), 'procjeni' (čl. 11), 'kao rezultat pronošenje' (čl. 10 st. 3), '(c)' for the third item "
    "of čl. 7 st. 1, which st. 2 cites as 'tačka c)', and no full stop at the end of čl. 6 st. 1. The lists in čl. 4 b), čl. 7 st. 2 and "
    "čl. 10 st. 1 have no labels in the register's page, nor in the High Representative's text.",
]

ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-zastiti-od-klevete-federacije-bosne-i-hercegovine",
    "title": "Zakon o zaštiti od klevete Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 19/03, 73/05",
    "url": ARCHIVE + "20190908065019id_/" + REGISTER + "2003/zakoni/13bos.htm",
    "urls": [REGISTER + "2003/zakoni/13bos.htm", ARCHIVE + "20190908065019/" + REGISTER + "2003/zakoni/13bos.htm"],
    "also": [REGISTER + "2003/zakoni/13hrv.htm", REGISTER + "2005/zakoni/46hrv.htm", OHR],
    "published": {"issue": "19/03", "date": "2003-05-13",
                  "source": "act list of Službene novine FBiH 19/03 on sluzbenilist.ba (gazette_toc.py, MH-2030)"},
    "reader": "fbih_register",
    "start": "Cilj zakona",
    "end_line": "PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI",
    "layout": {"title_above": True},
    "amendments": [{"act": "73/05", "file": "73-05.htm",
                    "url": ARCHIVE + "20230128122710id_/https://fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/46bos.htm"}],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
