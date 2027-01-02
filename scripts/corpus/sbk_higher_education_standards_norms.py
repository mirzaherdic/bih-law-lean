#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of two Srednjobosanski kanton bylaws on higher education of sbk_higher_education.py (MH-3514): the
standards and norms (11/13) and the rulebook on the founding commission (povjerenstvo matičara, 9/13).

  python3 scripts/corpus/sbk_higher_education_standards_norms.py

The norms are in the .txt file next to this script, in the format of bpk_standards_norms.py, whose writer it uses with its own codes.
Python 3 standard library.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpk_standards_norms as base  # noqa: E402

base.WHO = {
    "ST": "Standards and norms (Standardi i normativi)", "RB": "this Rulebook",
    "MIN": "ministry (Ministarstvo obrazovanja, znanosti, kulture i športa)", "GOV": "government (Vlada Kantona)",
    "AG": "accreditation agency (Agencija za razvoj visokog obrazovanja i osiguranje kvalitete, HEA)",
    "EQA": "external quality assurance agency (agencija za eksterno osiguranje kvalitete)",
    "FO": "founder (osnivač)", "FP": "founder (osnivač) of a private higher education institution",
    "H": "higher education institution (visokoškolska ustanova)", "HP": "higher education institution (public)",
    "HF": "higher education institution (visokoškolska ustanova) or founder (osnivač)",
    "HU": "university (sveučilište)", "HC": "college (visoka škola)", "SEN": "higher education institution (senate; senat)",
    "OU": "organisational unit (fakultet, akademija, visoka škola)", "LBY": "library (knjižnica visokoškolske ustanove)",
    "AT": "academic staff member (teacher; nastavnik)", "ATP": "academic staff member (full professor, associate professor or docent)",
    "AAL": "academic staff member (assistant or lector; asistent / lektor)",
    "ASL": "academic staff member (senior assistant, assistant or lector; viši asistent, asistent i lektor)",
    "AAB": "senior assistant, assistant or laboratory assistant (viši asistent, asistent, laborant)", "AB": "laboratory assistant (laborant)",
    "REC": "university (rector; rektor)", "VR": "university (vice-rector; prorektor)",
    "DEA": "organisational unit (dean) or college (director) (dekan / ravnatelj)", "VD": "organisational unit (vice-dean; prodekan)",
    "HD": "organisational unit (head of department; šef odsjeka)", "STU": "student",
    "RC": "registrar commission (povjerenstvo matičara)", "RCM": "registrar commission member (oldest; najstariji član)",
    "RCS": "registrar commission (secretary; tajnik povjerenstva)",
}
base.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "TREBA": "worded 'treba'",
    "LAWH": "Zakon o visokom obrazovanju (SBK, 4/13)", "FHEL": "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    "W40": "within the 40-hour working week, besides the other prescribed duties",
    "ENQA": "čl. 3 to 6 reproduce the European standards (ENQA); čl. 2 st. (3) f) binds the institution to those on internal quality assurance",
    "ENQX": "čl. 3 to 6 reproduce the European standards (ENQA); nothing else in the act binds the institutions or agencies to those on external quality assurance",
    "FIND": "the text states it as a fact, not as a duty ('ima', 'osigurava')",
    "EXIST": "institutions existing when the Standards were adopted, registered under the regulations in force",
    "BEFORE": "after the consent to the founding study and before the competent ministry issues the ruling that the conditions for founding and start of work are met",
}

if __name__ == "__main__":
    sys.exit(base.main(Path(__file__).with_suffix(".txt"), "MH-3514"))
