#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of five Tuzlanski kanton acts: the laws on the recognition of foreign educational documents and on
pupils' and students' cooperatives, the decrees on the professional examination and on the assessment of non-teaching staff, and the
rulebook on the assessment of teachers and higher professional titles (tk_school_staff.py; MH-3559).

  python3 scripts/corpus/tk_school_staff_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
hbz_school_standards_norms.py, whose writer this script uses. Of its own: a quote 'q: =б) ' is that line without its label; a norm on a
provision an amending act wrote gets a last condition that names it (AMENDED: the provision and what is under it). Run it again after a
rebuild of the text. Python 3 standard library.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import hbz_school_standards_norms as form  # noqa: E402

CANTON = "canton-tuzlanski/"
STAFF = "teacher, professional associate or educator (nastavnik, stručni suradnik, odgajatelj)"
form.ISSUE = "MH-3559"
form.WHO = {
    "LAW": "this Law", "DEC": "this Decree (Uredba)", "RB": "this Rulebook", "AP": "any person",
    "MIN": "ministry (Ministarstvo obrazovanja i nauke TK)", "MINC": "ministry (Ministarstvo obrazovanja, nauke, kulture i sporta TK)", "MR": "minister",
    "GOV": "government (Vlada Kantona)", "PI": "pedagogical institute (Pedagoški zavod TK)", "PID": "pedagogical institute (director; direktor)",
    # recognition
    "RA": "competent recognition authority (nadležni organ: the Ministry or a higher education institution, čl. 4)",
    "HEI": "higher education institution (visokoškolska ustanova)", "HER": "higher education institution (rector or director)",
    "HES": "higher education institution (senate; senat)", "HEP": "higher education institution (public)",
    "REQ": "applicant for recognition (podnosilac zahtjeva)", "REH": "holder of a foreign educational document (nosilac isprave)",
    "NC": "professional commission for nostrification and equivalence (stručna komisija)",
    "AC": "second-instance authority (Komisija za drugostepeno upravno rješavanje Vlade TK)",
    # cooperatives
    "CO": "cooperative (zadruga)", "CM": "cooperative member (zadrugar)", "CF": "founders of a cooperative (osnivači)",
    "CA": "cooperative (assembly; Skupština)", "CB": "cooperative (governing board; Upravni odbor)", "CS": "cooperative (supervisory board; Nadzorni odbor)",
    "CSM": "cooperative (member of the supervisory board; član Nadzornog odbora)", "CD": "cooperative (director; direktor)",
    "CR": "cooperative (responsible person; odgovorno lice)", "CE": "cooperative employee (zaposleno lice u zadruzi)",
    "EM": "employer (poslodavac)", "ER": "employer (responsible person; odgovorno lice)", "UN": "Union of cooperatives (Savez učeničkih i studentskih zadruga TK)",
    # professional examination
    "INS": "institution (odgojno-obrazovna ustanova)", "IND": "institution (director; direktor)",
    "INB": "institution (competent professional body; nadležni stručni organ)", "INT": "institution (teachers' council or other professional body)",
    "ME": "mentor (mentor)", "CN": "candidate for the professional examination (kandidat)", "CNP": "candidate (preschool education)",
    "CNT": "candidate (subject or class teaching)", "CNA": "candidate (professional associate: pedagogue, pedagogue-psychologist)",
    "CNE": "candidate (educator in a boarding school or pupils' residence)", "CNV": "candidate (practical teaching)",
    "EC": "examination committee (komisija za polaganje stručnog ispita)", "ECP": "examination committee (president; predsjednik komisije)",
    "PE": "professional examination (stručni ispit)", "BK": "record book (Knjiga evidencije)", "OE": "other employees of institutions (ostali uposlenici)",
    # assessment
    "NT": "non-teaching staff member (vannastavno osoblje; radnik)", "DIR": "institution (director; direktor)",
    "SB": "school (school board; školski odbor)", "ST": STAFF,
    "APM": STAFF + " (candidate for the title of mentor)", "APS": STAFF + " (candidate for the title of adviser; savjetnik)",
}
form.SHORT = {
    "PASSIVE": "the text names no actor (passive)",
    "A1021": "as replaced by 10/21 (published 17 June 2021)", "ZUP": "Zakon o upravnom postupku",
    "OLDLAW": "the law meant was in force in 2010 (secondary law 6/04, primary law 6/04, preschool law 12/09); the school laws have since been replaced",
    "OLDPED": "depends on the curriculum and Pedagogical standards now in force, not those of 2010",
}
AMENDED = {
    "zakon-o-priznavanju": {
        "4.1": "as amended by 8/18 (published 10 May 2018)", "5": "as replaced by 16/24 (published 4 December 2024)",
        "11.1": "as amended by 8/18 (published 10 May 2018)", "11.3": "as replaced by 8/18 (published 10 May 2018)",
        "16": "as replaced by 8/18 (published 10 May 2018)"},
    "uredba-o-polaganju": {
        "3": "as replaced by 10/21 (published 17 June 2021)", "5.1": "as replaced by 1/24 (published 16 January 2024)",
        "5.2": "as replaced by 1/24 (published 16 January 2024)", "5.4": "as replaced by 1/24 (published 16 January 2024)",
        "5.5": "inserted by 1/24 (published 16 January 2024)", "6.3": "inserted by 12/24 (published 29 August 2024)",
        "6.5": "inserted by 1/24 (published 16 January 2024), renumbered by 12/24", "9.5": "as replaced by 10/21 (published 17 June 2021)",
        "10.1": "as amended by 10/21 (published 17 June 2021)", "14": "as replaced by 10/21 (published 17 June 2021)",
        "22.4": "as amended by 1/24 (published 16 January 2024)", "25.4": "inserted by 10/20 (published 25 June 2020)",
        "25.5": "inserted by 10/20 (published 25 June 2020)", "35.4": "as replaced by 10/21 (published 17 June 2021)",
        "36": "as replaced by 10/21 (published 17 June 2021)", "37.2": "inserted by 10/21 (published 17 June 2021)",
        "39": "as replaced by 10/21 (published 17 June 2021)"},
    "uredba-o-pravilima": {"2": "as replaced by 1/23 (published 18 January 2023)"},
}
plain = form.quote


def quote(entry: dict, article: str, choice: str) -> str:
    text = plain(entry, article, choice)
    return re.sub(r"^(\d+\.|[a-zčćđšžа-я]\)|\d+\)|-)\s*", "", text) if choice.startswith("=") else text


form.quote = quote


def amended(act: str, line: str) -> str:
    """The line with the condition that names the amending act, if its provision has one."""
    fields = line.split(" | ")
    rows = next((r for a, r in AMENDED.items() if act.startswith(CANTON + a)), {})
    text = next((t for at, t in rows.items() if fields[0] == at or fields[0].startswith(at + ".")), "")
    if not text or fields[1].strip() in "-+":
        return line
    for i, f in enumerate(fields):
        if f.startswith("c: "):
            fields[i] = f.rstrip() + "; " + text
            return " | ".join(fields)
    return line + " | c: " + text


def main() -> int:
    acts, problems = [], []
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            acts.append((CANTON + line[2:].strip(), []))
        elif line and not line.startswith("#"):
            acts[-1][1].append(amended(acts[-1][0], line))
    for act, lines in acts:
        folder = form.writer.CORPUS / act
        (folder / "coverage.jsonl").unlink(missing_ok=True)   # an act without records gets no file
        form.write(act, [], lines)
        problems += check_norms.check(folder, folder / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
