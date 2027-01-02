#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of seven Zapadnohercegovački kanton rulebooks on school staff workload, school registers and
textbooks (zzh_education_bylaws.py; MH-3503).

  python3 scripts/corpus/zzh_school_staff_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, with the lines and codes of
hbz_school_standards_norms.py. Of its own: 'q: ^...words' is the
provision from its start to the words; '@ <act> + <act>' starts a pair of rulebooks with mostly the same articles, for primary and for
secondary schools: a line opening with '1: ' or '2: ' belongs to the first or the second only, any other to both, and the addressees and
abbreviations below that have two forms take the one of the act. Run it again after a rebuild of the text. Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import hbz_school_standards_norms as hbz  # noqa: E402

whole = hbz.quote
CANTON = "canton-zapadnohercegovacki/"
MINISTRY = "Ministarstvo obrazovanja, znanosti, kulture i športa Županije Zapadnohercegovačke"
WHO = {
    "RB": "this Rulebook", "SX": "school (primary or secondary)", "MIN": f"ministry ({MINISTRY})", "MR": "minister",
    "DIR": "school (director; ravnatelj)", "AD": "school (assistant director; pomoćnik ravnatelja)",
    "DAD": "school (director; ravnatelj) or school (assistant director; pomoćnik ravnatelja)",
    "TT": "teacher (timetabler; satničar)", "TI": "teacher (eMatica coordinator; koordinator e-matice)",
    "TS": "teacher (shift leader; voditelj smjene)", "TB": "teacher (head of a branch school; voditelj područne škole)",
    "TC": "teacher (class teacher; razrednik)", "TG": "teacher (class teaching; učitelj razredne nastave)",
    "TE": "teacher (extended stay; učitelj u produženom boravku)", "TP": "teacher (subject teaching; učitelj predmetne nastave)",
    "TV": "teacher (vocational teacher; strukovni učitelj)", "AT": "teaching associate (suradnik u nastavi)",
    "TVA": "teacher (vocational teacher; strukovni učitelj) and teaching associate (suradnik u nastavi)",
    "TR": "teacher (special education and rehabilitation profile; stručnjak edukacijsko-rehabilitacijskog profila)",
    "TRP": "teacher or professional associate (special education and rehabilitation profile)",
    "TA": "teaching assistant (pomoćnik u nastavi)", "TN": "teacher (učitelj/nastavnik)",
    "PA": "professional associate (stručni suradnik)", "PED": "professional associate (pedagogue; pedagog)",
    "PSY": "professional associate (psychologist; psiholog)", "LIB": "professional associate (librarian; knjižničar)",
    "SW": "professional associate (social worker; socijalni radnik)",
    "SEC": "school (secretary; tajnik)", "ACC": "school employee (accountant; računovođa)",
    "CL": "school employee (cleaner; spremačica)", "JA": "school employee (caretaker; domar)",
    "NW": "school employee (night watchman; noćni čuvar)", "PO": "school employee (porter; portir)", "EMP": "school employee (zaposlenik škole)",
    "FS": "founder (osnivač) or school", "COM": "commission (povjerenstvo; appointed by the minister)",
    "KEEP": "ministry (person entering data in the Register; the text names none)", "REG": "Register (Registar škola)",
}
TWO = {
    "S": ("school (primary; osnovna škola)", "school (secondary; srednja škola)"),
    "T": ("teacher (učitelj)", "teacher (nastavnik)"),
    "DEF": ("professional associate (special educator or speech therapist; defektolog/logoped)", "professional associate (special educator; defektolog)"),
    "WK": ("teacher (učitelj) and professional associate (stručni suradnik)",
           "teacher (nastavnik), vocational teacher, teaching associate and professional associate"),
    "TALL": ("teacher (učitelj)", "teacher (nastavnik), vocational teacher (strukovni učitelj) and teaching associate (suradnik u nastavi)"),
}
SHORT = {
    "PASSIVE": "the text names no actor (passive)", "DUTY": "listed as a duty; the text has the present tense",
    "R1226": "as replaced by 12/26 (in force 2026-05-29)", "I1226": "inserted by 12/26 (in force 2026-05-29)",
    "ZOS": "Zakon o odgoju i obrazovanju u osnovnoj školi", "ZSS": "Zakon o odgoju i obrazovanju u srednjoj školi",
    "GR29": "grades 2 to 9 ('od drugog do devetog razreda'), where the subject is taught, no actor named (passive), ceiling ('najviše')",
    "GR14": "grades 1 to 3 or 1 to 4 of a secondary school, no actor named (passive)",
    "POS": "Pedagoški standard osnovnoškolskog sustava", "PSS": "Pedagoški standard srednjoškolskog sustava",
}
SHORT_TWO = {
    "KIND": ("primary", "secondary"),
    "WKR": ("teachers and professional associates", "teachers, professional associates, vocational teachers and teaching associates"),
    "SLAW": (SHORT["ZOS"], SHORT["ZSS"]),
    "ZCOM": (SHORT["ZOS"] + " čl. 15 st. (9) has a commission of three members", SHORT["ZSS"] + " čl. 21 st. (10) has a commission of three members"),
}


def quote(entry: dict, article: str, choice: str) -> str:
    """'^...words' is the provision from its first word to the words."""
    if choice.startswith("^..."):
        choice = " ".join(whole(entry, article, "ALL").split(" ")[:3]) + choice[1:]
    return whole(entry, article, choice)


def main() -> int:
    hbz.ISSUE, hbz.quote = "MH-3503", quote
    acts, pair = [], []
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            pair = [(CANTON + act.strip(), []) for act in line[2:].split(" + ")]
            acts += [(n, *act) for n, act in enumerate(pair)]
        elif line and not line.startswith("#"):
            only, _, rest = line.partition(": ")
            for n, (_, lines) in enumerate(pair):
                if only not in ("1", "2"):
                    lines.append(line)
                elif int(only) == n + 1:
                    lines.append(rest)
    for n, act, lines in acts:
        hbz.WHO = WHO | {code: forms[n] for code, forms in TWO.items()}
        hbz.SHORT = SHORT | {code: forms[n] for code, forms in SHORT_TWO.items()}
        hbz.write(act, [], lines)
    return 0


if __name__ == "__main__":
    sys.exit(main())
