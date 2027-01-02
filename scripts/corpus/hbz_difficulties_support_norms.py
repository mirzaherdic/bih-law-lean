#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Kanton 10 rulebook on children with difficulties in development (8/17 with 3/22, 1/24,
3/24) and instruction on educational support (7/21) (hbz_school_rules.py; MH-3522).

  python3 scripts/corpus/hbz_difficulties_support_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
hbz_school_standards_norms.py, whose writer is used. Run it again after a rebuild of the text. Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import hbz_school_standards_norms as hbz  # noqa: E402

hbz.ISSUE = "MH-3522"
hbz.bpk.ANNEX = "Privitak 1"   # cited as a whole, key 'V1'
CITE, IDENT = hbz.writer.cite, hbz.writer.ident
hbz.writer.cite = lambda key: hbz.bpk.ANNEX if key == "V1" else CITE(key)
hbz.writer.ident = lambda key: "privitak-1" if key == "V1" else IDENT(key)
hbz.WHO = {
    "RB": "this Rulebook (Pravilnik)", "IN": "this Instruction (Naputak)",
    "I": "preschool institution or school (predškolska ustanova/škola)", "S": "school (škola)", "SP": "school (primary; osnovna škola)",
    "SD": "school (director; ravnatelj)", "ST": "school (school professional team; stručni tim škole)",
    "SS": "school (professional service; stručna služba škole)",
    "SO": "special organisation of education (posebna organizacija odgoja i obrazovanja)",
    "SOT": "special organisation of education (team; tim)",
    "COM": "commission (Povjerenstvo za utvrđivanje psihofizičkog stanja učenika or Prvostupanjsko stručno povjerenstvo)",
    "COM1": "commission (Prvostupanjsko stručno povjerenstvo)",
    "MUN": "local self-government unit (municipal administration body for education; općinski organ uprave nadležan za poslove školstva) or Centre (Centar)",
    "MIN": "ministry (Ministarstvo znanosti, prosvjete, kulture i športa)",
    "T": "teacher (učitelj/nastavnik)", "TN": "teacher (nastavnik)", "TC": "teacher (class teacher; razrednik)",
    "REH": "professional associate (special educator and rehabilitator; edukacijski rehabilitator)",
    "EXP": "specialist in education and rehabilitation (stručnjak edukacijsko-rehabilitacijskoga profila)",
    "PP": "professional associate (pedagogue and/or psychologist; pedagog i/ili psiholog)",
    "PN": "professional associate (pedagogue or psychologist appointed under čl. 28 st. 4)",
    "AS": "teaching assistant (asistent)", "ALL": "participants in education and providers of professional support (svi sudionici odgojno-obrazovnoga procesa i pružatelji profesionalne potpore)",
    "P": "pupil (with difficulties in development; učenik s poteškoćama u razvoju)", "PM": "pupil (with greater difficulties in development; učenik s većim poteškoćama u razvoju)",
    "PI": "pupil (učenik)", "PAR": "parent (roditelj/skrbnik)",
    "RIP": "regular programme with individualised procedures (redoviti program uz individualizirane postupke)",
    "IPP": "regular programme with adapted content and individualised procedures (redoviti program uz prilagodbu sadržaja i individualizirane postupke)",
    "SPR": "special programme with individualised procedures (posebni program uz individualizirane postupke)",
    "SPL": "special programme for acquiring competences in daily living and work (posebni program za stjecanje kompetencija u aktivnostima svakodnevnog života i rada)",
    "ERP": "programme of educational-rehabilitation procedures (program edukacijsko-rehabilitacijskih postupaka)",
    "EXT": "programme of the extended professional procedure (program produženoga stručnog postupka)",
    "REP": "rehabilitation programmes (rehabilitacijski programi)",
    "K": "kind of difficulty (vrsta poteškoće)", "BL": "blindness (sljepoća)", "DF": "deafness (gluhoća)", "HH": "hearing impairment (nagluhost)",
    "MR": "cognitive dysfunction (stupnjevi kognitivne disfunkcionalnosti)",
    "L": "lighter unacceptable conduct (lakše neprihvatljivo ponašanje)", "M": "more serious unacceptable conduct (teže neprihvatljivo ponašanje)",
    "H": "serious unacceptable conduct (teško neprihvatljivo ponašanje)", "X": "especially serious unacceptable conduct (osobito teško neprihvatljivo ponašanje)",
    "ID": "identification of pupils at risk (identifikacija učenika u riziku)", "TR": "professional treatment (stručni tretman)",
    "REG": "register of unacceptable conduct and protection of pupils (evidencija)", "FORM": "form (Obrazac za evidentiranje)",
}
hbz.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "OPEN": "'naročito': the list is not exhaustive",
    "R322": "as replaced by 3/22 (in force on adoption, 10. 1. 2022)", "I322": "inserted by 3/22 (in force on adoption, 10. 1. 2022)",
    "I124": "inserted by 1/24 (in force on adoption, published 23. 1. 2024)", "I324": "inserted by 3/24 (in force on adoption, published 8. 3. 2024)",
    "ZOS": "Zakon o osnovnom školstvu", "ONEOF": "one of the listed profiles is enough ('jedne od sljedećih')",
    "CENTAR": "'Centar' is the text's short name for the municipal body competent for social care",
}


def main() -> int:
    acts = []
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            acts.append((line[2:].strip(), [], []))
        elif line and not line.startswith("#"):
            acts[-1][2].append(line)
    for act in acts:
        hbz.write(*act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
