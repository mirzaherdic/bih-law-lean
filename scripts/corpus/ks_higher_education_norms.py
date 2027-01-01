#!/usr/bin/env python3
"""Writes norms.jsonl of the Kanton Sarajevo norms for higher education (41/26) and of the law on co-financing
state institutions of culture and education (17/24); MH-3174.

  python3 scripts/corpus/ks_higher_education_norms.py

The norms are written by hand in ks_higher_education_norms.txt, in the format of human_rights_treaties_norms.py, whose parser this
uses. Of its own: '¦' in a quote stands for the '|' between the cells of a table, and
'X >> Y' joins two pieces of a quote, Y after X (a row of a table and one line of it).
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import human_rights_treaties_norms as treaties  # noqa: E402

CANTON = HERE.parents[1] / "corpus" / "canton-sarajevo"
WHO = {
    "NS": "Norms and standards (Normativi i standardi)", "HEI": "higher education institution (visokoškolska ustanova)",
    "PUB": "higher education institution (public)", "MU": "member unit (članica)", "MC": "member unit (council; vijeće članice)",
    "HEAD": "member unit (head; rukovodilac članice)", "TA": "academic staff member (teacher; nastavnik)", "AS": "associate (saradnik)",
    "ACA": "academic staff member (akademsko osoblje)", "RES": "research staff member (naučno-istraživačko, odnosno umjetničko-istraživačko osoblje)",
    "NON": "non-teaching staff (nenastavno osoblje)", "STU": "student", "LIB": "library (biblioteka visokoškolske ustanove, odnosno članice)",
    "MIN": "ministry (Ministarstvo za nauku, visoko obrazovanje i mlade Kantona Sarajevo)",
    "INS": "institution (one of the seven institutions of čl. 2 st. (1))",
}


def addressee(text: str) -> str:
    """The codes, separated by ';' outside brackets, in full; 'HEI (rector; rektor)' keeps its bracket."""
    out = []
    for who in re.split(r";\s*(?![^(]*\))", text):
        code, bracket, rest = who.strip().partition(" (")
        out.append(f"higher education institution ({rest}" if code == "HEI" and bracket else WHO.get(who.strip(), who.strip()))
    return "; ".join(out)


def quote(entry: dict, key: str, choice: str) -> str:
    """The pieces of `choice`, each looked for after the one before it."""
    choice = choice.replace("¦", "|")
    if " >> " not in choice:
        return treaties.quote(entry, key, choice)
    text, out = treaties.provision(entry, key), []
    for piece in choice.split(" >> "):
        start, dots, end = piece.partition("...")
        i = text.find(start)
        j = text.find(end, i + len(start)) if dots else i
        if i < 0 or j < 0:
            sys.exit(f"{key}: no {piece!r}")
        stop = j + len(end if dots else start)
        out.append(text[i:stop])
        text = text[stop:]
    return " … ".join(out)


def main() -> int:
    slug, norms = "", {}
    for line in (HERE / "ks_higher_education_norms.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            slug, seen = line[2:].strip(), {}
            norms[slug] = []
            entries = {e["article"]: e for e in map(json.loads, (CANTON / slug / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
            for e in entries.values():
                e["paragraphs"] = [re.sub(r"^\(\d+\) ", "", p) for p in e["paragraphs"]]
        elif line and not line.startswith("#"):
            f = [x.strip() for x in line.split("|")]
            if len(f) > 8:
                sys.exit(f"too many fields: {line}")
            f += [""] * (8 - len(f))
            seen[f[0]] = seen.get(f[0], 0) + 1
            entry, choice = entries[treaties.cite(f[0].split(".")[0])], f[6]
            f[6] = "^"
            n = treaties.norm(slug, entry, f, seen[f[0]])
            n["id"] = n["id"].replace("state/", "canton-sarajevo/", 1)
            n["addressee"], n["quote"] = addressee(f[2]), quote(entry, f[0], choice)
            norms[slug].append(json.dumps(n, ensure_ascii=False))
    for slug, rows in norms.items():
        (CANTON / slug / "norms.jsonl").write_text("\n".join(rows) + "\n", encoding="utf-8")
        print(slug, len(rows), "norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
