#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of six Kanton 10 rulebooks of hbz_education_bylaws.py (MH-3527): accreditation (2/13), diplomas (1/10),
the recognition fee (5/09, 4/21), the professional exams of preschool (5/10) and school staff (2/09), and the additional pedagogical education (5/10).

  python3 scripts/corpus/hbz_education_bylaws_norms.py

The norms are in the .txt file next to this script, in the format of ks_higher_education_rulebooks_norms.py, whose writer it uses with its own
codes. Python 3 standard library.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402

PO = "accreditation commission (povjerenstvo stručnjaka"
EX = "examination committee (stručno ispitno povjerenstvo"
rulebooks.WHO = {
    "RB": "this Rulebook", "MIN": "ministry (Ministarstvo znanosti, prosvjete, kulture i športa)", "MR": "minister",
    "HEI": "higher education institution (visokoškolska ustanova)", "HEA": "higher education institution (accredited)",
    "HEC": "higher education institution (conditionally accredited; uvjetno akreditirana)",
    "SEN": "higher education institution (senate; senat)", "UNI": "university (sveučilište)", "COL": "college (visoka škola)",
    "AG": "accreditation agency (Agencija za razvoj visokog obrazovanja i osiguranje kvalitete, HEA)",
    "PO": PO + ")", "ACC": "accreditation (akreditacija)", "RUL": "ruling on accreditation (rješenje o akreditaciji)",
    "PAR": "participants in the accreditation procedure (sudionici u postupku akreditacije)",
    "DIP": "diploma (diploma)", "SUP": "diploma supplement (dodatak diplomi)",
    "FEE": "fee for the costs of recognition (naknada za troškove postupka)", "AP": "applicant (podnositelj zahtjeva)",
    "TR": "trainee (vježbenik)", "VOL": "person without work experience (volunteer trainee; volonterski staž)", "ME": "mentor (mentor)",
    "SC": "school (osnovna ili srednja škola)", "SCD": "school (director; ravnatelj)",
    "KG": "preschool institution (dječji vrtić)", "KGD": "preschool institution (director; ravnatelj)",
    "EX": EX + ")", "EXP": EX + "; president; predsjednik)", "EXM": EX + "; president and members)",
    "EXA": EX + "; examiner in methodology; ispitivač metodike)", "EXL": EX + "; ministry's representative, a graduate lawyer; predstavnik Ministarstva)",
    "EXS": EX + "; administrative secretary; administrativni tajnik)",
    "CA": "candidate for the professional examination (kandidat)", "SI": "professional examination (stručni ispit)", "EMP": "employer (poslodavac)",
    "REC": "Record of certificates (Knjiga evidencije)",
}
rulebooks.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "HEL": "Zakon o visokom obrazovanju (Kanton 10, 9/09)",
    "FHEL": "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini", "REL": "Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava (Kanton 10, 11/06, 5/09)",
    "PSL": "Zakon o osnovnom školstvu (Kanton 10, 12/04, 12/08)", "SSL": "Zakon o srednjem školstvu (Kanton 10, 12/04, 12/08)",
    "PRL": "Zakon o predškolskom odgoju i obrazovanju (Kanton 10, 8/09)",
    "BY421": "as replaced by 4/21 (in force on its adoption, 2021-03-02)",
    "SCHOOLWORD": "the text speaks of a school, as the school rulebook 2/09 does; the rulebook is about kindergartens",
}

if __name__ == "__main__":
    sys.exit(rulebooks.main(Path(__file__).with_suffix(".txt"), "MH-3527"))
