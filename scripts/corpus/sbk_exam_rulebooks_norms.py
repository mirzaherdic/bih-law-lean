#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of two Srednjobosanski kanton rulebooks of sbk_school_rulebooks.py (MH-3518): the professional exam of
educators, teachers and professional associates (3/14, 16/20, 2/22, 3/22, 12/26) and subject and grade exams in the primary school (10/03).

  python3 scripts/corpus/sbk_exam_rulebooks_norms.py

The norms are in the .txt file next to this script, in the format of ks_higher_education_rulebooks_norms.py, whose writer it uses with its own
codes. Python 3 standard library.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402

LP, LS = "Zakon o osnovnoj školi (SBK, 11/01, 17/04)", "Zakon o srednjoj školi (SBK, 11/01, 17/04, 15/12)"
LD = "Zakon o predškolskom odgoju i obrazovanju (SBK, 10/17, 11/21)"
rulebooks.WHO = {
    "RB": "this Rulebook", "ST": "educator, teacher or professional associate (odgojitelj, učitelj, nastavnik, profesor, stručni saradnik)",
    "CA": "candidate for the professional exam (kandidat)", "ME": "mentor", "INST": "institution (odgojno-obrazovna ustanova; preschool institution, primary or secondary school)",
    "MIN": "ministry (Ministarstvo obrazovanja, nauke, kulture i sporta)", "MR": "minister", "MRN": "minister (ministar obrazovanja, nauke, mladih, kulture i sporta)",
    "EC": "examination committee (ispitna komisija; professional exam)", "ECP": "examination committee (president; predsjednik ispitne komisije; professional exam)",
    "VO": "volunteer (volonter; čl. 5)", "PE": "professional exam (stručni ispit)",
    "SCH": "school (primary; osnovna škola)", "PP": "pupil", "TC": "school (teachers' council; učiteljsko vijeće)", "DIR": "school (director; ravnatelj)",
    "EX": "school (examination committee; ispitno povjerenstvo)", "EXP": "school (examination committee; president; predsjednik ispitnog povjerenstva)",
    "EXM": "school (examination committee; permanent member; stalni član)", "SGE": "subject and grade exams (predmetni i razredni ispiti)",
}
rulebooks.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "LAWP": LP, "LAWS": LS, "LAWD": LD,
    "TEACH": "the text of 16/20 names educators, teachers (učitelj) and professional associates, not nastavnik and profesor",
    "A16": "as replaced by 16/20 (in force 2020-12-03)", "A2": "as replaced by 2/22 (in force 2021-11-18)",
    "A3": "as replaced by 3/22 (in force 2022-01-19)", "A12": "as replaced by 12/26 (in force 2026-09-25)",
    "EIGHT": "written for the eight-year school (grades I to VIII)",
}

if __name__ == "__main__":
    sys.exit(rulebooks.main(Path(__file__).with_suffix(".txt"), "MH-3518"))
