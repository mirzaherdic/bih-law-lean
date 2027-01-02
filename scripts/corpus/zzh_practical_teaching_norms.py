#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of four rulebooks of Zapadnohercegovački kanton: cantonal professional teams of
teachers, municipal/city advisory councils, practical teaching and the training of mentors (MH-3505).

  python3 scripts/corpus/zzh_practical_teaching_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
hbz_school_standards_norms.py, whose writer this script uses with its own addressees and abbreviations. Run it again after a
rebuild of the text. Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import hbz_school_standards_norms as form  # noqa: E402

TEAMS = "cantonal professional teams of teachers (Županijski stručni aktivi učitelja i nastavnika"
COUNCIL = "municipal/city advisory council (općinsko/gradsko savjetodavno vijeće"
form.ISSUE = "MH-3505"
form.WHO = {
    "RB": "this Rulebook", "MIN": "ministry (Ministarstvo obrazovanja, znanosti, kulture i športa Županije Zapadnohercegovačke)",
    "MR": "minister", "MREP": "ministry (representative appointed to a cantonal professional team; imenovani predstavnik Ministarstva)",
    "S": "school", "SA": "school (professional team; stručni aktiv škole)",
    "CT": TEAMS + ")", "CTH": TEAMS + "; head; voditelj)", "CTM": TEAMS + "; member; predstavnik)",
    "TE": "teacher (učitelj or nastavnik)",
    "V": "school (vocational; ustanova za srednje strukovno obrazovanje i obuku)", "VD": "school (director; ravnatelj)",
    "VB": "school (school board; školski odbor)", "FO": "founder (osnivač)",
    "AC": COUNCIL + ")", "ACP": COUNCIL + "; president; predsjednik)", "ACM": COUNCIL + "; member; član)",
    "ACK": COUNCIL + "; person keeping the minutes, a representative of the school)",
    "MAY": "local self-government unit (mayor; gradonačelnik/načelnik)",
    "BE": "business entity (poslovni subjekt)", "M": "mentor (at the business entity)", "CO": "practical training coordinator (koordinator praktične nastave)",
    "TP": "teacher (practical training; nastavnik praktične nastave)", "P": "pupil", "PD": "pupil (with difficulties in development)",
    "PP": "pupil or parent (roditelj/skrbnik)", "PT": "practical training (praktična nastava)",
    "TC": "trainee mentor (polaznik obuke)", "TR": "training provider (izvođač obuke)", "TO": "training organiser (organizator obuke)",
    "PRG": "Programme of basic training for mentors (Program osnovne obuke za mentore)",
}
form.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "LSV": "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj",
    "LOS": "Zakon o odgoju i obrazovanju u osnovnoj školi", "LSS": "Zakon o odgoju i obrazovanju u srednjoj školi",
    "LUD": "Zakon o udžbenicima i drugim nastavnim sredstvima za osnovne i srednje škole u Županiji Zapadnohercegovačkoj",
}


def main() -> int:
    acts, problems = [], []
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            acts.append((line[2:].strip(), []))
        elif line and not line.startswith("#"):
            acts[-1][1].append(line)
    for act, lines in acts:
        folder = form.writer.CORPUS / act
        (folder / "coverage.jsonl").unlink(missing_ok=True)   # an act without records gets no file
        form.write(act, [], lines)
        problems += check_norms.check(folder, folder / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
