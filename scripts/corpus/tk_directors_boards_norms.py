#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the six Tuzlanski kanton acts on school directors and school boards of tk_school_staff.py (MH-3561):
criteria for choosing a director (11/14), early dismissal of a director (2/21) and school boards (6/21), each for primary and for secondary schools.

  python3 scripts/corpus/tk_directors_boards_norms.py

The norms are in the .txt file next to this script, in the format of ks_higher_education_rulebooks_norms.py, whose writer it uses. Each act and its
twin share one block: in '@ …-{osnovne|srednje}-skole' and in every line '{a|b}' is a in the primary and b in the secondary act, and a line that
starts with '[P] ' or '[S] ' belongs to one of them. A line '+ …' gives the lines after it these
conditions, before their own. Besides the quotes of that format, '~б' is the list item of the provision printed 'б)', '~Б.а'
the item 'а)' under the line 'Б)', without the letter. Python 3 standard library.
"""
import json
import re
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402

LAWS = ("Zakon o osnovnom odgoju i obrazovanju (TK, 10/20)", "Zakon o srednjem obrazovanju i odgoju (TK, 10/20)")
rulebooks.WHO = {
    "CRIT": "these Criteria (kriteriji)", "RB": "this Rulebook", "DEC": "this Decree (uredba)",
    "SCH": "school", "DIR": "school (director; direktor)", "ACT": "school (acting director; vršilac dužnosti direktora)",
    "SEC": "school (secretary)", "SB": "school (school board; školski odbor)", "TSB": "school (temporary school board; privremeni školski odbor)",
    "SBP": "school (school board; president; predsjednik školskog odbora)", "SBC": "school (school board; person presiding; predsjedavajući školskog odbora)",
    "SBM": "school (school board member; član školskog odbora)", "MIN": "ministry (Ministarstvo obrazovanja i nauke TK)", "MR": "minister",
    "GOV": "government (Vlada Kantona)", "PI": "pedagogical institute (Pedagoški zavod TK)", "TC": "school (teachers' council; nastavničko vijeće)",
    "PC": "school (parents' council; vijeće roditelja)", "CD": "candidate for appointment (school director; direktor škole)",
    "CB": "candidate for appointment (school board member; član školskog odbora)",
    "PROP": "authorised proposer (ovlašteni predlagatelj)", "DED": "director dismissed early (razriješena osoba)",
    "KF": "selection committee (komisija; candidates for the founder and the local community)",
    "KE": "selection committee (komisija; candidates from the employees)", "KP": "selection committee (komisija; candidates from the parents)",
    "REC": "person keeping the minutes (osoba koja vodi zapisnik)", "UN": "trade union (trustee; sindikalni povjerenik)",
}
rulebooks.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "CONC": "the conditions of the list apply together", "FAPP": "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    "CONST": "Ustav Bosne i Hercegovine čl. IX st. 1", "LABOUR": "Zakon o radu (FBiH) čl. 94",
    "NEWD": "candidate who has not been a school director", "OLDD": "candidate who has been a school director",
    "A21": "as amended by 15/21", "I21": "inserted by 15/21", "A22": "as amended by 20/22", "A26": "as amended by 9/26", "I26": "inserted by 9/26",
    "B21": "as amended by 16/21", "B22": "as amended by 12/22", "N22": "inserted by 12/22", "R22": "as replaced by 12/22",
    "FOU": "candidate or member for the founder and the local community (ispred osnivača i lokalne zajednice)",
    "FLM": "candidate or member for the founder, the local community and the labour market (ispred osnivača, lokalne zajednice i tržišta rada)",
    "EMP": "candidate or member from the employees (iz reda uposlenika)", "PARM": "candidate or member from the parents (iz reda roditelja učenika)",
    "GYM": "grammar school, secondary art school or school for pupils with special educational needs",
    "TECH": "technical, vocational or mixed secondary school",
    "TRANS": "transitional: counted from the entry into force of the Decree (2021)",
}


def quote(entry: dict, article: str, choice: str) -> str:
    if not choice.startswith("~"):
        return plain(entry, article, choice)
    text, problem = rulebooks.check_norms.provision(entry["paragraphs"], rulebooks.check_norms.ARTICLE.fullmatch(article))
    if problem:
        sys.exit(f"{article}: {problem}")
    lines = text.split("\n")
    for label in choice[1:].split("."):
        at = next((i for i, x in enumerate(lines) if x.startswith(label + ")")), None)
        if at is None:
            sys.exit(f"{article}: no item {choice}")
        lines = lines[at:]
    return lines[0].split(")", 1)[1].strip()


def twins(text: str) -> str:
    """The blocks of the .txt file, each written out twice: for the primary and for the secondary act."""
    out = []
    for block in re.split(r"^(?=@ )", text, flags=re.M)[1:]:
        for n, mark in enumerate("PS"):
            always = ""
            for line in block.splitlines():
                if line.startswith(("[P] ", "[S] ")):
                    if line[1] != mark:
                        continue
                    line = line[4:]
                line = re.sub(r"\{([^{}|]*)\|([^{}|]*)\}", lambda m: m[n + 1], line)
                if line.startswith("+"):
                    always = line[1:].strip()
                    continue
                if always:
                    line = line.replace(" | c: ", f" | c: {always};", 1) if " | c: " in line else f"{line} | c: {always}"
                out.append(re.sub(r"\bLAW\b", LAWS[n], line))
    return "\n".join(out) + "\n"


plain = rulebooks.quote
rulebooks.quote = quote

if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as folder:
        both = Path(folder) / "norms.txt"
        both.write_text(twins(Path(__file__).with_suffix(".txt").read_text(encoding="utf-8")), encoding="utf-8")
        code = rulebooks.main(both, "MH-3561")
    for file in rulebooks.writer.CORPUS.glob("canton-tuzlanski/uredba-o-uvjetima-kriterijima-*-skolskog-odbora-za-*-skole/coverage.jsonl"):
        # the certified statement is an item with a numbered list of its own: its norm is on the paragraph, its record on the item
        records = [json.loads(line) for line in file.read_text(encoding="utf-8").splitlines()]
        for record in records:
            item = {"čl. 12 st. 9": "c", "čl. 12 st. 11": "a", "čl. 12 st. 13": "c"}.get(record["provision"])
            record["provision"] += f" tač. {item}" if item else ""
        file.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in records), encoding="utf-8")
    sys.exit(code)
