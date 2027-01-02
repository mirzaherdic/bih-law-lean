#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of three rulebooks of Srednjobosanski kanton (the texts: sbk_school_rulebooks.py): professional-pedagogical
supervision (6/15, 5/22, 7/26), governing boards of schools (8/15) and experimental programmes (4/03) (MH-3517).

  python3 scripts/corpus/sbk_supervision_boards_norms.py

The norms are in the .txt file next to this script, in the format of sbk_school_standards_norms.py, whose writer it uses with its own codes.
Python 3 standard library.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import sbk_school_standards_norms as standards  # noqa: E402

standards.ISSUE = "MH-3517"
standards.WHO = {
    "RB": "this Rulebook", "MR": "minister", "SUP": "professional-pedagogical supervision (stručno-pedagoški nadzor)",
    "MIN": "ministry (Ministarstvo obrazovanja, nauke, kulture i sporta)", "MIN3": "ministry (Ministarstvo prosvjete, znanosti, kulture i športa)",
    "ADV": "adviser for professional-pedagogical supervision (savjetnik za stručno-pedagoški nadzor)",
    "ADC": "candidate for appointment (adviser for professional-pedagogical supervision; savjetnik za stručno-pedagoški nadzor)",
    "PER": "person who meets the conditions for an adviser (lice koje ispunjava uvjete za savjetnika)",
    "THE": "person who carries out the professional-theological supervision (lice za stručno-teološki nadzor)",
    "EDU": "appropriate education of an adviser (odgovarajuća stručna sprema)", "DEP": "ministry (Department for education and science; Odjel za obrazovanje i znanost)",
    "GOV": "government (Vlada Kantona)", "FO": "founder (osnivač)", "GF": "government (Vlada Kantona) or founder (osnivač)",
    "MC": "local self-government unit (municipal council; općinsko vijeće)", "SCH": "school (primary; osnovna škola)",
    "SB": "school (governing board; upravni odbor)", "SBM": "school (governing board; member; član upravnog odbora)",
    "SBP": "school (governing board; president; predsjednik)", "SBD": "school (governing board; deputy president; zamjenik predsjednika)",
    "SBPD": "school (governing board; president or deputy president; predsjednik ili zamjenik)", "SD": "school (director; direktor)",
    "SS": "school (secretary)", "TC": "school (teachers' council; nastavničko vijeće)", "PC": "school (parents' council; vijeće roditelja)",
    "CAND": "candidate for appointment (governing board member; član upravnog odbora škole)",
    "COM": "commission for the choice and appointment of the governing board (komisija)",
    "COMM": "commission for the choice and appointment of the governing board (member; član komisije)",
    "COMP": "commission for the choice and appointment of the governing board (president; predsjednik komisije)",
    "EP": "experimental programme (eksperimentalni program)",
}
standards.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "ZOS": "Zakon o osnovnoj školi", "ZSS": "Zakon o srednjoj školi",
    "I26": "inserted by 7/26 (in force on adoption, 2026-05-25)",
    "D22": "5/22 (in force on adoption, 2022-05-10) deleted item b), eleven years of work experience",
    "NOEXP": "čl. 5 sets no work experience since 5/22 deleted its item b)",
    "BYADV": "the text names no actor (passive), čl. 4 st. (1) and (2) name the adviser or another qualified person",
    "PUB": "school as a public institution (javna ustanova)", "INS": "school as an institution (ustanova) that is not a public one",
    "STAT": "proof: signed statement certified by the competent municipal service",
    "REPF": "candidate or member from the founder", "REPL": "candidate or member from the local community",
    "REPE": "candidate or member from the employees of the school", "REPP": "candidate or member from the parents' council",
    "ADDF": "the school carries out an experimental programme, the text says the funds 'can' be provided and names no body",
}

if __name__ == "__main__":
    sys.exit(standards.main(Path(__file__).with_suffix(".txt")))
