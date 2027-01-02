#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Srednjobosanski kanton adult education standards (2/19) and of the rulebook on the
procedure of establishing that an organiser meets the conditions for work (2/25) of sbk_higher_education.py (MH-3516).

  python3 scripts/corpus/sbk_adult_education_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
ks_higher_education_rulebooks_norms.py, whose `main` writes them; the codes of addressees and the short forms are here ('3..a' is čl. 3 tač. a).
Python 3 standard library.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402

PROV = "adult education provider (organizator obrazovanja odraslih)"
rulebooks.WHO = {
    "ST": "these Standards (Standardi i normativi)", "RB": "this Rulebook", "P": PROV, "PD": PROV[:-1] + "; director; direktor)",
    "AC": PROV[:-1] + "; andragogical council; andragoško vijeće)", "AW": "andragogical staff member (andragoški radnik)",
    "T": "teacher (nastavnik / andragoški radnik)", "L": "adult learner (polaznik)", "EX": "examination committee (ispitna komisija)",
    "HOST": "legal person where practical teaching is carried out (drugo pravno lice)",
    "APB": "appointing body of the director", "PROG": "adult education programme (program obrazovanja odraslih)", "LES": "lesson (nastavni čas)",
    "MIN": "ministry (Ministarstvo obrazovanja, nauke, kulture i sporta)",
    "MIN2": "ministry (Ministarstvo obrazovanja, nauke, mladih, kulture i sporta)", "MR": "minister", "GOV": "government (Vlada Kantona)",
    "KOM": "commission (komisija) appointed by the minister", "KM": "commission member (komisija appointed by the minister)",
    "AP": "applicant (podnosilac zahtjeva)", "PROC": "procedure of establishing that the conditions for work are met (postupak)",
    "CRIT": "criteria (kriteriji)",
}
rulebooks.SHORT.update({
    "LAW": "Zakon o obrazovanju odraslih osoba (SBK, 5/17, 10/21)", "STD": "Standardi i normativi za obrazovanje odraslih osoba (SBK, 2/19)",
    "ART10": "čl. 10 of the law deals with the Register: čl. 10 st. 1 of these Standards or čl. 26 st. 1 of the law is read as meant",
})
whole = rulebooks.writer.value
rulebooks.writer.value = lambda text: float(text) if re.fullmatch(r"\d+\.\d+", text) else whole(text)

if __name__ == "__main__":
    sys.exit(rulebooks.main(Path(__file__).with_suffix(".txt"), "MH-3516"))
