#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the eight Zeničko-dobojski kanton rulebooks on school staff of zdk_school_standards.py (MH-3572):
disciplinary responsibility (3/20), professional examination (7/24), and, each for primary and for secondary schools, the choice of a director
(10/21), pedagogical supervision (20/24) and assessment and titles (20/24).

  python3 scripts/corpus/zdk_school_staff_norms.py

The norms are in the .txt file next to this script, in the format of tk_directors_boards_norms.py: twin acts share one block, whose '@' line and
text write '{primary|secondary}'; a block with no '{' in its '@' line is one act. Besides that format, '<cite> | + | note' writes a `covered`
record naming every norm on that provision; 'cite/label' puts the record on that list item. Python 3 standard library.
"""
import json
import re
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import tk_directors_boards_norms as tk  # noqa: E402

ISSUE = "MH-3572"
rulebooks = tk.rulebooks
tk.LAWS = ("Zakon o osnovnoj školi (ZDK, 3/18)", "Zakon o srednjoj školi (ZDK, 9/17)")
rulebooks.WHO = {
    "RB": "this Rulebook", "S": "school", "PS": "school (primary; osnovna škola)", "SS": "school (secondary; srednja škola)",
    "SH": "school (secondary; srednja škola) or pupils' residence (dom učenika)",
    "DIR": "school (director; direktor)", "ACT": "school (acting director; vršilac dužnosti direktora)",
    "AD": "school (assistant director; pomoćnik direktora)", "SEC": "school (secretary)", "SB": "school (school board; školski odbor)",
    "SBM": "school (school board member; član školskog odbora iz reda roditelja ili radnika)",
    "TC": "school (teachers' council; nastavničko vijeće)", "TCX": "school (teachers' council in extended composition; nastavničko vijeće u proširenom sastavu)",
    "PC": "school (parents' council; vijeće roditelja)", "E": "school employee (radnik škole)", "MIN": "ministry (Ministarstvo za obrazovanje, nauku, kulturu i sport ZDK)",
    "MR": "minister", "GOV": "government (Vlada Kantona)", "PI": "pedagogical institute (Pedagoški zavod)",
    "PID": "pedagogical institute (director; direktor Pedagoškog zavoda)",
    "PIA": "pedagogical institute (expert adviser or other person giving advisory and instructive help; stručni savjetnik / lice koje obavlja savjetodavno-instruktivni rad)",
    "DC": "disciplinary committee (Komisija za utvrđivanje povrede radnih obaveza)",
    "DCP": "disciplinary committee (president; predsjednik Komisije)", "DCM": "disciplinary committee member (član Komisije)",
    "CD": "candidate for appointment (school director; direktor škole)", "CDA": "candidate for appointment (school director or acting director; direktor ili vršilac dužnosti direktora)",
    "POL": "commission on political activity (Komisija koju imenuje Vlada Kantona)", "AC": "appeal commission (komisija školskog odbora po žalbi na ocjenu rada)",
    "MC": "commission of the ministry (komisija Ministarstva po žalbi na ocjenu rada)",
    "T": "teacher (nastavnik), professional associate (stručni saradnik) or associate (saradnik)",
    "TR": "teacher (nastavnik), professional associate (stručni saradnik), associate (saradnik) or educator (odgajatelj u domu učenika)",
    "K": "candidate for the professional examination (kandidat)", "M": "mentor", "EB": "examination board (stručna komisija za polaganje stručnog ispita)",
    "EBS": "examination board (secretary; sekretar)", "EI": "educational institution (odgojno-obrazovna ustanova: osnovna ili srednja škola, dom učenika)",
    "EX": "professional examination (stručni ispit)",
}
rulebooks.SHORT = {
    "PASSIVE": "the text names no actor (passive)",
    "ZOS": tk.LAWS[0], "ZSS": tk.LAWS[1], "LAB": "Zakon o radu (FBiH)",
    "OFFENCE": "a criminal offence for which the criminal codes of the Federation or of Bosnia and Herzegovina allow prison of three months or more",
    "LIGHT": "lighter breach of a work duty (lakša povreda radne obaveze)", "HEAVY": "serious breach of a work duty (teža povreda radne obaveze)",
    "HEAVYC": "serious breach of a work duty (teža povreda radne obaveze), besides those of the Labour Act, the collective agreement and the rulebook on work",
}


def split(text: str) -> tuple[str, list[tuple[str, str, str]]]:
    """The .txt file with every block written out for its acts, and its '+' records as (act, cite, note)."""
    lines, records, act = [], [], ""
    blocks = re.split(r"^(?=@ )", text, flags=re.M)[1:]
    for line in "".join(tk.twins(b) if "{" in b.split("\n")[0] else b for b in blocks).splitlines():
        if line.startswith("@ "):
            act = line[2:].strip()
        fields = line.split(" | ")
        if len(fields) > 2 and fields[1] == "+":
            records.append((act, fields[0], fields[2]))
        else:
            lines.append(line)
    return "\n".join(lines) + "\n", records


if __name__ == "__main__":
    text, extra = split(Path(__file__).with_suffix(".txt").read_text(encoding="utf-8"))
    for act in re.findall(r"^@ (\S+)", text, flags=re.M):   # the '+' records are appended below
        (rulebooks.writer.CORPUS / act / "coverage.jsonl").unlink(missing_ok=True)
    with tempfile.TemporaryDirectory() as folder:
        both = Path(folder) / "norms.txt"
        both.write_text(text, encoding="utf-8")
        code = rulebooks.main(both, ISSUE)
    for act, key, note in extra:
        folder = rulebooks.writer.CORPUS / act
        place, _, label = key.partition("/")
        article = rulebooks.writer.cite(place)
        norms = [json.loads(x) for x in (folder / "norms.jsonl").read_text(encoding="utf-8").splitlines()]
        named = [n["id"] for n in norms if n["article"] == article and (not label or n["action"].startswith(f"(item {label})"))]
        if not named:
            sys.exit(f"{act}: no norm for the record {key}")
        with (folder / "coverage.jsonl").open("a", encoding="utf-8") as file:
            file.write(json.dumps({"provision": article + (f" tač. {label}" if label else ""), "status": "covered", "norms": named, "note": note, "issue": ISSUE}, ensure_ascii=False) + "\n")
    sys.exit(code)
