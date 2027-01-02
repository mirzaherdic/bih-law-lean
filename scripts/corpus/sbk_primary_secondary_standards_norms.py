#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Srednjobosanski kanton standards of primary (8/05) and secondary schools (15/02)
(sbk_school_standards.py; MH-3507).

  python3 scripts/corpus/sbk_primary_secondary_standards_norms.py

The norms are written by hand, after reading each chapter, in the .txt file next to this script, in the format of
bpk_primary_standards_norms.py (cite | modality | addressee | action | c: | v: | q: | r:), whose `row`, `quote` and `value` this script
uses. The txt names a paragraph by its position ('VI.3', čl. VI, third paragraph), also in r:. Where a chapter also prints numbers ('1.
Koncepcijsko-programske zadaće'), check_norms.py reads `st. N` as the printed number: such a paragraph is cited by it, and a paragraph
that a printed number hides stands on the chapter, each with a condition that gives the position (as in MH-3184). '@ primary' and '@ secondary' start an act; '= <cite> | note' records a provision as covered by all its norms; '<cite> | - | note'
writes a `no_norm` record. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import bpk_primary_standards_norms as base  # noqa: E402
import check_norms  # noqa: E402
import misdemeanour_bylaws_norms as writer  # noqa: E402

ISSUE = "MH-3507"
ACTS = {"primary": "canton-srednjobosanski/pravilnik-o-pedagoskim-mjerilima-za-osnovne-skole",
        "secondary": "canton-srednjobosanski/pedagoski-standardi-za-srednje-skole"}
WHO = {
    "primary": {
        "S": "school (primary; osnovna škola)", "SM": "school (music; osnovna glazbena škola)", "SS": "school (special; specijalna osnovna škola)",
        "ST": "these Standards (Pedagoška mjerila)", "MIN": "ministry (Ministarstvo prosvjete, znanosti, kulture i športa)",
        "DIR": "school (director; ravnatelj)", "AD": "school (assistant director; pomoćnik ravnatelja)", "SEC": "school (secretary; tajnik)",
        "T": "teacher (nastavnik)", "PED": "professional associate (pedagogue; pedagog)", "LIB": "professional associate (librarian; knjižničar)",
        "ADM": "school employee (administrative employee; administrativni djelatnik)", "FO": "founder (osnivač)", "PA": "parent (roditelj)"},
    "secondary": {
        "S": "school (secondary; srednja škola)", "SM": "school (music; srednja muzička škola)",
        "SS": "school (special; srednja škola za obrazovanje i odgoj lica s posebnim potrebama)", "H": "pupils' home (učenički dom)",
        "ST": "these Standards (Pedagoški standardi)", "MIN": "ministry (resorno ministarstvo)",
        "DIR": "school (director; direktor)", "AD": "school (assistant director; pomoćnik direktora)", "SEC": "school (secretary; sekretar)",
        "T": "teacher (nastavnik)", "PED": "professional associate (pedagogue-psychologist or pedagogue; pedagog - psiholog ili pedagog)",
        "LIB": "professional associate (librarian; bibliotekar)"},
}
SHORT = {
    "NEW": "applied in full when new school buildings are built or new schools verified, reached gradually in earlier ones (preambula, paragraph 3)",
    "TAB": "table of the regular primary school", "TABM": "table of the primary music school", "PASSIVE": "the text names no actor (passive)",
    "RANGE": "printed as one figure with two in brackets, which the table does not name: read as the standard number, the minimum and the maximum",
    "NORM": "the last column of the table is the sum of lessons, preparation and marking", "ZOS": "Zakon o osnovnoj školi", "ZSS": "Zakon o srednjoj školi",
}


def expand(text: str) -> str:
    return re.sub(r"\b(" + "|".join(SHORT) + r")\b", lambda m: SHORT[m[1]], text)


def listed(text: str) -> list[str]:
    return [expand(x.strip()) for x in text.split(";") if x.strip()]


def place(entries: dict, key: str) -> tuple[str, str, str, str]:
    """For a key by position: the cite, its coverage key, the condition that gives the position, and the provision's text."""
    chapter, _, rest = key.partition(".")
    position, _, item = rest.partition(".")
    paragraphs = entries[f"čl. {chapter}"]["paragraphs"]
    if not position:
        return key, writer.cite(key), "", "\n".join(paragraphs)
    text, note = paragraphs[int(position) - 1], ""
    numbers = [n for n in range(1, len(paragraphs) + 1) if check_norms.paragraph(paragraphs, str(n)) == text]
    printed = re.match(r"(\d+)\. ", text)
    if printed and int(printed[1]) in numbers:   # the key coverage.py gives the paragraph
        numbers = [int(printed[1])]
    if int(position) in numbers:
        cite, cover = key, writer.cite(key)
    elif numbers:
        cite = f"{chapter}.{numbers[0]}" + (f".{item}" if item else "")
        cover, note = writer.cite(cite), f"cited by the number the text prints; paragraph {position} of the chapter by position"
    elif item:
        sys.exit(f"{key}: an item of a paragraph that has no citation form")
    else:
        cite, cover = chapter, f"čl. {chapter} ¶{position}"
        note = f"paragraph {position} of the chapter by position, which has no citation form of its own"
    if item:
        text = check_norms.list_item(text, item) or sys.exit(f"{key}: no such item")
    return cite, cover, note, text


def quote(text: str, choice: str, where: str) -> str:
    if not choice:
        return re.sub(r"^(\d+\.|[a-z]\)) ", "", check_norms.norm_ws(text))
    lines = text.strip().split("\n")
    return " … ".join(lines[0] if c == "^" else base.row(lines, c, where) if c.startswith("=")
                      else writer.pick(check_norms.norm_ws(text), c.replace("¦", "|"), where) for c in choice.split(" … "))


def write(name: str, lines: list[str]) -> None:
    act = ACTS[name]
    folder = writer.CORPUS / act
    entries = {e["article"]: e for e in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
    norms, records, seen, made = [], [], {}, {}
    for line in lines:
        if line.startswith("= "):
            key, note = line[2:].split(" | ")
            records.append({"provision": place(entries, key)[1], "status": "covered", "norms": made[key], "note": "Read: " + note, "issue": ISSUE})
            continue
        key, mod, *rest = [x.strip() for x in line.split(" | ")]
        cite, cover, note, text = place(entries, key)
        if mod == "-":
            records.append({"provision": cover, "status": "no_norm", "note": "Read: " + rest[0], "issue": ISSUE})
            continue
        who, action, *rest = rest
        extra = dict(x.split(": ", 1) for x in rest)
        if len(extra) != len(rest) or set(extra) - set("cvqr"):
            sys.exit(f"wrong fields: {line}")
        seen[cite] = count = seen.get(cite, 0) + 1
        ident = f"{act}#{writer.ident(cite)}" + (f".{count}" if count > 1 else "")
        made.setdefault(key, []).append(ident)
        refs = [writer.cite(place(entries, f"{m[1]}.{m[2]}")[0]) if (m := re.fullmatch(r"čl\. ([IVX]+) st\. (\d+)", r)) else r
                for r in listed(extra.get("r", ""))]
        norms.append({
            "id": ident, "article": writer.cite(cite), "modality": writer.MODALITY[mod[0]], "addressee": WHO[name].get(who, who),
            "action": expand(action), "conditions": listed(extra.get("c", "")) + ([note] if note else []),
            "values": {k: base.value(v) for k, v in (x.split("=", 1) for x in extra.get("v", "").split(", ") if x)},
            "refs": list(dict.fromkeys(refs)), "quote": quote(text, extra.get("q", "^" if mod.endswith("*") else ""), f"{key}: {action[:40]}")})
        if mod.endswith("*"):
            records.append({"provision": cover, "status": "covered", "norms": [ident],
                            "note": "Read: the action names every item of the list.", "issue": ISSUE})
    for file, rows in (("norms", norms), ("coverage", records)):
        (folder / f"{file}.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in rows), encoding="utf-8")
    print(name, len(norms), "norms,", len(records), "records")


def main() -> int:
    acts, name = {}, ""
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            name = line[2:].strip()
            acts[name] = []
        elif line and not line.startswith("#"):
            acts[name].append(line)
    for name, lines in acts.items():
        write(name, lines)
    return 0


if __name__ == "__main__":
    sys.exit(main())
