#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the three Zapadnohercegovački kanton rulebooks of zzh_school_rulebooks.py (MH-3497): assessment of
pupils (15/18, 24/26), professional-pedagogical supervision (15/18) and members of school boards (12/18, 13/18).

  python3 scripts/corpus/zzh_school_rulebooks_norms.py

The norms are in the .txt file next to this script, in the format of ks_higher_education_rulebooks_norms.py, whose writer it uses with its own
codes. Python 3 standard library.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402

LP, LS = "Zakon o odgoju i obrazovanju u osnovnoj školi (ŽZH, 20/17)", "Zakon o odgoju i obrazovanju u srednjoj školi (ŽZH, 20/17)"
rulebooks.WHO = {
    "RB": "this Rulebook", "T": "teacher (učitelj/nastavnik)", "CT": "teacher (class teacher; razrednik)", "DIR": "school (director; ravnatelj)",
    "TC": "school (teachers' council; učiteljsko/nastavničko vijeće)", "CC": "school (class council; razredno vijeće)",
    "SB": "school (school board; školski odbor)", "SCH": "school", "PP": "pupil", "PAR": "parent (roditelj/skrbnik)",
    "COM": "school (commission reviewing the grade; povjerenstvo)", "EX": "school (examination committee; ispitno povjerenstvo)",
    "MIN": "ministry (Ministarstvo obrazovanja, znanosti, kulture i športa Županije Zapadnohercegovačke)", "MR": "minister",
    "ZAV": "pedagogical institute (Zavod za odgoj i obrazovanje)", "ADV": "pedagogical institute (adviser; stručni savjetnik)",
    "ZD": "pedagogical institute (director; ravnatelj Zavoda)", "ZVC": "pedagogical institute (professional council; Stručno vijeće)",
    "ZDH": "pedagogical institute (director and head of the branch; ravnatelj i voditelj podružnice)",
    "ZCO": "pedagogical institute (supervision commission; povjerenstvo)", "EXT": "pedagogical institute (external associate; vanjski suradnik)",
    "INST": "institution (ustanova; preschool institution, primary or secondary school)", "IDIR": "institution (director; ravnatelj ustanove)",
    "IGB": "institution (managing body; organ upravljanja)", "SUP": "professional-pedagogical supervision (stručno-pedagoški nadzor)",
    "CAND": "candidate for appointment (school board member; član školskog odbora)",
}
rulebooks.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "LAWP": LP, "LAWS": LS, "PRIM": "primary school", "SEC": "secondary school",
    "S24": "inserted by 24/26 (in force 2026-12-01)", "R24": "as replaced by 24/26 (in force 2026-12-01)",
    "BYCT": f"the text names no body; {LP} čl. 71 st. (3) and {LS} čl. 80 st. (5) name the class teacher",
    "BYCC": f"the text names no body; {LP} čl. 71 st. (3) and {LS} čl. 80 st. (5) name the class council",
    "BYTC": f"the text names no body; {LP} čl. 71 st. (3) and {LS} čl. 80 st. (5) name the teachers' council",
    "STRICT": "imposes the strict reprimand (strogi ukor; primary school) or the warning before exclusion (opomena pred isključenje; secondary school) on a pupil for",
    "OUT": "imposes the transfer to another class and/or another school (premještaj; primary school) or the exclusion from school (isključenje; secondary school) on a pupil for",
    "EVAL": "the text names no actor (passive); čl. 3 st. (2) names teachers, class teachers and professional associates",
    "P1": "first education period (prvo obrazovno razdoblje)", "P2": "second education period, counted together with the first",
    "BARE": "the row prints a bare number, with no 'or more' ('i više')",
    "T49": "the introductory sentence prints 'na brojne opravdanih izostanaka'; the title and the table say unexcused (neopravdani)",
    "REPG": "representative of the government and of the founder", "REPT": "representative of the teachers' council (učiteljsko / nastavničko vijeće)",
    "REPP": "representative of the parents", "CONC": "the criteria of the list apply together",
}

# averages of grades are numbers ("4.50")
whole = rulebooks.writer.value
rulebooks.writer.value = lambda text: float(text) if text in ("4.50", "5.00") else whole(text)

if __name__ == "__main__":
    sys.exit(rulebooks.main(Path(__file__).with_suffix(".txt"), "MH-3497"))
