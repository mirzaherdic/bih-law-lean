#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Convention on the Rights of Persons with Disabilities, its Optional Protocol and
the European Convention for the Prevention of Torture (MH-2939).

  python3 scripts/corpus/disability_torture_prevention_norms.py

The norms are written by hand, after reading each article, in disability_torture_prevention_norms.txt: '@ <slug>' starts an act, then
one line per norm: cite | modality | addressee | action | conditions | values | quote | refs (trailing fields may be left out;
conditions and refs are separated by ';', values by ', '). `cite` is '14.1.a' (čl. 14 st. 1 tač. a), '3.a' (čl. 3 tač. a) or
'Dodatak.2' (the appendix, cited whole; its second paragraph). The quote: empty, the whole provision without its number;
'^', its first line without the items; '@2', its third line (a list without tač. form); '#2' or '#1-2', its sentences;
'a...b', from the words a to the words b. Run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
STATE = HERE.parents[1] / "corpus" / "state"
ISSUE = "MH-2939"
MODALITY = {"o": "obligation", "x": "prohibition", "p": "permission", "d": "definition", "c": "competence"}
WHO = {
    "SP": "state party (država članica)", "PWD": "person with disabilities (osoba s invaliditetom)",
    "CWD": "child with disabilities (dijete s invaliditetom)", "SGU": "Secretary-General of the United Nations",
    "SGC": "Secretary General of the Council of Europe", "COM": "Committee of Ministers (Komitet ministara)",
    "CRD": "Committee on the Rights of Persons with Disabilities (Komitet)",
    "MCR": "members of the Committee on the Rights of Persons with Disabilities",
    "SPA": "specialised agencies (specijalizirane agencije)",
    "RIO": "regional integration organisation (organizacija regionalne integracije)",
    "CPT": "European Committee for the Prevention of Torture (Komitet)",
    "MCP": "members of the European Committee for the Prevention of Torture",
    "EXP": "experts assisting the European Committee for the Prevention of Torture (eksperti)",
}
# Units that were read and state nothing of their own.
RECORDS = {
    "konvencija-o-pravima-osoba-s-invaliditetom": [
        ("čl. 2 st. 1", "Read: only the lead-in 'Za potrebe ove Konvencije:'; the definitions follow in st. 2 to 6."),
    ],
}
SENTENCE = re.compile(r"(?<=[.])\s+(?=[A-ZČĆĐŠŽ])")


def cite(text: str) -> str:
    """'14.1.a' as 'čl. 14 st. 1 tač. a'; every point of the appendix is 'Dodatak'."""
    art, *rest = text.split(".")
    if art == "Dodatak":
        return art
    return f"čl. {art}" + "".join(f" st. {r}" if r.isdigit() else f" tač. {r}" for r in rest)


def ref(text: str) -> str:
    return cite(text) if text[0].isdigit() else text


def provision(entry: dict, key: str) -> str:
    """The text of the provision `key` names, without its number or letter."""
    _, *rest = key.split(".")
    paragraphs = entry["paragraphs"]
    if rest and rest[0].isdigit():
        paragraph = paragraphs[int(rest[0]) - 1]
        printed = re.match(r"(\d+)\.? ", paragraph)
        if printed and printed[1] != rest[0]:
            sys.exit(f"{key}: the paragraph in that place is printed {printed[1]}")
    elif len(paragraphs) == 1:
        paragraph = paragraphs[0]
    else:
        sys.exit(f"{key}: cite the paragraph")
    if rest and not rest[-1].isdigit():
        lines = [x for x in paragraph.split("\n") if re.match(rf"\(?{rest[-1]}\) ", x)]
        if len(lines) != 1:
            sys.exit(f"{key}: item not found once")
        return re.sub(r"^\(?[a-z]\) ", "", lines[0])
    return re.sub(r"^\d+\.? ", "", paragraph)


def quote(text: str, choice: str, key: str) -> str:
    if not choice:
        if "\n" in text and not key.startswith("Dodatak"):
            sys.exit(f"{key}: a list needs a choice of quote")
        return text
    if choice == "^":
        return text.split("\n")[0]
    if choice[0] == "@":
        return re.sub(r"^\(?[a-z]+\) ", "", text.split("\n")[int(choice[1:])])
    if choice[0] == "#":
        first, _, last = choice[1:].partition("-")
        parts = SENTENCE.split(text)
        if int(last or first) > len(parts):
            sys.exit(f"{key}: no sentence {choice}")
        return " ".join(parts[int(first) - 1:int(last or first)])
    start, dots, end = choice.partition("...")
    if text.count(start) < 1 or not dots:
        sys.exit(f"{key}: no {start!r}")
    begin = text.index(start)
    stop = text.find(end, begin + len(start))
    if stop < 0:
        sys.exit(f"{key}: no {end!r}")
    return text[begin:stop + len(end)]


def values(text: str) -> dict:
    found = {}
    for piece in re.split(r", (?=[a-z_]+=)", text) if text else []:
        name, _, value = piece.partition("=")
        found[name] = int(value) if value.isdigit() else value
    return found


def split(text: str) -> list[str]:
    return [x.strip() for x in text.split(";") if x.strip()]


def main() -> int:
    acts: dict[str, list[list[str]]] = {}
    for line in (HERE / "disability_torture_prevention_norms.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            rows = acts.setdefault(line[2:].strip(), [])
        elif line and not line.startswith("#"):
            fields = [f.strip() for f in line.split("|")]
            if not 4 <= len(fields) <= 8:
                sys.exit(f"wrong number of fields: {line}")
            rows.append(fields + [""] * (8 - len(fields)))
    for slug, rows in acts.items():
        act = STATE / slug
        entries = {e["article"]: e for e in map(json.loads, (act / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
        out, seen = [], {}
        for key, modality, who, action, conditions, numbers, choice, refs in rows:
            article = cite(key)
            text = provision(entries[cite(key.split(".")[0])], key)
            seen[article] = seen.get(article, 0) + 1
            ident = "dodatak" if article == "Dodatak" else "cl-" + "-".join(
                p if p.isdigit() else f"t{p}" for p in key.split("."))
            if seen[article] > 1:
                ident += f".{seen[article]}"
            out.append({"id": f"state/{slug}#{ident}", "article": article, "modality": MODALITY[modality],
                        "addressee": "; ".join(WHO.get(w, w) for w in split(who)), "action": action,
                        "conditions": split(conditions), "values": values(numbers), "refs": [ref(r) for r in split(refs)],
                        "quote": quote(text, choice, key)})
        records = [{"provision": p, "status": "no_norm", "note": note, "issue": ISSUE} for p, note in RECORDS.get(slug, [])]
        for name, lines in (("norms.jsonl", out), ("coverage.jsonl", records)):
            if lines:
                (act / name).write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf-8")
        print(slug, len(out), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
