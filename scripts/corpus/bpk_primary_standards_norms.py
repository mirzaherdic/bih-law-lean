#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Bosansko-podrinjski kanton pedagogical standards for primary education
(10/23 with its amendments, bpk_standards.py; MH-3182).

  python3 scripts/corpus/bpk_primary_standards_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
ks_higher_education_rulebooks_norms.py (cite | modality | addressee | action | c: | v: | q: | r:). Of its own: '¦' in a quote stands
for the '|' between the cells of a table; a quote piece '=words' is the whole line that starts with the words, '=words#2' the second
such line; '<cite> | - | note' writes a `no_norm` record; the key 'A' is the annex, 'Prilog 1' (MH-3185), cited as a whole; decimal values become numbers. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ISSUE = "MH-3182"
ANNEX = "Prilog 1"
ACT = "canton-bosansko-podrinjski/pedagoski-standardi-i-normativi-za-osnovni-odgoj-i-obrazovanje"
WHO = {
    "ST": "these Standards (Pedagoški standardi i normativi)", "S": "school (primary; osnovna škola)",
    "SM": "school (music; osnovna muzička škola)", "SA": "school (music, ballet or art; muzička, baletska ili umjetnička škola)",
    "SS": "school (special; specijalna osnovna škola)", "SX": "school with special status (škola sa posebnim statusom)",
    "MIN": "ministry (Ministarstvo za obrazovanje, mlade, nauku, kulturu i sport BPK)", "GOV": "government (Vlada Kantona)",
    "FO": "founder (osnivač)", "DIR": "school (director; direktor)", "AD": "school (assistant director; pomoćnik direktora)",
    "SEC": "school (secretary)", "ADM": "school employee (administrative, financial and accounting employee; administrativno-finansijski uposlenik)",
    "T": "teacher (nastavnik)", "TC": "teacher (class teacher; razrednik)", "TE": "teacher (extended stay leader; voditelj u produženom boravku)",
    "PED": "professional associate (pedagogue; pedagog)", "PSY": "professional associate (psychologist; psiholog)",
    "LIB": "professional associate (librarian; bibliotekar)", "SW": "professional associate (social worker; socijalni radnik)",
    "DEF": "professional associate (special educator and rehabilitator; defektolog)",
    "AC": "teaching assistant (asistent u odjeljenju djece sa posebnim potrebama)", "AT": "teaching assistant (asistent u nastavi)",
    "IT": "professional associate (teaching technology operator and EMIS officer; rukovalac nastavnom tehnikom i EMIS odgovorna osoba)",
    "EMP": "school employee (radnik škole)", "P": "pupil", "AP": "any person",
}
SHORT = {
    "R724": "as replaced by 7/24 (in force on adoption, 23. 7. 2024)", "R725": "as replaced by 7/25 (in force on adoption, 13. 6. 2025)",
    "A1025": "as amended by 10/25 (in force on adoption, 10. 10. 2025)", "R1325": "as replaced by 13/25 (in force on adoption, 16. 12. 2025)",
    "C1325": "as amended by 10/25 (in force on adoption, 10. 10. 2025) and corrected in 13/25 (Ispravka of 3. 12. 2025)",
    "R926": "as replaced by 9/26 (in force on adoption, 13. 7. 2026)", "I926": "inserted by 9/26 (in force on adoption, 13. 7. 2026)",
    "PASSIVE": "the text names no actor (passive)", "ZOO": "Zakon o osnovnom odgoju i obrazovanju (BPK)",
    "DIFF": "'poteškoće u razvoju i druge poteškoće koje utiču na rast i razvoj'",
}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def value(text: str):
    return float(text) if re.fullmatch(r"\d+\.\d+", text) else writer.value(text)


def row(lines: list[str], choice: str, where: str) -> str:
    words, _, n = choice[1:].replace("¦", "|").partition("#")
    found = [x for x in lines if x.startswith(words)]
    if len(found) < int(n or 1) or (len(found) > 1 and not n):
        sys.exit(f"{where}: {len(found)} lines start with {words!r}")
    return found[int(n or 1) - 1]


def quote(entry: dict, article: str, choice: str) -> str:
    if article == ANNEX:
        text, problem = "\n".join(entry["paragraphs"]), None
    else:
        text, problem = check_norms.provision(entry["paragraphs"], check_norms.ARTICLE.fullmatch(article))
    if problem:
        sys.exit(f"{article}: {problem}")
    lines = text.strip().split("\n")
    first = re.sub(r"^(\(\d+\)|[a-z]\)|\d+\)) ", "", lines[0])
    if not choice:
        return writer.quote(entry, article, "")
    return " … ".join(first if c == "^" else row(lines, c, article) if c.startswith("=") else writer.pick(check_norms.norm_ws(text), c.replace("¦", "|"), article)
                      for c in choice.split(" … "))


def main() -> int:
    folder = writer.CORPUS / ACT
    entries = {e["article"]: e for e in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
    norms, records, seen = [], [], {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        key, mod, *rest = [x.strip() for x in line.split(" | ")]
        article = ANNEX if key == "A" else writer.cite(key)
        if mod == "-":
            records.append({"provision": article, "status": "no_norm", "note": rest[0], "issue": ISSUE})
            continue
        who, action, *rest = rest
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr"):
            sys.exit(f"wrong fields: {line}")
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{ACT}#{'prilog-1' if key == 'A' else writer.ident(key)}" + (f".{count}" if count > 1 else "")
        norms.append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO.get(who, who), "action": expand(action),
            "conditions": listed(extra.get("c", "")),
            "values": {k: value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z0-9_]+=)", extra.get("v", "")) if x)},
            "refs": listed(extra.get("r", "")),
            "quote": quote(entries[article.split(" st. ")[0].split(" tač. ")[0]], article, extra.get("q", "^" if mod.endswith("*") else ""))})
        if mod.endswith("*"):
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": "Read: the action names every item of the list.", "issue": ISSUE})
    for file, rows in (("norms", norms), ("coverage", records)):
        (folder / f"{file}.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
    print(len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
