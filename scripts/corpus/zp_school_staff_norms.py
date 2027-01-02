#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the six Županija Posavska rulebooks on school staff (zp_school_staff.py; MH-3557).

  python3 scripts/corpus/zp_school_staff_norms.py

The norms are written by hand, after reading each article, in two .txt files next to this script (…_norms.txt and, for the two
rulebooks on qualifications, zp_school_staff_qualifications_norms.txt), with the lines and codes of hbz_school_standards_norms.py.
Of its own: a quote piece 'N. ...words' is point N from its number to the words; and the lists of subjects: '<cite> | LIST | modality |
addressee | 'to teach' or 'to work as' | conditions' gives one norm per numbered point of the provision, '= …' under it the English names of the
points in order (divided by ' / '; 'PA:' and 'TAS:' name the addressee and a post), '+ N | conditions' or '+ N-M | …' conditions of points.
The quote is the whole point and the action names every qualification as printed. A point whose qualifications are given by module, or whose
subject is printed with a dash (čl. 7 of the secondary school rulebook), is divided there. Run it again after a rebuild of the text. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import hbz_school_standards_norms as hbz  # noqa: E402

CANTON = "canton-posavski/"
plain = hbz.quote
MINISTRY = "Ministarstvo prosvjete, znanosti, kulture i sporta Županije Posavske"
hbz.ISSUE = "MH-3557"
hbz.WHO = {
    "RB": "this Rulebook", "MIN": f"ministry ({MINISTRY})", "MR": "minister", "S": "school (primary or secondary)",
    "SX": "school (primary or secondary)", "SS": "school (secondary; srednja škola)", "DIR": "school (director; ravnatelj)",
    "SB": "school (school board; Školski odbor)", "TCO": "school (teachers' council; Učiteljsko / Nastavničko vijeće)",
    "TCS": "school (teachers' council; Nastavničko vijeće)",
    "T": "teacher (učitelj)", "TN": "teacher (nastavnik)", "TU": "teacher (učitelj) or professional associate (stručni suradnik)",
    "TA": "teacher (nastavnik) or professional associate (stručni suradnik)", "PA": "professional associate (stručni suradnik)",
    "TAA": "teacher (učitelj, nastavnik, profesor) or professional associate (stručni suradnik)",
    "TAS2": "teaching associate (suradnik u nastavi)", "TM": "teacher or professional associate with the title mentor or adviser (mentor, savjetnik)",
    "COM": "assessment commission (Povjerenstvo za praćenje i ocjenjivanje rada)", "CM": "member of the assessment commission (Povjerenstvo)",
    "CT": "candidate for appointment (teacher; nastavnik)", "CV": "candidate for appointment (vocational teacher; stručni učitelj)",
    "CA": "candidate for appointment (teaching associate; suradnik u nastavi)",
    "TR": "trainee (pripravnik)", "TV": "trainee volunteer (pripravnik volonter)", "MEN": "mentor", "TX": "trainee (traineeship outside BiH recognised)",
    "INT": "educational institution (odgojno-obrazovna ustanova) or trainee (pripravnik)",
    "INS": "educational institution (odgojno-obrazovna ustanova)", "IND": "educational institution (director; ravnatelj)",
    "TCE": "educational institution (educators' or teachers' council; odgojiteljsko, učiteljsko ili nastavničko vijeće)",
    "TRC": "traineeship commission (povjerenstvo za stažiranje)", "EXC": "examination board (ispitno povjerenstvo)",
    "EXM": "examiner in methods (ispitivač metodike)", "PE": "professional examination (stručni ispit)",
    "AR": "applicant for recognition of the traineeship (stranka)",
    "PX": "person with a non-teaching study who passed a professional examination outside education",
    "ZAV": "pedagogical institute (Zavod za školstvo)", "ADV": "pedagogical institute (adviser; prosvjetni savjetnik)",
    "SPO": "specially authorised person (posebno ovlaštena osoba)", "SUP": "pedagogical supervision (stručno-pedagoški nadzor)",
    "SCO": "supervision commission (komisija od tri člana)", "HPR": "head of the school practicum (voditelj školskog praktikuma)",
}
hbz.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "ZOS": "Zakon o osnovnom školstvu", "ZSS": "Zakon o srednjem školstvu",
    "A424": "as amended by 4/24 (in force on adoption, 2024-03-06)", "R206": "as replaced by 2/06 (in force on the eighth day after adoption on 2006-03-03)",
    "I616": "inserted by 6/16 (in force on adoption, 2016-07-14)", "I323": "inserted by 3/23 (in force on adoption, 2023-03-08)",
    "R210": "as replaced by 2/10", "R1026": "as replaced by 10/26 (in force on adoption, 2026-08-31)",
    "PRILOG": "the List is not in the corpus text, its indicators and points were not read", "NOFORMS": "the forms are not in the corpus text",
    "RD": "one of the 'prava i obveze' (rights and duties) of the title", "AFTER": "after the trainee is employed",
    "EXCOND": "condition of taking the professional examination", "REG": "with the registration for the examination",
    "NORM": "theoretical and practical teaching", "TABLE": "table of st. 2, by the groups of teachers of čl. 4 st. 1; as a rule (u pravilu, st. 1)",
    "LEAD": "the lead-in asks for a completed university qualification (VII/1) or second cycle with the pedagogical, psychological and methodical subjects passed",
    "LOWER": "at least one qualification of the point is below the level the lead-in asks for",
}
POSTS = {"PA": "professional associate (", "TAS": "teaching assistant (asistent u nastavi"}
DASHED = ("Kemija prehrane", "Industrijska proizvodnja lijekova", "Prirodna ljekovita sredstva", "Instrumentalne metode")
GROUP = re.compile(r"Moduli?: |Kirurgija \(svi|Interne bolesti \(svi")


def points(text: str) -> list[tuple[int, str, str, list[str]]]:
    """(number, subject, modules, lines) of each point of the list, a divided point once per part."""
    found = []
    for line in text.split("\n")[1:]:
        number = re.match(r"(\d+)\. ", line)
        if number and int(number[1]) == (found[-1][0] + 1 if found else 1):
            found.append([int(number[1]), line[number.end():], "", [line]])
        elif line.removeprefix("- ") in DASHED:
            found.append([found[-1][0] + 1, line[2:], "", [line]])
        elif not found:
            sys.exit(f"before the first point: {line}")
        elif GROUP.match(line) and len(found[-1][3]) > 1:       # a further group of modules
            found.append([found[-1][0], found[-1][1], line, [line]])
        elif GROUP.match(line):
            found[-1][2] = line
            found[-1][3].append(line)
        else:
            found[-1][3].append(line)
    return [tuple(f) for f in found]


def quote(entry: dict, article: str, choice: str) -> str:
    if choice.startswith("@"):
        text = provision(entry, article)
        return " ".join(points(text)[int(choice[1:])][3])
    if m := re.match(r"(\d+)\. \.\.\.", choice):        # point N from its number
        line = next(x for x in provision(entry, article).split("\n") if x.startswith(f"{m[1]}. "))
        end = line.find(choice[m.end():]) + len(choice[m.end():])
        if end < len(choice[m.end():]):
            sys.exit(f"{article}: not in point {m[1]}: {choice}")
        return check_norms.norm_ws(line[:end])
    return plain(entry, article, choice)


def provision(entry: dict, article: str) -> str:
    return check_norms.provision(entry["paragraphs"], check_norms.ARTICLE.fullmatch(article))[0]


def expand_list(entries: dict, line: str, names: list[str], extra: dict[int, str]) -> list[str]:
    key, _, mod, who, verb, conditions = line.split(" | ")
    article = hbz.writer.cite(key)
    found = points(provision(entries[article.split(" st. ")[0]], article))
    if [n for n, *_ in found] != sorted(n for n, *_ in found) or found[-1][0] != len(names):
        sys.exit(f"{article}: {found[-1][0]} points, {len(names)} names")
    if set(extra) - {n for n, *_ in found}:
        sys.exit(f"{article}: conditions for points it does not have")
    out = []
    for i, (number, subject, modules, lines) in enumerate(found):
        name, addressee, goal = names[number - 1].strip(), who, verb
        kind, _, post = name.rpartition(":") if name.startswith(("PA:", "TAS:")) else ("", "", name)
        title = re.sub(r"^Stručni suradnik (- )?", "", subject).strip(" .,")
        if kind:
            addressee, goal = POSTS[kind] + (f"{post}; {title})" if kind == "PA" else ")"), "to work as"
        held = [re.sub(r"^- ", "", x).strip(" ,;") for x in lines[1 if not modules or lines[0] != modules else 0:] if x != modules]
        listed = "; ".join(held)
        where = f"{goal} {post} ({title})"
        if not held:
            action = f"{where}: no qualification is listed"
        elif mod == "o":
            action = f"must have one of these qualifications {where}: {listed}"
        else:
            action = f"may be elected {where} with one of these qualifications: {listed}"
        place = [f"point {number} of the list", conditions] + ([re.sub(";", ",", modules)] if modules else []) + ([extra[number]] if number in extra else [])
        out.append(f"{key} | {mod if held else 'd'} | {addressee} | {action} | c: {'; '.join(place)} | q: @{i}")
    out.append(f"{key} | + | Read: the norms name every point of the list and every qualification in it.")
    return out


def main() -> int:
    hbz.quote = quote
    for file in ("zp_school_staff_norms.txt", "zp_school_staff_qualifications_norms.txt"):
        acts = []
        for line in (HERE / file).read_text(encoding="utf-8").splitlines():
            if line.startswith("@ "):
                acts.append((CANTON + line[2:].strip(), []))
            elif line and not line.startswith("#"):
                acts[-1][1].append(line)
        for act, lines in acts:
            rows = (hbz.writer.CORPUS / act / "articles.jsonl").read_text(encoding="utf-8").splitlines()
            entries, out = {e["article"]: e for e in map(json.loads, rows)}, []
            while lines:
                line = lines.pop(0)
                if " | LIST | " not in line:
                    out.append(line)
                    continue
                names, extra = lines.pop(0)[2:].split(" / "), {}
                while lines and lines[0].startswith("+ "):
                    span, text = lines.pop(0)[2:].split(" | ")
                    first, _, last = span.partition("-")
                    for n in range(int(first), int(last or first) + 1):
                        extra[n] = text
                out += expand_list(entries, line, names, extra)
            hbz.write(act, [], out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
