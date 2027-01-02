#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of three Unsko-sanski kanton rulebooks on surplus staff of schools and on hiring
in schools and preschools (usk_school_staff.py; MH-3564).

  python3 scripts/corpus/usk_school_staff_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, with the lines of
hbz_school_standards_norms.py ('4..a' is item a) of an article without a numbered first paragraph). Run it again after a
rebuild of the text. Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import hbz_school_standards_norms as hbz  # noqa: E402

WHO = {
    "RB": "this Rulebook",
    "S": "school (preschool institution, primary or secondary school; škola)", "SH": "school (primary or secondary; škola)",
    "SNEW": "school (that engaged the employee; škola u kojoj je uposlenik prihvatio angažman)",
    "SOLD": "school (the employee's home school; matična škola)",
    "PS": "preschool institution (predškolska ustanova)",
    "DIR": "school (director; direktor)", "PDIR": "preschool institution (director; direktor)",
    "HEAD": "head of the institution (rukovodilac ustanove)", "SECDIR": "school (secretary and director; sekretar i direktor)",
    "SB": "school (school board; školski odbor)", "GB": "preschool institution (governing board; upravni odbor)",
    "SC": "school commission for surplus staff (Komisija škole)",
    "MC": "commission of the Ministry for surplus staff (Komisija Ministarstva)",
    "SEL": "selection committee (komisija za izbor)", "CMM": "selection committee member (član Komisije)",
    "CSEC": "selection committee (secretary; sekretar Komisije)", "CPRES": "selection committee (president; predsjednik Komisije)",
    "MIN": "ministry (Ministarstvo obrazovanja, nauke, kulture i sporta USK)", "MR": "minister", "FO": "founder (osnivač)",
    "E": "school employee (uposlenik)", "SUR": "school employee (declared surplus; proglašen tehnološkim viškom)",
    "ET": "school employee (teacher, educator, professional associate, head of an institution or teaching assistant)",
    "EA": "school employee (secretary or accountant; sekretar, računovođa)",
    "EC": "school employee (caretaker, stoker or driver; domar, ložač, vozač)",
    "EK": "school employee (cleaner, server, guard, night guard or courier; radnik na održavanju čistoće, servirka, čuvar, kurir)",
    "APP": "job applicant (kandidat)", "WIN": "job applicant (chosen; izabrani kandidat)",
    "LIST": "ranking list of the school (rang-lista škole)", "CLIST": "official cantonal list (zvanična kantonalna lista Ministarstva)",
    "SCORE": "scoring of surplus staff (bodovanje)", "TEST": "written part of the examination (pismeni dio ispita)",
    "ORAL": "oral part of the examination (usmeni dio ispita)", "PROC": "selection procedure (postupak izbora kandidata)",
}
SHORT = {
    "A20": "as amended by 16/20 (in force on adoption, signed 3. 6. 2020)",
    "I20": "inserted by 16/20 (in force on adoption, signed 3. 6. 2020)",
    "A24": "as amended by 15/24 (in force on adoption, signed 14. 5. 2024)",
    "R24": "as replaced by 15/24 (in force on adoption, signed 14. 5. 2024)",
    "I24": "inserted by 15/24 (in force on adoption, signed 14. 5. 2024)",
    "PASSIVE": "the text names no actor (passive)", "FACT": "the text has the present tense",
    "SURB": "Pravilnik o definiranju kriterija za proglašavanje uposlenika za čijim je radom djelimično ili potpuno prestala potreba",
    "ZOR": "Zakon o radu (FBiH)", "ZDP": "Zakon o dopunskim pravima branilaca i članova njihovih porodica",
    "NOFORM": "the form (Obrazac) is not in the corpus",
}


def main() -> int:
    hbz.ISSUE, hbz.WHO, hbz.SHORT = "MH-3564", WHO, SHORT
    hbz.__file__ = __file__   # main() reads the .txt file next to it
    return hbz.main()


if __name__ == "__main__":
    sys.exit(main())
