#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the eight Zapadnohercegovački kanton rulebooks on adult and higher education
(MH-3504).

  python3 scripts/corpus/zzh_adult_higher_education_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
hbz_school_standards_norms.py, whose writer this script uses with its own addressees and abbreviations. Run it again after a
rebuild of the text. Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import hbz_school_standards_norms as writer  # noqa: E402

writer.ISSUE = "MH-3504"
HEI = "higher education institution (visokoškolska ustanova)"
writer.WHO = {
    "RB": "this Rulebook",
    "MIN": "ministry (Ministarstvo obrazovanja, znanosti, kulture i športa Županije Zapadnohercegovačke)", "MR": "minister",
    "AI": "adult education institution (ustanova za obrazovanje odraslih)",
    "AP": "adult education provider (organizator obrazovanja odraslih)", "AL": "adult learner (polaznik)",
    "AW": "andragogical staff member (andragoški radnik)", "APR": "adult education programme (program obrazovanja odraslih)",
    "AD": "adult education institution (director; ravnatelj)", "AH": "adult education institution (programme head; stručni voditelj)",
    "AB": "adult education institution (school board; školski odbor)", "AE": "adult education institution (professional body; stručno tijelo ustanove)",
    "AF": "founder (osnivač) of an adult education institution",
    "AFI": "founder (osnivač) or adult education institution (ustanova za obrazovanje odraslih)",
    "C4": "commission for assessing the justification of founding (povjerenstvo iz stavka (4))",
    "C10": "commission for establishing the conditions for carrying out a programme (Povjerenstvo za utvrđivanje uvjeta za izvođenje programa)",
    "T": "teacher (subject teacher; predmetni učitelj/nastavnik)", "EC": "examination committee (ispitno povjerenstvo)",
    "RG": "Register (Registar)", "KR": "person authorised to keep the Register (ovlaštena osoba za vođenje Registra)",
    "HEI": HEI, "HEA": "higher education institution (accredited; akreditirana visokoškolska ustanova)",
    "SEN": "higher education institution (senate; senat)", "UNI": "university (sveučilište)", "COL": "college (visoka škola)",
    "HF": "founder (osnivač) of a higher education institution", "HFI": "founder (osnivač) or higher education institution (visokoškolska ustanova)",
    "HC": "expert commission (stručno povjerenstvo)", "HC2": "expert commission (posebno Povjerenstvo; čl. 6 st. (2))",
    "AG": "accreditation agency (Agencija za razvoj visokog obrazovanja i osiguranje kvalitete, HEA)",
    "EX": "expert commission (povjerenstvo stručnjaka)", "ACC": "accreditation (akreditacija)",
    "RC": "registrar commission (povjerenstvo matičara)", "RS": "registrar commission (secretary; tajnik povjerenstva matičara)",
    "DI": "diploma (diploma)", "DS": "diploma supplement (dodatak diplomi)",
}
writer.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "RULE": "as a rule (u pravilu)",
    "ZOO": "Zakon o obrazovanju odraslih (17/15)", "ZVO": "Zakon o visokom obrazovanju (10/09)",
    "OZVO": "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
}


def main() -> int:
    acts = []
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            acts.append((line[2:].strip(), [], []))
        elif line and not line.startswith("#"):
            acts[-1][2].append(line)
    for act in acts:
        writer.write(*act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
