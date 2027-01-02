#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of six Zeničko-dobojski kanton rulebooks of zdk_pupil_bylaws.py (MH-3567): matura in the gymnasium
(11/26) and by modular curricula (9/20), modular assessment (6/17), recognition of primary and secondary school documents (both 5/21) and of
higher education qualifications (7/19).

  python3 scripts/corpus/zdk_school_examinations_norms.py

The norms are in the .txt file next to this script, in the format of ks_higher_education_rulebooks_norms.py, whose writer it uses with its own
codes. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402

LP, LS = "Zakon o osnovnoj školi (ZDK, 3/18)", "Zakon o srednjoj školi (ZDK, 9/17)"
LANG = "Bosnian, Croatian or Serbian language and literature"
rulebooks.WHO = {
    "RB": "this Rulebook", "MIN": "ministry (Ministarstvo za obrazovanje, nauku, kulturu i sport ZDK)", "MR": "minister",
    "FMIN": "ministry (Federalno ministarstvo obrazovanja i nauke)",
    "P": "pupil", "PAR": "parent", "SCH": "school (secondary; srednja škola)", "DIR": "school (director; direktor)",
    "TC": "school (teachers' council; nastavničko vijeće)", "CC": "school (class council; razredno vijeće)",
    "TG": "school (subject-teachers' group; stručni aktiv)", "TN": "teacher (nastavnik)",
    "ST": "teacher (subject teacher; predmetni nastavnik)", "CT": "teacher (class teacher; razrednik)",
    "EB": "examination board (ispitni odbor)", "EBP": "examination board (president; predsjednik ispitnog odbora)",
    "EBD": "examination board (deputy president; zamjenik predsjednika)", "EBS": "examination board (secretary; sekretar ispitnog odbora)",
    "EBALL": "examination board (president, secretary and all members; ispitni odbor)",
    "EX": "examination committee (ispitna komisija)", "EXP": "examination committee (president; predsjednik ispitne komisije)",
    "EXI": "examination committee (examiner; nastavnik-ispitivač)", "EXM": "examination committee member (ispitna komisija)",
    "EXS": "examination committee (permanent member; stalni član)",
    "MAT": "matura examination (matura)", "GRA": "grading (ocjenjivanje)", "GS": "general success (opći uspjeh)",
    "COND": "conduct grade (ocjena vladanja)",
    "NOS": "nostrification (nostrifikacija)", "EKV": "equivalent translation (ekvivalentno prevođenje; ekvivalencija)",
    "FD": "foreign educational document (inostrana obrazovna isprava)", "APP": "applicant for recognition (podnosilac zahtjeva)",
    "KOM": "recognition commission (Komisija za nostrifikaciju/ekvivalenciju)",
    "KOP": "recognition commission (president; predsjednik Komisije)", "DEC": "decision on recognition (Rješenje)",
    "HEI": "higher education institution (visokoškolska ustanova)", "SEN": "higher education institution (senate; senat)",
    "REC": "higher education institution (rector, or director; rektor/direktor)",
    "RA": "recognition authority (nadležni organ za priznavanje)", "HQ": "holder of a foreign qualification (nosilac kvalifikacije)",
    "FQ": "foreign higher education qualification (inostrana visokoškolska obrazovna kvalifikacija)",
    "ACR": "academic recognition (akademsko priznavanje)", "PRR": "professional recognition (stručno priznavanje)",
    "DIF": "essential difference (bitna razlika)",
}
rulebooks.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "LAWP": LP, "LAWS": LS, "LANG": LANG,
    "DOC": "Pravilnik o sadržaju i načinu vođenja dokumentacije i evidencije u srednjoj školi i domu učenika",
    "TAX": "Zakon o administrativnim taksama i tarifi kantonalnih administrativnih taksi Zeničko-dobojskog kantona",
    "ZUP": "Zakon o upravnom postupku (Službene novine FBiH 2/98, 48/99)",
    "CIP": "recognition centre (Centar za informisanje i priznavanje dokumenata iz oblasti visokog obrazovanja, CIP)",
    "DISC": "the pupil permanently stays away from teaching or commits various disciplinary offences",
    "PRIN": "a principle on which recognition should (treba) be based",
    "DOCR": "request for professional recognition",
}

# averages and half an hour are numbers ("2.49", "0.5")
whole = rulebooks.writer.value
rulebooks.writer.value = lambda text: float(text) if re.fullmatch(r"\d+\.\d+", text) else whole(text)

MODULAR = "canton-zenicko-dobojski/pravilnik-o-pracenju-vrednovanju-i-ocjenjivanju-ucenika-po-modularnim-nastavnim-planovima-i-programima"
EMPTY = {"provision": "čl. 9 st. 5", "status": "no_norm", "note": "Read: the gazette prints only the number '(5)', without text.",
         "issue": "MH-3567"}


def main() -> int:
    status = rulebooks.main(Path(__file__).with_suffix(".txt"), "MH-3567")
    with (rulebooks.writer.CORPUS / MODULAR / "coverage.jsonl").open("a", encoding="utf-8") as file:
        file.write(json.dumps(EMPTY, ensure_ascii=False) + "\n")
    return status


if __name__ == "__main__":
    sys.exit(main())
