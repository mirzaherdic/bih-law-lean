#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the three conventions on money laundering and the financing of terrorism (aml_treaties.py; MH-3409).

  python3 scripts/corpus/aml_treaties_norms.py

The norms are written by hand, after reading each article, in aml_treaties_norms.txt: '@ <slug>' starts an act, then one line per norm:
cite | modality | addressee | action | conditions | values | quote | refs. `cite` is '18/1/b' (čl. 18 st. 1 tač. b), '4//a' (čl. 4 tač. a) or
'Aneks'; a point with no `tač.` form follows a colon ('18/1:b.iv', '7/2:a'): the norm sits on the unit before the colon, quotes the point and
ends its `action` with the label. `cite | - | note` writes a `no_norm` record ('1¶1': an unnumbered paragraph); a `o*` modality also a
`covered` record, `cite | + | note` one that names every norm written on the unit so far. Conditions are split at ';'. The first one of every obligation and prohibition says whom it binds (BINDS: L, A, S or C);
'T' stands for the time and form of a declaration, 'D <cite>' for a provision a party may limit by the declaration named there.
The quote: empty, the whole provision without its label; '^', its first line; '#2' or '#1-2', its sentences; 'a...b', from the words a to
the words b; anything else, those words. Run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from check_norms import paragraph  # noqa: E402
from human_rights_treaties_norms import MODALITY, value  # noqa: E402
from recognition_treaties_norms import SENTENCE, STATE, cite, split  # noqa: E402

ISSUE = "MH-3409"
SOURCE = Path(__file__).with_suffix(".txt")
WHO = {
    "SP": "state party (država članica)", "RQD": "requested state party (država kojoj je zahtjev upućen)",
    "RQG": "requesting state party (država koja podnosi zahtjev)", "SEC": "state party (država članica); European Community",
    "FIU": "FIU (finansijsko-obavještajni odjel)", "FIUD": "requested FIU (zamoljeni finansijsko-obavještajni odjel)",
    "FIUG": "requesting FIU (finansijsko-obavještajni odjel koji podnosi zahtjev)",
    "FIUT": "transmitting FIU (finansijsko-obavještajni odjel koji dostavlja informacije)",
    "FIUC": "receiving FIU (finansijsko-obavještajni odjel koji prima informacije)",
    "CA": "central authority (centralno tijelo)", "COP": "Conference of the Parties (Konferencija strana)",
    "CM": "Committee of Ministers (Komitet ministara)", "CDPC": "European Committee on Crime Problems (Evropski odbor za probleme kriminaliteta)",
    "SGC": "Secretary General of the Council of Europe", "SGU": "Secretary-General of the United Nations",
}
BINDS = {
    "L": "binds the legislator: the party must have the law or other measure in place",
    "A": "binds the competent authorities of the party when they handle a case or a request",
    "S": "binds the party towards the other parties or the bodies of the treaty; asks for no rule of domestic law",
    "C": "only to be considered: the party has no duty to adopt the measure",
}
DECLARE = "at the time of signature or when depositing the instrument of ratification, acceptance, approval or accession"
LIMITED = {
    "konvencija-o": "a party may limit this by a declaration under {} (čl. 40 st. 1); the Dutch treaty database lists none of BiH (meta.json)",
    "konvencija-v": "a party may limit this by a declaration under {}; whether BiH made one is not settled (meta.json)",
}
LABEL = re.compile(r"^\(?([a-z])\)? ")
INNER = re.compile(r"^\(?([ivx]+)\)? ")


def point(text: str, labels: str, key: str) -> str:
    """Point 'b' or its inner point 'b.iv', without the label: an outer point runs to the line that opens the next letter."""
    outer, _, inner = labels.partition(".")
    lines = text.split("\n")
    at = [n for n, x in enumerate(lines) if (m := LABEL.match(x)) and m[1] == outer]
    if len(at) != 1:
        sys.exit(f"{key}: point {outer} found {len(at)} times")
    end = next((n for n in range(at[0] + 1, len(lines)) if (m := LABEL.match(lines[n])) and m[1] == chr(ord(outer) + 1)), len(lines))
    if not inner:
        return LABEL.sub("", "\n".join(lines[at[0]:end]), count=1)
    found = [x for x in lines[at[0] + 1:end] if (m := INNER.match(x)) and m[1] == inner]
    if len(found) != 1:
        sys.exit(f"{key}: inner point {inner} found {len(found)} times")
    return INNER.sub("", found[0], count=1)


def quote(entry: dict, key: str, labels: str, choice: str) -> str:
    if key == "Aneks":
        text = "\n".join(entry["paragraphs"])
    else:
        _, st, item = split(key)
        text = paragraph(entry["paragraphs"], st) if st else "\n".join(entry["paragraphs"])
        if not text:
            sys.exit(f"{key}: no such provision")
        text = re.sub(r"^\d+\.? ", "", text.strip())
        labels = labels or item
    if labels:
        text = point(text, labels, key)
    if not choice:
        return text
    if choice == "^":
        return text.split("\n")[0]
    if re.fullmatch(r"#\d(-\d)?", choice):
        first, _, last = choice[1:].partition("-")
        found = " ".join(SENTENCE.split(text)[int(first) - 1:int(last or first)])
        return found or sys.exit(f"{key}: no sentence {choice}")
    start, dots, end = choice.partition("...")
    i = text.find(start)
    j = text.find(end, i + len(start)) if dots else i
    if i < 0 or j < 0:
        sys.exit(f"{key}: no {choice!r}")
    return text[i:j + len(end)] if dots else start


def conditions(slug: str, key: str, modality: str, text: str) -> list[str]:
    parts = [c.strip() for c in text.split(";") if c.strip()]
    if (modality in "ox") != bool(parts and parts[0] in BINDS):
        sys.exit(f"{key} ({modality}): the first condition of a duty, and of no other norm, is one of {', '.join(BINDS)}")
    out = []
    for part in parts:
        if part.startswith("D ") and re.match(r"D \d", part):
            out.append(next(v for k, v in LIMITED.items() if slug.startswith(k)).format(cite(part[2:])))
        else:
            out.append(BINDS.get(part) or (DECLARE if part == "T" else part))
    return out


def norm(slug: str, entry: dict, fields: list[str], seen: dict[str, int]) -> dict:
    full, mod, who, action, conds, values, choice, refs = fields
    key, _, labels = full.partition(":")
    seen[key] = n = seen.get(key, 0) + 1
    art, st, item = split(key)
    ident = "aneks" if key == "Aneks" else f"cl-{art}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
    pairs = (v.strip().partition("=") for v in values.split(",") if v.strip())
    return {"id": f"state/{slug}#{ident}" + (f".{n}" if n > 1 else ""), "article": key if key == "Aneks" else cite(key),
            "modality": MODALITY[mod[0]], "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")),
            "action": action + (": " + "".join(f"({x})" for x in labels.split(".")) if labels else ""),
            "conditions": conditions(slug, full, mod[0], conds), "values": {k: value(v) for k, _, v in pairs},
            "refs": [cite(r.strip()) if r.strip()[0].isdigit() else r.strip() for r in refs.split(";") if r.strip()],
            "quote": quote(entry, key, labels, choice)}


def main() -> int:
    acts: dict[str, list[list[str]]] = {}
    for line in SOURCE.read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            rows = acts.setdefault(line[2:].strip(), [])
        elif line and not line.startswith("#"):
            fields = [f.strip() for f in line.split("|")]
            if len(fields) > 8:
                sys.exit(f"too many fields: {line}")
            rows.append(fields + [""] * (8 - len(fields)))
    for slug, rows in acts.items():
        act, norms, records, seen = STATE / slug, [], [], {}
        entries = {e["article"]: e for e in map(json.loads, (act / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
        for f in rows:
            if f[1] == "+":
                records.append({"provision": cite(f[0]), "status": "covered", "norms": [n["id"] for n in norms if n["article"] == cite(f[0])],
                                "note": f[2], "issue": ISSUE})
                continue
            if f[1] == "-":
                art, mark, number = f[0].partition("¶")
                records.append({"provision": f"čl. {art} ¶{number}" if mark else cite(f[0]), "status": "no_norm", "note": f[2], "issue": ISSUE})
                continue
            key = f[0].partition(":")[0]
            norms.append(n := norm(slug, entries[key if key == "Aneks" else cite(split(key)[0])], f, seen))
            if f[1].endswith("*"):
                records.append({"provision": n["article"], "status": "covered", "norms": [n["id"]],
                                "note": "Read: the norm names every item of the list.", "issue": ISSUE})
        for name, lines in (("norms", norms), ("coverage", records)):
            (act / f"{name}.jsonl").write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf-8")
        print(slug, len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
