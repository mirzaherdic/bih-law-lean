#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of six Zeničko-dobojski kanton rulebooks on discipline, enrolment and inclusion of
pupils (zdk_pupil_bylaws.py; MH-3566).

  python3 scripts/corpus/zdk_pupil_rulebooks_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, with the lines of
hbz_school_standards_norms.py. Run it again after a rebuild of the text. Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import hbz_school_standards_norms as hbz  # noqa: E402

WHO = {
    "RB": "this Rulebook", "S": "school (primary; osnovna škola)", "SS": "school (secondary; srednja škola)",
    "MIN": "ministry (Ministarstvo za obrazovanje, nauku, kulturu i sport ZDK)", "PI": "pedagogical institute (Pedagoški zavod)",
    "MUN": "local self-government unit (competent municipal/city body; nadležni organ općine/grada)",
    "DIR": "school (director; direktor)", "SB": "school (school board; školski odbor)",
    "TCO": "school (teachers' council; nastavničko vijeće)", "CC": "school (class council; odjeljensko vijeće)",
    "CCS": "school (class council; razredno vijeće)", "COM": "school (enrolment commission; školska komisija)",
    "COMM": "school (enrolment commission member; član Komisije)", "COMS": "school (enrolment commission; školska komisija)",
    "TEAM": "school (inclusive team; inkluzivni tim)", "TM": "school (inclusive team member; član inkluzivnog tima)",
    "T": "teacher (nastavnik)", "TC": "teacher (class teacher; razrednik)", "PED": "professional associate (pedagogue; pedagog)",
    "TCPED": "teacher (class teacher; razrednik); professional associate (pedagogue; pedagog)",
    "TC; CC": "teacher (class teacher; razrednik); school (class council; odjeljensko vijeće)",
    "TC; CCS": "teacher (class teacher; razrednik); school (class council; razredno vijeće)",
    "DIR; TCO": "school (director; direktor); school (teachers' council; nastavničko vijeće)",
    "TC; DIR": "teacher (class teacher; razrednik); school (director; direktor)",
    "TC; PED": "teacher (class teacher; razrednik); professional associate (pedagogue; pedagog)",
    "TC; PED; AD or DIR": "teacher (class teacher; razrednik); professional associate (pedagogue; pedagog); school (assistant director or director; pomoćnik direktora ili direktor)",
    "TC; PED; PA; DIR": "teacher (class teacher; razrednik); professional associate (pedagogue and other professional associates; pedagog i drugi stručni saradnici); school (director; direktor)",
    "T; TC; PED": "teacher (nastavnik); teacher (class teacher; razrednik); professional associate (pedagogue; pedagog)",
    "PAE": "professional associate (education and/or rehabilitation; stručni saradnik iz oblasti edukacije i/ili rehabilitacije)",
    "PAR": "parent (roditelj, also staratelj)", "P": "pupil", "P or PAR": "pupil or parent (učenik, odnosno njegov roditelj)",
    "PSEN": "pupil (with special educational needs)", "CH": "child (of school age; školski obveznik)",
    "CE": "candidate for enrolment (učenik koji se upisuje)", "CES": "candidate for enrolment (with difficulties in development; učenik s teškoćama u razvoju)",
    "CE and PAR": "candidate for enrolment (učenik koji se upisuje); parent (roditelj, also staratelj)",
    "RANK": "ranking list for enrolment (rang lista)", "SUBJ": "subjects of special importance for enrolment (nastavni predmeti posebno značajni za upis)",
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)", "RULE": "as a rule (u pravilu)", "FACT": "the text has the present tense ('potpisuje')",
    "PAR1": "paragraphs are printed '1)', '2)' in this article", "ZOS": "Zakon o osnovnoj školi", "ZSS": "Zakon o srednjoj školi",
    "INCS": "Pravilnik o inkluzivnom obrazovanju učenika sa posebnim obrazovnim potrebama u srednjoj školi",
}


def main() -> int:
    hbz.ISSUE, hbz.WHO, hbz.SHORT = "MH-3566", WHO, SHORT
    hbz.__file__ = __file__   # main() reads the .txt file next to it
    return hbz.main()


if __name__ == "__main__":
    sys.exit(main())
