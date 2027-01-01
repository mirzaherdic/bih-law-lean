#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the treaties on the recognition of qualifications (recognition_treaties.py): the Lisbon
Convention and the Global Convention (MH-3169).

  python3 scripts/corpus/recognition_treaties_norms.py

The norms are written by hand, after reading each article, in recognition_treaties_norms.txt: '@ <slug> <issue>' starts an act, then one
line per norm: cite | modality | addressee | action | conditions | values | quote | refs. `cite` is 'III.3/5' (čl. III.3 st. 5), '5/4/a'
(čl. 5 st. 4 tač. a) or '20//a' (čl. 20 tač. a). `2¶1 | - | note` writes a `no_norm` record on that unit. A `o*` modality also writes a
`covered` record: the action or conditions name every item of the list. Conditions and refs are split at ';', values at ','.
The quote: empty, the whole provision without its number; '^', its first line; '#2' or '#1-2', its sentences; '@б)', the line that opens
with that label (without it); 'a...b', from the words a to the words b; anything else, those words. Run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from check_norms import list_item, paragraph  # noqa: E402
from human_rights_treaties_norms import MODALITY, value  # noqa: E402

HERE = Path(__file__).resolve().parent
STATE = HERE.parents[1] / "corpus" / "state"
SENTENCE = re.compile(r"(?<=[.])\s+(?=[A-ZČĆĐŠŽА-ШЂЈЉЊЋЏ])")
WHO = {
    "SP": "state party (država članica)", "CRA": "competent recognition authority (nadležno tijelo za priznavanje)",
    "APP": "applicant for recognition (podnosilac zahtjeva)", "HOL": "holder of a foreign qualification (nosilac kvalifikacije)",
    "HEI": "higher education institution", "NIC": "national information centre (nacionalni informativni centar)",
    "ENIC": "ENIC Network (mreža ENIC)", "LC": "Committee of the Lisbon Convention (komitet)", "DEP": "depositary (depozitar)",
    "IC": "Intergovernmental Conference of the States Parties (konferencija)", "NET": "networks of national implementation structures (mreže)",
    "NIS": "national implementation structures (državne strukture implementacije)", "DG": "Director-General of UNESCO (generalni direktor)",
    "SPC": "state party or its constituent unit (država potpisnica ili njena sastavna jedinica)",
}


def split(key: str) -> tuple[str, str, str]:
    art, st, item = (key.split("/") + ["", ""])[:3]
    return art, st, item


def cite(key: str) -> str:
    art, st, item = split(key)
    return f"čl. {art}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")


def quote(entry: dict, key: str, choice: str) -> str:
    _, st, item = split(key)
    pars = entry["paragraphs"]
    if not st and len(pars) > 1:
        sys.exit(f"{key}: cite the paragraph")
    text = paragraph(pars, st) if st else pars[0]
    if item and text:
        text = list_item(text, item)
    if not text:
        sys.exit(f"{key}: no such provision")
    text = re.sub(r"^(\d+\.|\(?[a-z]\)) ", "", text.strip())
    if not choice:
        return text
    if choice == "^":
        return text.split("\n")[0]
    if re.fullmatch(r"#\d(-\d)?", choice):
        first, _, last = choice[1:].partition("-")
        return " ".join(SENTENCE.split(text)[int(first) - 1:int(last or first)])
    if choice[0] == "@":
        lines = [x for x in text.split("\n") if x.startswith(choice[1:])]
        if len(lines) != 1:
            sys.exit(f"{key} {choice}: item not found once")
        return lines[0][len(choice) - 1:].strip()
    start, dots, end = choice.partition("...")
    i = text.find(start)
    j = text.find(end, i + len(start)) if dots else i
    if i < 0 or j < 0:
        sys.exit(f"{key}: no {choice!r}")
    return text[i:j + len(end)] if dots else start


def norm(slug: str, entry: dict, fields: list[str], n: int) -> dict:
    key, mod, who, action, conditions, values, choice, refs = fields
    art, st, item = split(key)
    ident = f"cl-{art}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "") + (f".{n}" if n > 1 else "")
    pairs = (v.strip().partition("=") for v in values.split(",") if v.strip())
    return {"id": f"state/{slug}#{ident}", "article": cite(key), "modality": MODALITY[mod[0]],
            "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")), "action": action,
            "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": {k: value(v) for k, _, v in pairs},
            "refs": [cite(r.strip()) if re.match(r"(\d|[IVX]+\b)", r.strip()) else r.strip() for r in refs.split(";") if r.strip()],
            "quote": quote(entry, key, choice)}


def main() -> int:
    acts: dict[str, tuple[str, list[list[str]]]] = {}
    for line in (HERE / "recognition_treaties_norms.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            slug, issue = line[2:].split()
            rows = acts.setdefault(slug, (issue, []))[1]
        elif line and not line.startswith("#"):
            fields = [f.strip() for f in line.split("|")]
            if len(fields) > 8:
                sys.exit(f"too many fields: {line}")
            rows.append(fields + [""] * (8 - len(fields)))
    for slug, (issue, rows) in acts.items():
        act = STATE / slug
        entries = {e["article"]: e for e in map(json.loads, (act / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
        norms, records, seen = [], [], {}
        for f in rows:
            if f[1] == "-":
                art, mark, number = f[0].partition("¶")
                unit = f"čl. {art} ¶{number}" if mark else cite(f[0])
                records.append({"provision": unit, "status": "no_norm", "note": f[2], "issue": issue})
                continue
            seen[f[0]] = seen.get(f[0], 0) + 1
            n = norm(slug, entries[cite(split(f[0])[0])], f, seen[f[0]])
            norms.append(n)
            if f[1].endswith("*"):
                records.append({"provision": n["article"], "status": "covered", "norms": [n["id"]],
                                "note": "Read: the norm names every item of the list.", "issue": issue})
        for name, lines in (("norms", norms), ("coverage", records)):
            (act / f"{name}.jsonl").write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf-8")
        print(slug, len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
