#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the ŽZH rulebook on preschool pedagogical standards (8/07, zzh_school_standards.py; MH-3502).

  python3 scripts/corpus/zzh_preschool_standards_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
hbz_school_standards_norms.py, whose writer is used. Run it again after a rebuild of the text. Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import hbz_school_standards_norms as hbz  # noqa: E402

hbz.ISSUE = "MH-3502"
hbz.WHO = {
    "RB": "this Rulebook (Pravilnik o pedagoškim standardima)", "PI": "preschool institution (predškolska ustanova)",
    "NUR": "nursery (jaslice)", "KIN": "kindergarten (vrtić)", "PLA": "playroom (igraonica)",
    "KSP": "kindergarten (special group; specijalna odgojna grupa)", "FO": "founder (osnivač) of a preschool institution",
    "PD": "preschool institution (director; ravnatelj)", "EMP": "preschool institution (director as employer; poslodavac)",
    "EDU": "educator (odgojitelj)", "CAR": "carer (njegovatelj)", "PA": "professional associate (stručni suradnik)",
    "PED": "professional associate (pedagogue; pedagog)",
}
hbz.SHORT = {
    "PASSIVE": "the text names no actor (passive)",
    "ZPO": "Zakon o predškolskom odgoju i naobrazbi (ŽZH 7/98)",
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
