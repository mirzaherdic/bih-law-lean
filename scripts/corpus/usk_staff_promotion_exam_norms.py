#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of three Unsko-sanski kanton rulebooks: promotion in preschools and primary schools
(18/25), promotion in secondary schools (6/26), professional exam (30/12) (usk_school_staff.py; MH-3565).

  python3 scripts/corpus/usk_staff_promotion_exam_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, with the lines and codes of
hbz_school_standards_norms.py. Of its own: 18/25 and 6/26 have nearly the same text, so '@ PROMOTION' holds both: '[[x||y]]' is x in
18/25 and y in 6/26, a line that starts with 'P> ' or 'S> ' is for 18/25 or 6/26 only. The line 'TABLE' stands for the table of points of
čl. 7: under '@ TABLE', '= N | name' is a category (the N-th line of the article, counted from 0), 'N | action | c: | v:' a row, and
'N+M | …' line M (a band of hours, a kind) under row N. Their quote is the whole line. Run it again after a rebuild of the text.
Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import hbz_school_standards_norms as hbz  # noqa: E402

CANTON = "canton-unsko-sanski/"
PRIMARY = CANTON + "pravilnik-o-ocjenjivanju-i-napredovanju-u-predskolskim-ustanovama-i-osnovnim-skolama"
SECONDARY = CANTON + "pravilnik-o-ocjenjivanju-i-napredovanju-u-srednjim-skolama"
plain = hbz.quote
STAFF = "educational staff member (odgojno-obrazovni radnik: "
hbz.ISSUE = "MH-3565"
WHO = {
    "RB": "this Rulebook", "MIN": "ministry (Ministarstvo obrazovanja, nauke, kulture i sporta USK)", "MR": "minister",
    "COM": "promotion commission (Komisija za procjenu uvjeta za napredovanje i sticanje stručnih zvanja)",
    "CP": "promotion commission (president; predsjednik Komisije)", "CMM": "member of the promotion commission (član Komisije)",
    "CC": "candidate for the promotion commission (chosen by public call; javni poziv)",
    "T": "teacher (nastavnik), professional associate (stručni saradnik) or associate (saradnik)",
    "TV": "teacher (nastavnik), professional associate or associate not employed in a school", "S": "school (secondary; srednja škola)",
    "DIR": "school (director; direktor)", "TC": "school (teachers' council; nastavničko vijeće)",
    "TR": "trainee (pripravnik)", "VO": "volunteer (pripravnik volonter)", "MEN": "mentor", "TH": "trainee in a pupils' residence (pripravnik u đačkom domu)",
    "TA": "trainee (professional associate or educator; stručni suradnik, odgajatelj)",
    "VA": "volunteer (professional associate or educator; stručni suradnik, odgajatelj)",
    "EXC": "examination committee (komisija za polaganje stručnog ispita)", "EXM": "examination committee member",
    "EXR": "examination committee (examiner; ispitivač)", "SEC": "secretary of the examination committees (sekretar ispitnih komisija)",
    "CA": "examination candidate (kandidat)", "PE": "professional examination (stručni ispit)", "INS": "institution employing the candidate (ustanova)",
    "ED": "examination candidate (educator; odgajatelj)", "PP": "examination candidate (pedagogue or psychologist; pedagog, psiholog)",
}
hbz.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "GENERAL": "general condition of promotion", "EXCEL": "condition of excellence (uvjet izvrsnosti), on top of the general ones",
    "TITLE": "for the duration of the title", "EXCOND": "condition of taking the professional examination", "ENCLOSE": "enclosed with the application on form 1 (not in the corpus text)",
    "ZOOO": "Zakon o osnovnom odgoju i obrazovanju", "ZSO": "Zakon o srednjem obrazovanju", "ZPOO": "Zakon o predškolskom odgoju i obrazovanju",
}


def quote(entry: dict, article: str, choice: str) -> str:
    if choice.startswith("@"):
        lines = entry["paragraphs"][0].split("\n")
        return " … ".join(check_norms.norm_ws(lines[int(n)]) for n in choice[1:].split("+"))
    return plain(entry, article, choice)


def table(lines: list[str]) -> list[str]:
    out, category = [], ""
    for line in lines:
        key, rest = line.split(" | ", 1)
        if key.startswith("= "):
            category = rest
            continue
        fields = rest.split(" | ")
        place = f"category '{category}'"
        if len(fields) > 1 and fields[1].startswith("c: "):
            fields[1] = f"c: {place}; {fields[1][3:]}"
        else:
            fields.insert(1, f"c: {place}")
        out.append(f"7 | d | points for promotion (bodovi) | {' | '.join(fields)} | q: @{key}")
    return out


def lead_in(act: str) -> None:
    """čl. 3 opens with an unnumbered line that the keys of the .txt file do not reach."""
    record = {"provision": "čl. 3 ¶1", "status": "no_norm", "note": "Read: only introduces the terms of st. 1 and 2.", "issue": hbz.ISSUE}
    with open(hbz.writer.CORPUS / act / "coverage.jsonl", "a", encoding="utf-8") as file:
        file.write(json.dumps(record, ensure_ascii=False) + "\n")


def main() -> int:
    hbz.quote = quote
    blocks: dict[str, list[str]] = {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            blocks[line[2:].strip()] = current = []
        elif line and not line.startswith("#"):
            current.append(line)
    rows = table(blocks.pop("TABLE"))
    shared = blocks.pop("PROMOTION")
    shared[shared.index("TABLE"):shared.index("TABLE") + 1] = rows
    for act, mark, side, kinds in ((PRIMARY, "P> ", 1, "educator, teacher, professional associate, associate)"),
                                   (SECONDARY, "S> ", 2, "teacher, professional associate, associate)")):
        hbz.WHO = WHO | {"E": STAFF + kinds}
        lines = [x.removeprefix(mark) for x in shared if x[:3] not in ("P> ", "S> ") or x.startswith(mark)]
        hbz.write(act, [], [re.sub(r"\[\[(.*?)\|\|(.*?)\]\]", lambda m: m[side], x) for x in lines])
        lead_in(act)
    hbz.WHO = WHO
    for head, lines in blocks.items():
        act, _, condition = head.partition(" | ")
        hbz.write(CANTON + act, [condition], lines)
    return 0


if __name__ == "__main__":
    sys.exit(main())
