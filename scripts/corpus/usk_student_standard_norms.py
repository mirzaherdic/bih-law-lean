#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Unsko-sanski kanton law on student standard and its rulebook on pupils'
homes (MH-3563).

  python3 scripts/corpus/usk_student_standard_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
hbz_school_standards_norms.py, whose writer this script uses with its own addressees and abbreviations. Run it again after a
rebuild of the text (usk_school_staff.py). Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import hbz_school_standards_norms as form  # noqa: E402

form.ISSUE = "MH-3563"
form.WHO = {
    "LAW": "this Law", "RB": "this Rulebook", "AP": "any person",
    "MIN": "ministry (Ministarstvo obrazovanja, nauke, kulture i sporta USK)", "MR": "minister",
    "GOV": "government (Vlada USK)", "ASM": "Assembly (Skupština USK)", "CAN": "canton (USK; its budget)",
    # student standard
    "ST": "student", "STF": "student (foreign national; strani državljanin)", "STV": "student (from a vulnerable social group; osjetljiva društvena grupa)",
    "STN": "student (with special needs; student sa posebnim potrebama)", "STG": "student (exceptionally gifted; izuzetno nadareni)",
    "U": "institution of student standard (ustanova studentskog standarda)", "UC": "student centre (studentski centar)",
    "UH": "student hall of residence (studentski dom)", "UU": "organisational unit of an institution of student standard (jedinica)",
    "UB": "institution of student standard (governing board; upravni odbor)",
    "UBP": "institution of student standard (president of the governing board; predsjednik upravnog odbora)",
    "UBM": "institution of student standard (member of the governing board; član upravnog odbora)",
    "UCB": "student centre (governing board; upravni odbor)",
    "D": "institution of student standard (director; direktor)", "AD": "institution of student standard (acting director; vršilac dužnosti direktora)",
    "K": "institution of student standard (competition commission; konkursna komisija)",
    "E": "institution employee (uposleni)", "F": "founder (osnivač)", "FC": "founder (osnivač) of an institution of student standard",
    "FR": "founder's representative (predstavnik osnivača), or the competent ministry",
    "CB": "candidate for appointment (member of the governing board; član upravnog odbora)", "CD": "candidate for appointment (director; direktor)",
    "CE": "candidate for employment", "BIH": "University (Univerzitet u Bihaću)", "HEI": "higher education institution (visokoškolska ustanova)",
    "HER": "higher education institution (rector, or director; rektor/direktor)",
    "SU": "Students' Union (Unija studenata Univerziteta u Bihaću)", "SO": "student organisation (studentska organizacija)",
    "SOP": "student organisation (president; predsjednik)", "SOM": "student organisation (member; član)",
    "SA": "student associations (studentska udruženja)", "SR": "students' representative (studentski predstavnik)",
    "EC": "election commission (izborna komisija)", "ECM": "election commission (member)",
    "CC": "complaints commission (komisija za prigovore)", "CCM": "complaints commission (member)",
    "IN": "inspector (inspektor za visoko obrazovanje)", "DR": "doctor (izabrani ljekar nadležne zdravstvene ustanove)",
    "UNI": "trade union (representative; reprezentativni sindikat)",
    # pupils' homes
    "H": "pupils' residence (dom učenika)", "HD": "pupils' residence (director; direktor)", "HDS": "school or pupils' residence (director; direktor škole/doma)",
    "HEC": "pupils' residence (educators' council; odgajateljsko vijeće)", "HK": "pupils' residence (ranking commission; Komisija)",
    "HS": "pupils' residence (secretary; sekretar)", "HB": "school or pupils' residence (school board or governing board; Školski/Upravni odbor)",
    "P": "pupil", "PF": "pupil (foreign national; strani državljanin)", "CP": "candidate for a place in the pupils' residence", "PAR": "parent",
    "SH": "school or pupils' residence (škola/dom)",
}
form.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "R1925": "as replaced by 19/25 (in force 2025-08-06)",
    "A1925": "as amended by 19/25 (in force 2025-08-06)", "I1925": "inserted by 19/25 (in force 2025-08-06)",
    "GENERAL": "meets the general conditions of čl. 4", "ZSO": "Zakon o srednjem obrazovanju",
}


def main() -> int:
    acts, problems = [], []
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            act, _, condition = line[2:].partition(" | ")
            acts.append((act.strip(), [condition.strip()] if condition else [], []))
        elif line and not line.startswith("#"):
            acts[-1][2].append(line)
    for act, common, lines in acts:
        folder = form.writer.CORPUS / act
        (folder / "coverage.jsonl").unlink(missing_ok=True)   # an act without records gets no file
        form.write(act, common, lines)
        problems += check_norms.check(folder, folder / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
