#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH decree on the purpose, criteria and conditions of state aid,
Službene novine FBiH 27/18 (Bosnian, Latin; state_aid_bylaws.py; MH-2252).

  python3 scripts/corpus/fbih_state_aid_norms.py

The norms are written by hand, after reading each article, in fbih_state_aid_norms.txt, one line per norm, in the format of
the RS decree's rs_state_aid_norms.txt (MH-2222; that script's docstring), whose addressees and value keys they share. What
differs: list items are letters ('9.1.a' is čl. 9 st. 1 tač. a, '11..a' čl. 11 tač. a); '10.p3' is the paragraph of čl. 10
printed '3)', which no 'st.' reaches, so its norm is cited 'čl. 10'; '#2' after a cite is the third line of the unit and
'#0-1' its first two lines joined (sub-items '1)', 'a.' and dashes have no citation form of their own). The script expands the
addressee codes and adds the articles of this decree the quote cites. It overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from rs_state_aid_norms import MODALITY, WHO as RS_WHO, cut  # noqa: E402

SLUG = "uredba-o-namjeni-kriterijima-i-uslovima-za-dodjelu-drzavne-pomoci-u-federaciji-bosne-i-hercegovine"
FOLDER = HERE.parents[1] / "corpus" / "fbih" / SLUG
ISSUE = "MH-2252"
NO_SUCH = {"čl. 130 st. 1 tač. f"}  # cited by čl. 131 st. 9; čl. 130 st. 1 ends with item e)
WHO = {**RS_WHO, "CAR": "air carrier (avioprijevoznik)"}
JOIN = r"(?:\s*(?P<{0}j>do|i|odnosno)\s*\(?(?P<{0}2>{1})\))?"
STAV = r"stav\w*\s*\(?(?P<p>\d+)\)?" + JOIN.format("p", r"\d+")
TACKA = r"(?:\s*(?:tačk\w*\b\s*)?\(?(?P<t>[a-z])\)?(?![a-zčćžšđ])(?<![\s(][iu])" + JOIN.format("t", "[a-z]") + ")?"
REFERENCE = re.compile(rf"(?:član\w*\s*(?P<a>\d+)\.?(?:\s*{STAV})?|(?<![.\w])(?<!\. )(?P<own>stav\w*)\s*\(?(?P<q>\d+)\)?"
                       + JOIN.format("q", r"\d+") + ")" + TACKA)


def span(first: str, join: str | None, last: str | None) -> list[str]:
    if not last:
        return [first]
    if join != "do":
        return [first, last]
    if first.isdigit():
        return [str(n) for n in range(int(first), int(last) + 1)]
    return [chr(n) for n in range(ord(first), ord(last) + 1)]


def refs_of(quote: str, article: str) -> list[str]:
    """The articles of this decree the quote cites; the Stabilisation and Association Agreement is left out."""
    found = []
    for m in REFERENCE.finditer(quote):
        if "Sporazuma" in quote[m.end():m.end() + 15]:
            continue
        base = f"čl. {m['a']}" if m["a"] else article
        first, join, last = (m["p"], m["pj"], m["p2"]) if m["a"] else (m["q"], m["qj"], m["q2"])
        places = [f"{base} st. {p}" for p in span(first, join, last)] if first else [base]
        if m["t"]:
            places = [f"{x} tač. {t}" for x in places for t in span(m["t"], m["tj"], m["t2"])]
        found += places
    return list(dict.fromkeys(found))


def unit_lines(paragraphs: list[str], st: str, tac: str, cite: str) -> list[str]:
    """The lines of the paragraph or item a cite names."""
    if st:
        label = f"{st[1:]})" if st.startswith("p") else f"({st})"
        units = [p for p in paragraphs if p.startswith(label)]
    else:
        units = paragraphs
    if len(units) != 1:
        raise SystemExit(f"{cite}: {len(units)} such paragraphs")
    lines = units[0].split("\n")
    if not tac:
        return lines
    at = [i for i, line in enumerate(lines) if line.startswith(f"{tac})")]
    if len(at) != 1:
        raise SystemExit(f"{cite}: {len(at)} such items")
    end = next((i for i in range(at[0] + 1, len(lines)) if re.match(r"[a-z]\)", lines[i])), len(lines))
    return lines[at[0]:end]


def number_of(text: str) -> int | float | str:
    return int(text) if re.fullmatch(r"-?\d+", text) else float(text) if re.fullmatch(r"-?\d+\.\d+", text) else text


def main() -> int:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for raw in open(HERE / "fbih_state_aid_norms.txt", encoding="utf8"):
        if not raw.strip() or raw.startswith("# "):
            continue
        f = [x.strip() for x in raw.rstrip("\n").split("|")] + [""] * 8
        flag = raw[0] if raw[0] in "*!" else ""
        cite, _, sub = f[0].lstrip("*!").partition("#")
        number, st, tac = (cite.split(".") + ["", ""])[:3]
        article = f"čl. {number}"
        lines = unit_lines(acts[article], st, tac, cite)
        named = "" if st.startswith("p") else st
        key = article + (f" st. {named}" if named else "") + (f" tač. {tac}" if tac else "")
        base = f"fbih/{SLUG}#cl-{number}" + (f"-{named}" if named else "") + (f"-t{tac}" if tac else "")
        if flag == "!":
            records.append({"provision": key, "status": "no_norm", "note": f"Read: {f[1]}", "issue": ISSUE})
            continue
        if f[1] not in MODALITY or not f[2] or not f[3] or any(f[8:]):
            raise SystemExit(f"{cite}: incomplete line, or one with too many fields")
        first, _, last = (sub or "0").partition("-")
        line = " ".join(lines[int(first):int(last or first) + 1])
        line = re.sub(r"^(?:\(\d+\)|\d+\)|[a-z]\)|[a-z]\.|[-–])\s*", "", line).rstrip(";,.: ")
        quote = cut(line, f[6], f[0])
        values = {}
        for pair in filter(None, (v.strip() for v in f[5].split(";"))):
            k, eq, v = pair.partition("=")
            if not eq:
                raise SystemExit(f"{cite}: value {pair!r}")
            values[k] = number_of(v)
        refs = [r for r in refs_of(quote, article) if r != key and r not in NO_SUCH]
        refs += [r for r in (x.strip() for x in f[7].split(";")) if r and r not in refs]
        refs = [r for r in refs if not any(x.startswith(r + " ") for x in refs)]  # 'čl. 89' beside 'čl. 89 st. 5'
        seen[base] = seen.get(base, 0) + 1
        norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": key, "modality": MODALITY[f[1]],
                      "addressee": WHO.get(f[2], f[2]), "action": f[3],
                      "conditions": [c.strip() for c in f[4].split(";") if c.strip()], "values": values, "refs": refs,
                      "quote": quote})
        if flag == "*":
            records.append({"provision": key, "status": "covered", "norms": [norms[-1]["id"]],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        with open(FOLDER / name, "w", encoding="utf8") as out:
            for row in rows:
                out.write(json.dumps(row, ensure_ascii=False) + "\n")
    print(f"{len(norms)} norms, {len(records)} coverage records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
