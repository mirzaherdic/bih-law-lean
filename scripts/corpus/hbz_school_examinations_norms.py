#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of three Kanton 10 rulebooks of hbz_school_rules.py (MH-3521): assessment of pupils (6/11, 9/21),
matura and final examination (7/05, 5/11, 10/17, 12/17) and make-up examinations in secondary schools (7/10).

  python3 scripts/corpus/hbz_school_examinations_norms.py

The norms are in the .txt file next to this script, in the format of ks_higher_education_rulebooks_norms.py, whose writer it uses with its own
codes. Python 3 standard library.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402

rulebooks.WHO = {
    "RB": "this Rulebook", "T": "teacher (učitelj/nastavnik)", "TN": "teacher (nastavnik)", "ST": "teacher (subject teacher; predmetni nastavnik)",
    "CT": "teacher (class teacher; razrednik)", "ME": "teacher (mentor; nastavnik mentor)", "TG": "school (subject-teachers' group; stručni aktiv)",
    "DIR": "school (director; ravnatelj)", "DS": "school (director and professional service; ravnatelj i stručna služba)",
    "TC": "school (teachers' council; nastavničko vijeće)", "TP": "school (teachers' council; učiteljsko vijeće)",
    "TB": "school (teachers' council; učiteljsko/nastavničko vijeće)", "CC": "school (class council; razredno vijeće)",
    "SCH": "school", "SS": "school (secondary; srednja škola)", "SV": "school (vocational; strukovna škola)",
    "EX": "examination committee (ispitno povjerenstvo)", "EXM": "examination committee member (ispitno povjerenstvo)",
    "EXI": "examination committee (examiner; ispitivač)", "EXP": "examination committee (president; predsjednik povjerenstva)",
    "EB": "examination board (ispitni odbor)", "KO": "examination committee (ispitna komisija)", "KOM": "examination committee member (ispitna komisija)",
    "P": "pupil", "PR": "pupil (regular; redoviti učenik)", "PS": "pupil (secondary school; učenik srednje škole)",
    "PAT": "pupil (secondary school athlete; učenik športaš)", "PAR": "parent (roditelj/skrbnik)",
    "MIN": "ministry (Ministarstvo znanosti, prosvjete, kulture i športa)", "MR": "minister",
    "GOV": "government (Vlada Hercegbosanske županije)", "ZAV": "pedagogical institute (Zavod za školstvo)",
    "CHA": "chamber of economy or professional association (Gospodarska komora Hercegbosanske županije or strukovna udruga)",
    "MAT": "matura examination (matura)", "FIN": "final examination (završni ispit)", "MF": "matura or final examination (matura, odnosno završni ispit)",
}
rulebooks.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "LAWP": "Zakon o osnovnom školstvu", "LAWS": "Zakon o srednjem školstvu",
    "PRIM": "primary school", "SEC": "secondary school", "RULE": "as a rule (u pravilu)",
    "R921": "as replaced by 9/21 (in force 2021-11-26)", "I921": "inserted by 9/21 (in force 2021-11-26)",
    "R511": "as replaced by 5/11 (in force 2011-05-20)", "R1017": "as replaced by 10/17 (in force 2017-09-25)",
    "I1017": "inserted by 10/17 (in force 2017-09-25)", "I1217": "inserted by 12/17 (in force 2017-10-19)",
    "GYM": "gymnasium (gimnazija)", "FOUR": "technical, art and other vocational schools of four years",
    "CRAFT": "craft, industrial and other vocational schools with practical teaching",
    "DIS": "pupil with difficulties (učenik s teškoćama)",
    "WRONG83": ("printed 'članku 83.', the number of 12/04: after 12/08 renumbered the articles, čl. 83 of Zakon o srednjem školstvu regulates "
                "the make-up examination; it seems to mean čl. 82 (the repeated examination before a commission)"),
    "WRONG86": ("printed 'člankom 86.', the number of 12/04: after 12/08 renumbered the articles, čl. 86 of Zakon o srednjem školstvu regulates "
                "subject and class examinations; it seems to mean čl. 85 (grades and general success)"),
}

# one and a half hours of pay is a number ("1.5")
whole = rulebooks.writer.value
rulebooks.writer.value = lambda text: float(text) if text == "1.5" else whole(text)

if __name__ == "__main__":
    sys.exit(rulebooks.main(Path(__file__).with_suffix(".txt"), "MH-3521"))
