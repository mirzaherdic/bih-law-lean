#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the six Kanton 10 bylaws on school standards, teachers' workload and class
size (hbz_school_standards.py; MH-3509).

  python3 scripts/corpus/hbz_school_standards_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script: '@ <act> | <condition>' starts
an act (the condition, if any, goes on every norm of it), then the lines of bpk_primary_standards_norms.py (cite | modality |
addressee | action | c: | v: | q: | r:; a modality with '*' also writes a `covered` record; '<cite> | - | note' a `no_norm` record).
Of its own: 'q: ALL' is the whole provision; '<cite> | + | note' writes a `covered` record naming every norm of that provision.
The tables of five articles are titled "1.", "2.", …, which check_norms.py reads as paragraph numbers: a paragraph whose position
'st. N' does not reach is cited on the article, with its position in a condition, and its record has the key coverage.py prints.
Run it again after a rebuild of the text. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import bpk_primary_standards_norms as bpk  # noqa: E402

writer = bpk.writer
ISSUE = "MH-3509"
WHO = {
    "DE": "this Decision (Odluka o pedagoškim standardima)", "RB": "this Rulebook",
    "S": "school (primary; osnovna škola)", "SS": "school (secondary; srednja škola)", "SV": "school (vocational; strukovna škola)",
    "SP": "school (special; posebna odgojno-obrazovna ustanova)", "SM": "school (music; osnovna glazbena škola)",
    "SB": "school (ballet, rhythmics and dance; osnovna škola za balet, ritmiku i ples)",
    "SA": "school (visual arts; osnovna škola za likovno i vizualno stvaralaštvo)",
    "MIN": "ministry (Ministarstvo znanosti, prosvjete, kulture i športa)", "MR": "minister",
    "CB": "canton (Županija; its budget)", "MB": "municipality (općina; its budget)",
    "DIR": "school (director; ravnatelj)", "AD": "school (assistant director; pomoćnik ravnatelja)",
    "HB": "school (head of a branch school; voditelj područne škole)", "SEC": "school (secretary; tajnik)",
    "HP": "school (head of practical teaching; voditelj praktične nastave)",
    "T": "teacher (učitelj)", "TN": "teacher (nastavnik)", "TC": "teacher (class teacher; razrednik)",
    "TG": "teacher (class teaching; učitelj razredne nastave)", "TP": "teacher (practical teaching; nastavnik praktične nastave)",
    "TI": "teacher (eMatica coordinator; koordinator eMatice)", "TT": "teacher (timetabler; satničar)",
    "TA": "teacher (učitelj) and professional associate (stručni suradnik)", "TR": "trainee (pripravnik)",
    "PA": "professional associate (stručni suradnik)", "PED": "professional associate (pedagogue, psychologist; pedagog-psiholog, pedagog, psiholog)",
    "PSY": "professional associate (pedagogue-psychologist, psychologist; pedagog-psiholog, psiholog)",
    "LIB": "professional associate (librarian; knjižničar)", "SW": "professional associate (social worker; socijalni radnik)",
    "SPE": "professional associate (speech therapist; logoped)", "DEF": "professional associate (special educator; defektolog)",
    "ED": "educator (pupils' residence; odgajatelj)", "EMP": "school employee (djelatnik škole)", "P": "pupil",
}
SHORT = {
    "R124": "as replaced by 1/24 (in force on adoption, 22. 11. 2023)", "PASSIVE": "the text names no actor (passive)",
    "RULE": "as a rule (u pravilu)", "ZOS": "Zakon o osnovnom školstvu", "ZSS": "Zakon o srednjem školstvu",
    "P521": "the rulebook on class size 5/21 (pravilnik-o-broju-ucenika-u-razrednom-odjelu-u-osnovnoj-skoli)",
    "D902": "the decision on pedagogical standards 9/02 (odluka-o-pedagoskim-standardima-osnovnog-skolstva)",
}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def quote(entry: dict, article: str, choice: str) -> str:
    return writer.quote(entry, article, "") if choice == "ALL" else bpk.quote(entry, article, choice)


def locate(entry: dict, key: str) -> tuple[str, str, dict, str, list[str]]:
    """The citation key, article and text of a provision, its key in coverage.py and a condition where it is cited on the article."""
    article, st = writer.cite(key), (key.split(".") + [""])[1]
    paragraphs = entry["paragraphs"]
    if not st or key.count(".") > 1 or any(p.startswith("(1)") for p in paragraphs):
        return key, article, entry, article, []
    reached = [n for n in range(1, len(paragraphs) + 1) if check_norms.paragraph_index(paragraphs, str(n)) == int(st) - 1]
    unit = f"{entry['article']} st. {reached[0]}" if reached else f"{entry['article']} ¶{st}"
    if int(st) in reached:
        return key, article, entry, unit, []
    return key.split(".")[0], entry["article"], {**entry, "paragraphs": [paragraphs[int(st) - 1]]}, unit, [f"paragraph {st} of the article, counted by position"]


def write(act: str, common: list[str], lines: list[str]) -> None:
    folder = writer.CORPUS / act
    entries = {e["article"]: e for e in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
    norms, records, seen, whole = [], [], {}, []
    for line in lines:
        key, mod, *rest = [x.strip() for x in line.split(" | ")]
        key, article, entry, unit, place = locate(entries[writer.cite(key).split(" st. ")[0].split(" tač. ")[0]], key)
        if mod == "-":
            records.append({"provision": unit, "status": "no_norm", "note": rest[0], "issue": ISSUE})
            continue
        if mod == "+":
            records.append({"provision": article, "status": "covered", "norms": [], "note": rest[0], "issue": ISSUE})
            whole.append(records[-1])
            continue
        who, action, *rest = rest
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr"):
            sys.exit(f"wrong fields: {line}")
        seen[key] = count = seen.get(key, 0) + 1
        ident = f"{act}#{writer.ident(key)}" + (f".{count}" if count > 1 else "")
        norms.append({
            "id": ident, "article": article, "modality": writer.MODALITY[mod[0]], "addressee": WHO.get(who, who), "action": expand(action),
            "conditions": listed(extra.get("c", "")) + place + common,
            "values": {k: bpk.value(v) for k, v in (x.split("=", 1) for x in re.split(r", (?=[a-z0-9_]+=)", extra.get("v", "")) if x)},
            "refs": listed(extra.get("r", "")),
            "quote": quote(entry, article, extra.get("q", "^" if mod.endswith("*") else ""))})
        if mod.endswith("*"):
            records.append({"provision": unit, "status": "covered", "norms": [ident],
                            "note": "Read: the action names every item of the list.", "issue": ISSUE})
    for record in whole:
        record["norms"] = [n["id"] for n in norms if n["article"] == record["provision"]]
    for file, rows in (("norms", norms), ("coverage", records)):
        if rows:
            (folder / f"{file}.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
    print(act, len(norms), "norms,", len(records), "records")


def main() -> int:
    acts = []
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            act, _, condition = line[2:].partition(" | ")
            acts.append((act.strip(), [condition.strip()] if condition else [], []))
        elif line and not line.startswith("#"):
            acts[-1][2].append(line)
    for act in acts:
        write(*act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
