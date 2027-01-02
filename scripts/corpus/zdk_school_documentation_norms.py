#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the two rulebooks of Zeničko-dobojski kanton on school documentation and records: primary schools
(11/18) and secondary schools and pupils' residences (5/19, 15/19, 15/20) (the texts: zdk_pupil_bylaws.py) (MH-3568).

  python3 scripts/corpus/zdk_school_documentation_norms.py

The norms are in the .txt file next to this script, in the format of sbk_school_standards_norms.py, whose writer it uses with its own codes.
Python 3 standard library.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sbk_school_standards_norms as standards  # noqa: E402

standards.ISSUE = "MH-3568"
standards.WHO = {
    "RB": "this Rulebook (Pravilnik)", "S": "school (primary; osnovna škola)", "SPAR": "school (primary; parallel music or ballet school; paralelna osnovna škola)",
    "SSPEC": "school (primary; for children with developmental difficulties, or parallel; osnovna škola za djecu sa teškoćama u razvoju i paralelna osnovna škola)",
    "SS": "school (secondary; srednja škola)", "R": "pupils' residence (dom učenika)",
    "SR": "school (secondary; srednja škola) or pupils' residence (dom učenika)", "D": "school (director; direktor)", "DR": "pupils' residence (director; direktor doma učenika)",
    "SB": "school (school board; školski odbor)", "KC": "commission of the school board on the records to be destroyed (komisija školskog odbora)",
    "CT": "teacher (class teacher; razrednik)", "T": "teacher (nastavnik)", "TD": "teacher (on duty; dežurni nastavnik)", "TP": "teacher (practical teaching; nastavnik praktične nastave)",
    "ED": "educator (odgajatelj)", "EDD": "educator (on duty; dežurni odgajatelj)", "NP": "pupils' residence employee (night porter; noćni portir)",
    "PED": "professional associate (pedagogue; pedagog)", "P": "pupil", "PD": "pupil (on duty; dežurni učenik)", "PP": "pupil, or parent (roditelj/staratelj)",
    "PM": "examination committee (permanent member; stalni član)", "PR": "examination committee (president; predsjednik)", "EC": "examination committee (ispitna komisija)",
    "HOLD": "holder of an educational document (osoba koja je stekla obrazovnu ispravu)", "FO": "founder (osnivač)",
}
standards.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "ZOS": "Zakon o osnovnoj školi", "ZSS": "Zakon o srednjoj školi",
    "MODC": "the school works by the modular curriculum (modularni nastavni plan i program)",
    "I19": "as amended by 15/19 (in force 2019-08-20, applied from the school year 2019/2020)",
    "I20": "as amended by 15/20 (in force 2020-08-20, applied from the school year 2020/2021)",
    "POPR": "the text repeats the words on the make-up examination ('popravni ispit'), as printed",
    "NASV": "the text says 'nastavničkog vijeća', as printed, in the article on another council",
}

if __name__ == "__main__":
    sys.exit(standards.main(Path(__file__).with_suffix(".txt")))
