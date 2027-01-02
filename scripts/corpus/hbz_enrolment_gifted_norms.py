#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of six Kanton 10 acts on enrolment, gifted pupils and primary art schools
(hbz_school_rules.py; MH-3524).

  python3 scripts/corpus/hbz_enrolment_gifted_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, with the lines of
hbz_school_standards_norms.py. Run it again after a rebuild of the text. Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import hbz_school_standards_norms as hbz  # noqa: E402

WHO = {
    "RB": "this Rulebook", "DE": "this Decision",
    "MIN": "ministry (Ministarstvo znanosti, prosvjete, kulture i športa)",
    "MO": "local self-government unit (municipal administration body for education; općinski organ uprave nadležan za poslove školstva)",
    "MOH": "local self-government unit (municipal administration bodies for education and for health; općinski organi uprave nadležni za poslove školstva i zdravstva)",
    "COM": "enrolment commission (komisija koja utvrđuje psihofizičko stanje djeteta)",
    "COM2": "enrolment commission (second-instance; drugostupanjska komisija)",
    "HO": "health organisation (zdravstvena organizacija)", "PAR": "parent (roditelj, also staratelj)", "CH": "child",
    "OBS": "school (where the pedagogical observation is held; škola u kojoj se provodi opservacija)",
    "PI": "pedagogical institute (Zavod za školstvo)", "FO": "founder (osnivač) of a primary school",
    "S": "school (primary; osnovna škola)", "SS": "school (secondary; srednja škola)",
    "SA": "school (primary art; osnovna umjetnička škola)", "SM": "school (primary music; osnovna glazbena škola)",
    "SD": "school (primary dance; osnovna plesna škola)", "SSA": "school (secondary art; srednja umjetnička škola)",
    "SSM": "school (secondary music; srednja glazbena škola)", "SSD": "school (secondary dance; srednja plesna škola)",
    "SSF": "school (secondary fine arts; srednja škola likovnih umjetnosti)",
    "SB": "school (school board; školski odbor)", "TC": "school (teachers' council; učiteljsko vijeće)",
    "TCS": "school (teachers' council; nastavničko vijeće)",
    "EX": "school (examination committee; komisija)", "FC": "school (commission on finishing school in a shorter time; komisija)",
    "TEAM": "school (professional team; stručni tim)", "T": "teacher (učitelj)",
    "TA": "teacher (učitelj) and professional associate (stručni suradnik)",
    "TAS": "teacher (nastavnik) and professional associate (stručni suradnik)", "P": "pupil", "PG": "pupil (gifted; daroviti učenik)",
    "PA": "pupil (primary art school)", "CE": "candidate for enrolment (kandidat za upis)", "GIFT": "giftedness (darovitost)",
    "ARTIST": "visiting artist (domaći ili strani umjetnik)",
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)", "RULE": "as a rule (u pravilu)", "SHOULD": "'treba'",
    "FACT": "the text has the present tense",
    "ZOS": "Zakon o osnovnom školstvu", "ZSS": "Zakon o srednjem školstvu",
    "D902": "the decision on pedagogical standards 9/02 (odluka-o-pedagoskim-standardima-osnovnog-skolstva)",
    "C521": "the rulebook on class size 5/21 (pravilnik-o-broju-ucenika-u-razrednom-odjelu-u-srednjim-skolama)",
    "NOFORM": "the form (Prilog) is not in the corpus",
    "OLDNO": "article number of 12/04, before 12/08 renumbered the law",
}


def main() -> int:
    hbz.ISSUE, hbz.WHO, hbz.SHORT = "MH-3524", WHO, SHORT
    hbz.__file__ = __file__   # main() reads the .txt file next to it
    return hbz.main()


if __name__ == "__main__":
    sys.exit(main())
