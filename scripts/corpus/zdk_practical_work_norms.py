#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of three rulebooks of Zeničko-dobojski kanton (zdk_pupil_bylaws.py; MH-3570): holiday
practice (3/19), practical teaching outside the school (3/19) and the verification of employers for adult learners (18/19).

  python3 scripts/corpus/zdk_practical_work_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
bpk_standards_norms.py, whose writer this script uses with its own addressees and abbreviations. Of its own: '17..a' is item a) of an
article's unnumbered paragraph. Run it again after a rebuild of the text. Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import bpk_standards_norms as form  # noqa: E402
import check_norms  # noqa: E402

CHAMBER = "Chamber of Commerce (Privredna komora Zeničko-dobojskog kantona"
form.WHO = {
    "RB": "this Rulebook", "MIN": "ministry (Ministarstvo za obrazovanje, nauku, kulturu i sport ZDK)",
    "S": "school (secondary; technical, related or vocational; srednja tehnička i srodna ili stručna škola)",
    "SV": "school (secondary; technical, vocational, mixed or other with practical teaching; škola srednjeg stručnog obrazovanja i obuke)",
    "ST": "school (team of the director, the practical teaching teacher and the coordinator; tim škole)",
    "HP": "holiday practice (ferijalna praksa)", "PT": "practical teaching (praktična nastava)",
    "BE": "business entity (privredni subjekt)", "CH": "coordinator of holiday practice (koordinator ferijalne prakse; teacher of the school)",
    "CB": "coordinator of holiday practice at the business entity (koordinator PS)",
    "CO": "practical training coordinator (koordinator praktične nastave)", "TP": "teacher (practical teaching; nastavnik praktične nastave)",
    "CT": "practical training coordinator and teacher (practical teaching) (koordinator i nastavnik praktične nastave)",
    "PLT": "practical training coordinator, teacher (practical teaching) and mentor (koordinator, nastavnik praktične nastave i mentor)",
    "M": "mentor (at the business entity)", "P": "pupil", "PM": "pupil (minor; maloljetni učenik)", "PA": "pupil (of age; punoljetan učenik)",
    "PS": "pupil (with special educational needs)", "PP": "pupil or parent (roditelj/staratelj)", "PAR": "parent (roditelj/staratelj)",
    "PL": "Plan of practical teaching (Plan izvođenja praktične nastave)", "AC": "Cooperation Contract (Ugovor o saradnji)",
    "AP": "Practical Teaching Contract (Ugovor o izvođenju praktične nastave)",
    "ACP": "contracting party (Cooperation Contract; ugovorna strana)", "APP": "contracting party (Practical Teaching Contract; ugovorna strana)",
    "KO": CHAMBER + ")", "KOR": CHAMBER + "; person authorised to keep the Single Register; lice ovlašteno za vođenje Jedinstvenog registra)",
    "E": "employer (poslodavac)", "EE": "employee of the employer engaged in the practical education of learners (zaposleni kod poslodavca)",
    "OR": "adult education provider (organizator obrazovanja odraslih)", "L": "adult learner (polaznik)",
    "MO": "ministry (Ministarstvo za obrazovanje, nauku, kulturu i sport ZDK) and adult education provider (organizator obrazovanja odraslih)",
    "OE": "adult education provider and employer (organizator obrazovanja i poslodavac)", "LE": "adult learner and employer (polaznik i poslodavac)",
    "REG": "Single Register of Employers (Jedinstveni registar poslodavaca)",
}
form.SHORT = {"PASSIVE": "the text names no actor (passive)", "LSS": "Zakon o srednjoj školi (ZDK, 9/17)",
              "LAO": "Zakon o obrazovanju odraslih (ZDK, 5/14 and 13/18)"}


def main() -> int:
    source = Path(__file__).with_suffix(".txt")
    form.main(source, "MH-3570")
    problems = []
    for line in source.read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            folder = form.writer.CORPUS / line[2:].strip()
            problems += check_norms.check(folder, folder / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
