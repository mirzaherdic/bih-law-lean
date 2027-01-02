#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the MEDICRIME Convention and the WHO Framework Convention on Tobacco Control (health_treaties.py; MH-3316).

  python3 scripts/corpus/medicrime_tobacco_norms.py

The norms are written by hand, after reading each article, in medicrime_tobacco_norms.txt: '@ <slug> <issue>' starts an act, then one line
per norm: cite | modality | addressee | action | conditions | values | quote | refs, as in recognition_treaties_norms.py ('5/2/b' is čl. 5
st. 2 tač. b, '4//a' čl. 4 tač. a). `cite | - | note` writes a `no_norm` record (`4¶1`: an unnumbered paragraph); a `o*` modality also a
`covered` record: the norm names every item of the list. Also here: '11/1/b:iv' cites tač. b, quotes its inner point (iv) and puts that label at the
end of `action`; '[C]' in an action stands for the note on 'treba da razmotri usvajanje'. The quote: empty, the whole provision without its label;
'^', its first line; '#2' or '#1-2', its sentences; 'a...b', from the words a to the words b; anything else, those words.
"""
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from check_norms import paragraph  # noqa: E402
from human_rights_treaties_norms import MODALITY, value  # noqa: E402
from recognition_treaties_norms import SENTENCE, STATE, cite, split  # noqa: E402

SOURCE = Path(__file__).with_suffix(".txt")
WHO = {
    "SP": "state party (država članica)", "COP": "Conference of the Parties (Konferencija potpisnica)",
    "SEU": "state party (država članica); European Union",
}
CONSIDER = "(the print: 'treba da razmotri usvajanje'; the English text: 'shall take the necessary legislative and other measures')"
LABEL = re.compile(r"^\(?([a-z])[).] ")
INNER = re.compile(r"^\(?([ivx]+)\)? ")


def item_text(text: str, label: str) -> str:
    """Point `label` with its inner points, without the label: to the line that opens the next letter ('(i)' after '(b)' is an inner point)."""
    lines = text.split("\n")
    at = [n for n, x in enumerate(lines) if (m := LABEL.match(x)) and m[1] == label]
    if len(at) != 1:
        sys.exit(f"point {label}: found {len(at)} times")
    end = next((n for n in range(at[0] + 1, len(lines)) if (m := LABEL.match(lines[n])) and m[1] == chr(ord(label) + 1)), len(lines))
    return LABEL.sub("", "\n".join(lines[at[0]:end]), count=1)


def quote(entry: dict, key: str, inner: str, choice: str) -> str:
    _, st, item = split(key)
    text = paragraph(entry["paragraphs"], st) if st else "\n".join(entry["paragraphs"])
    if not text:
        sys.exit(f"{key}: no such provision")
    text = item_text(text, item) if item else re.sub(r"^\d+\. ", "", text.strip())
    if inner:
        found = [x for x in text.split("\n") if (m := INNER.match(x)) and m[1] == inner]
        if len(found) != 1:
            sys.exit(f"{key}: inner point {inner} found {len(found)} times")
        text = INNER.sub("", found[0], count=1)
    if not choice:
        return text
    if choice == "^":
        return text.split("\n")[0]
    if re.fullmatch(r"#\d(-\d)?", choice):
        first, _, last = choice[1:].partition("-")
        return " ".join(SENTENCE.split(text)[int(first) - 1:int(last or first)])
    start, dots, end = choice.partition("...")
    i = text.find(start)
    j = text.find(end, i + len(start)) if dots else i
    if i < 0 or j < 0:
        sys.exit(f"{key}: no {choice!r}")
    return text[i:j + len(end)] if dots else start


def norm(slug: str, entry: dict, fields: list[str], seen: dict[str, int]) -> dict:
    full, mod, who, action, conditions, values, choice, refs = fields
    key, _, inner = full.partition(":")
    seen[key] = n = seen.get(key, 0) + 1
    art, st, item = split(key)
    ident = f"cl-{art}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "") + (f".{n}" if n > 1 else "")
    pairs = (v.strip().partition("=") for v in values.split(",") if v.strip())
    return {"id": f"state/{slug}#{ident}", "article": cite(key), "modality": MODALITY[mod[0]], "addressee": WHO.get(who, who),
            "action": action.replace("[C]", CONSIDER) + (f": ({inner})" if inner else ""),
            "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": {k: value(v) for k, _, v in pairs},
            "refs": [cite(r.strip()) if r.strip()[0].isdigit() else r.strip() for r in refs.split(";") if r.strip()],
            "quote": quote(entry, key, inner, choice)}


def main() -> int:
    acts: dict[str, tuple[str, list[list[str]]]] = {}
    for line in SOURCE.read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            slug, issue = line[2:].split()
            rows = acts.setdefault(slug, (issue, []))[1]
        elif line and not line.startswith("#"):
            fields = [f.strip() for f in line.split("|")]
            if len(fields) > 8:
                sys.exit(f"too many fields: {line}")
            rows.append(fields + [""] * (8 - len(fields)))
    for slug, (issue, rows) in acts.items():
        act, norms, records, seen = STATE / slug, [], [], {}
        entries = {e["article"]: e for e in map(json.loads, (act / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
        for f in rows:
            if f[1] == "-":
                art, mark, number = f[0].partition("¶")
                records.append({"provision": f"čl. {art} ¶{number}" if mark else cite(f[0]), "status": "no_norm", "note": f[2], "issue": issue})
                continue
            norms.append(n := norm(slug, entries[cite(split(f[0])[0])], f, seen))
            if f[1].endswith("*"):
                records.append({"provision": n["article"], "status": "covered", "norms": [n["id"]],
                                "note": "Read: the norm names every item of the list.", "issue": issue})
        for name, lines in (("norms", norms), ("coverage", records)):
            (act / f"{name}.jsonl").write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf-8")
        print(slug, len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
