#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of two rulebooks of Zeničko-dobojski kanton on excursions and activities outside school, for primary and
for secondary schools (both 16/26; the texts: zdk_pupil_bylaws.py) (MH-3569).

  python3 scripts/corpus/zdk_excursions_norms.py

The norms are in the .txt file next to this script, in the format of sbk_school_standards_norms.py, whose writer it uses with its own codes.
Python 3 standard library.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sbk_school_standards_norms as standards  # noqa: E402

LEADER = "leader of the journey (vođa putovanja)"
AGENCY = "travel agency (putnička agencija)"
ACTIVITY = "out-of-school educational activity (aktivnost izvan škole)"
PRIMARY, SECONDARY = "school (primary; osnovna škola)", "school (secondary; srednja škola)"

standards.ISSUE = "MH-3569"
standards.WHO = {
    "RB": "this Rulebook", "SP": PRIMARY, "SS": SECONDARY, "SD": "school (director; direktor)", "SB": "school (school board; školski odbor)",
    "TC": "school (teachers' council; nastavničko vijeće)", "CCP": "school (class council; odjeljensko vijeće)",
    "CCS": "school (class council; razredno vijeće)", "CT": "teacher (class teacher; razrednik)", "LEAD": LEADER, "PUP": "pupil", "PAR": "parent",
    "PROV": "service provider (davatelj usluga)", "AG": AGENCY, "COM": "school (commission for the choice of the agency; Komisija škole)",
    "REP": "report on the activity carried out (izvještaj o realizaciji)", "out-of-school educational activity (ACT)": ACTIVITY,
    "SP and agency": f"{PRIMARY} and {AGENCY}", "SS and agency": f"{SECONDARY} and {AGENCY}",
    "LEAD or holder of the activity (nosilac aktivnosti)": f"{LEADER} or holder of the activity (nosilac aktivnosti)",
}
standards.SHORT = {"PASSIVE": "the text names no actor (passive)", "ZOS": "Zakon o osnovnoj školi", "ZSS": "Zakon o srednjoj školi"}

if __name__ == "__main__":
    sys.exit(standards.main(Path(__file__).with_suffix(".txt")))
