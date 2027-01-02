#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of four acts of Srednjobosanski kanton: school excursions, own revenue of schools, exemption
from school fees, own public revenue of budget users (the texts: sbk_school_rulebooks.py) (MH-3519).

  python3 scripts/corpus/sbk_excursions_revenue_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script; its format is that of
sbk_school_standards_norms.py, whose reader writes them. Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import sbk_school_standards_norms as base  # noqa: E402

WHO = {
    "RB": "this Rulebook (Pravilnik)", "CR": "these Criteria (Kriteriji)", "ANY": "any person",
    "MIN": "ministry (Ministarstvo obrazovanja, nauke, kulture i sporta)", "MF": "ministry (Ministarstvo finansija)",
    "MRF": "minister (ministar finansija)", "S": "school", "SS": "school (secondary)", "SP": "school (primary; osnovna škola)",
    "SD": "school (director; direktor)", "SB": "school (governing board; upravni odbor)",
    "STC": "school (teachers' council; učiteljsko / nastavničko vijeće)",
    "T": "teacher (nastavnik)", "TC": "teacher (class teacher; razrednik)", "TL": "teacher (leader of the activity; nastavnik vodilac)",
    "TE": "teacher (accompanying; nastavnik pratilac)", "TLE": "teacher (leader or accompanying; nastavnik vodilac i nastavnik pratilac)",
    "K": "selection committee (komisija za provođenje javnoga poziva i izbor najpovoljnije ponude)",
    "KP": "selection committee (president; predsjednik komisije)", "KM": "selection committee (member; član komisije)",
    "BID": "bidder (ponuđač)", "PRO": "service provider (davalac usluga)", "OTH": "provider of educational programmes (ostala pravna ili fizička lica)",
    "P": "pupil", "PP": "pupil (primary school)", "PS": "pupil (secondary school)", "PR": "pupil (regular; redovni učenik, secondary school)",
    "PAR": "parent (roditelj, also staratelj / udomitelj)", "F": "founder (osnivač)",
    "AEC": "commission for adult education (komisija za organizovanje i provedbu obrazovanja odraslih lica)",
    "EXC": "examination committee (ispitna komisija)", "AL": "adult learner (kandidat; vanredni kandidat)",
    "BU": "budget user (budžetski korisnik)", "MBU": "ministries and other budget users (ministarstva i drugi budžetski korisnici)",
    "OR": "own revenue (vlastiti prihod)", "OTR": "other revenue (ostali prihodi)", "LC": "lease contract (ugovor o zakupu)",
    "CAN": "canton (Kanton; its budget)",
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)", "R26": "as replaced by 5/26 (in force on adoption, 18. 3. 2026)",
    "LATER": "the later rulebook on own public revenue 6/24 (in force 30. 5. 2024) leaves budget users, schools among them, 100 % of the own revenue of its čl. 5 and repeals this rulebook nowhere in words",
    "RB624": "Pravilnik o vrstama vlastitih javnih prihoda Srednjobosanskog kantona", "ZOS": "Zakon o osnovnoj školi", "ZSS": "Zakon o srednjoj školi",
}

if __name__ == "__main__":
    base.ISSUE, base.WHO, base.SHORT = "MH-3519", WHO, SHORT
    base.__file__ = __file__  # main() reads the .txt file next to this script
    sys.exit(base.main())
