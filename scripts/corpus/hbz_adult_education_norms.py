#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the five Kanton 10 rulebooks on adult education of 3/22 and 4/22: standards, records,
duration of programmes and the two on public documents (hbz_education_bylaws.py; MH-3526).

  python3 scripts/corpus/hbz_adult_education_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
hbz_school_standards_norms.py, whose writer this script uses with its own addressees and abbreviations. Of its own: in an article that
prints "(N)" the key is the printed number, also where the numbers do not start at (1) (3/22, public documents, čl. 11: (3) to (5)).
Run it again after a rebuild of the text. Python 3 standard library.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import hbz_school_standards_norms as form  # noqa: E402

INSTITUTION = "adult education institution (ustanova za obrazovanje odraslih"
form.ISSUE = "MH-3526"
form.WHO = {
    "RB": "this Rulebook", "MIN": "ministry (Ministarstvo znanosti, prosvjete, kulture i športa)",
    "PR": "adult education provider (organizator obrazovanja odraslih)", "PO": "adult education provider (established before the Rulebook; postojeći organizator)",
    "I": INSTITUTION + ")", "IP": INSTITUTION + "; public; javna)", "IV": INSTITUTION + "; private; privatna)",
    "DIR": INSTITUTION + "; director; ravnatelj)", "IH": INSTITUTION + "; professional head; stručni voditelj)",
    "IB": INSTITUTION + "; professional body set by its rules; stručno tijelo)", "IA": INSTITUTION + "; general act; opći akt)",
    "CE": "adult education centre (Centar za obrazovanje odraslih)", "LE": "legal person where practical teaching is held (pravno lice)",
    "AS": "andragogical staff member (andragoški zaposlenik)", "T": "teacher (nastavnik)", "L": "adult learner (polaznik)",
    "EX": "examination committee (ispitna komisija)", "PG": "adult education programme", "INS": "competent inspection (inspekcija za obrazovanje)",
    "AP": "any person", "REC": "register of an adult education institution (evidencija)", "DOC": "document of an adult education institution (andragoška dokumentacija)",
    "PD": "public document (javna isprava)", "F": "form of a public document (obrazac javne isprave)",
    "ISS": "school or institution (issuer of public documents; škola odnosno ustanova)",
}
form.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "LAW": "Zakon o obrazovanju odraslih 1/17",
    "R3": "the rulebook on the name, content and form of public documents 3/22 (pravilnik-o-nazivu-sadrzaju-i-obliku-javnih-isprava-iz-podrucja-obrazovanja-odraslih)",
    "R4": "the rulebook on the content and issue of public documents 4/22 (pravilnik-o-sadrzaju-i-postupku-izdavanja-javnih-isprava-u-obrazovanju-odraslih)",
    "STD": "the rulebook on standards for adult education providers 3/22 (pravilnik-o-standardima-i-normativima-za-organizatore-obrazovanja-odraslih)",
    "DUR": "the rulebook on the duration of programmes 3/22 (pravilnik-o-trajanju-izvodjenja-programa-za-obrazovanje-odraslih)",
}
by_position = form.locate


def locate(entry: dict, key: str) -> tuple[str, str, dict, str, list[str]]:
    article = form.writer.cite(key)
    if re.match(r"\(\d+\)", entry["paragraphs"][0]):
        return key, article, entry, article, []
    return by_position(entry, key)


form.locate = locate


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
