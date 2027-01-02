#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of three Kanton 10 acts of hbz_school_rules.py (MH-3523): professional-pedagogical supervision (7/18),
assessment and advancement of educators, teachers and professional associates (4/18), and the guidelines on discrimination in schools (7/24).

  python3 scripts/corpus/hbz_school_supervision_norms.py

The norms are in the .txt file next to this script, in the format of ks_higher_education_rulebooks_norms.py, whose writer it uses with its own
codes. Python 3 standard library.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402

GROUNDS = "because of a personal characteristic or affiliation (osobno svojstvo ili pripadnost)"
MINISTRY = "ministry (Ministarstvo znanosti, prosvjete, kulture i športa)"
rulebooks.WHO = {
    "RB": "this Rulebook", "GL": "these Guidelines (Smjernice)", "MIN": MINISTRY, "MR": "minister",
    "ZAV": "pedagogical institute (Zavod za odgoj i obrazovanje)", "ADV": "pedagogical institute (adviser; stručni savjetnik)",
    "ZD": "pedagogical institute (director; ravnatelj Zavoda)", "ZVC": "pedagogical institute (professional council; Stručno vijeće)",
    "ZDH": "pedagogical institute (director and head of the branch; ravnatelj i voditelj podružnice)",
    "ZCO": "pedagogical institute (supervision commission; povjerenstvo)", "EXT": "pedagogical institute (external associate; vanjski suradnik)",
    "INST": "institution (odgojno-obrazovna ustanova; preschool institution, primary or secondary school)",
    "IDIR": "institution (director; ravnatelj ustanove)", "IGB": "institution (managing body; organ upravljanja)",
    "SUP": "professional-pedagogical supervision (stručno-pedagoški nadzor)",
    "STAFF": "educator, teacher or professional associate (odgojitelj, nastavnik i stručni suradnik)",
    "COM": "institution (assessment commission; povjerenstvo)", "MCOM": "commission appointed by the minister (povjerenstvo koje imenuje ministar)",
    "EE": "educator (assessment element; element vrednovanja)", "TE": "teacher (assessment element; element vrednovanja)",
    "AE": "professional associate (assessment element; element vrednovanja)", "GR": "grade (ocjena)",
    "OUT": "professional work outside teaching (izvannastavni stručni rad)", "DEV": "professional development (stručno usavršavanje)",
    "SCH": "school", "DIR": "school (director; ravnatelj)", "SEC": "school (secretary; tajnik škole)", "EMP": "school employee (djelatnik škole)",
    "WB": "school (working body for a case of discrimination; radno tijelo)", "PED": "professional associate (pedagogue or psychologist; pedagog ili psiholog)",
    "PART": "participant in education (sudionik u procesu odgoja i obrazovanja)", "ANY": "any person", "OMB": "Ombudsman of BiH (Ombudsman Bosne i Hercegovine)",
    "EXP": "person or group of persons exposed to discrimination",
}
rulebooks.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "GROUNDS": GROUNDS, "ZZD": "Zakon o zabrani diskriminacije",
    "NEED": "'potrebno je'; the text names no actor",
    "PROT": "because the person seeks or intends to seek protection from discrimination, or offers or intends to offer evidence of it",
    "BYADV": "PASSIVE, čl. 5 st. (1) names the adviser".replace("PASSIVE", "the text names no actor (passive)"),
    "BYCOM": "the text names no body; čl. 11 st. (2) has the commission explain the grade",
    "EACH": "for each activity of the list",
    "LP": "Zakon o osnovnom školstvu (Kanton 10)", "LS": "Zakon o srednjem školstvu (Kanton 10)", "LD": "Zakon o predškolskom odgoju i obrazovanju (Kanton 10)",
    "KZF": "Krivični zakon Federacije Bosne i Hercegovine",
}

if __name__ == "__main__":
    sys.exit(rulebooks.main(Path(__file__).with_suffix(".txt"), "MH-3523"))
