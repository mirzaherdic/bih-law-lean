#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the state rulebooks on the marketing authorisation (75/11) and the classification (50/25) of
medicines (state_medicines_bylaws.py; MH-3321).

  python3 scripts/corpus/state_medicines_authorisation_norms.py

The norms are written by hand, after reading each article, in state_medicines_authorisation_norms.txt, in the format of
recognition_treaties_norms.py (cite | modality | addressee | action | conditions | values | quote | refs; '5/4/a' is čl. 5 st. 4 tač. a, '2//a'
čl. 2 tač. a). Here also: a ref 'L' is the medicines law 58/08 and 'L34 st. 1' its article; 'Aneks I' as cite quotes the whole annex.
Run it again after a rebuild of the texts.
"""
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from human_rights_treaties_norms import value  # noqa: E402
from recognition_treaties_norms import STATE, cite, norm, split  # noqa: E402

SOURCE = Path(__file__).with_suffix(".txt")
LAW = "Zakon o lijekovima i medicinskim sredstvima"
WHO = {
    "AP": "any person", "AG": "Agency (Agencija za lijekove i medicinska sredstva BiH)", "DIR": "director of the Agency",
    "APP": "applicant for a marketing authorisation (predlagač)", "COM": "Commission for Medicinal Products (Komisija za lijekove)",
    "MAH": "marketing authorisation holder (nosilac dozvole za stavljanje lijeka u promet)",
    "TRA": "applicant for the transfer of a marketing authorisation (podnositelj zahtjeva za prijenos)",
    "CAT": "applicant for the categorisation of a product (podnosilac zahtjeva za kategorizaciju)",
}


def reference(text: str) -> str:
    if m := re.fullmatch(r"L(\d.*)?", text):
        return LAW + (f" čl. {m[1]}" if m[1] else "")
    return cite(text) if text[0].isdigit() else text


def build(slug: str, entries: dict, f: list[str], n: int) -> dict:
    who = "; ".join(WHO.get(w.strip(), w.strip()) for w in f[2].split(";"))
    refs = [reference(r.strip()) for r in f[7].split(";") if r.strip()]
    if f[0] == "Aneks I":
        return {"id": f"state/{slug}#aneks-I", "article": f[0], "modality": "definition", "addressee": who, "action": f[3], "conditions": [],
                "values": {k: value(v) for k, v in [f[5].split("=")]}, "refs": refs, "quote": "\n".join(entries[f[0]]["paragraphs"])}
    out = norm(slug, entries[cite(split(f[0])[0])], f[:2] + [who] + f[3:7] + [""], n)
    quote = re.sub(r"^\(\d+\) ", "", out["quote"])
    return {**out, "refs": refs, "quote": quote}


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
            seen[f[0]] = n = seen.get(f[0], 0) + 1
            norms.append(new := build(slug, entries, f, n))
            if f[1].endswith("*"):
                records.append({"provision": new["article"], "status": "covered", "norms": [new["id"]],
                                "note": "Read: the norm names every item of the list.", "issue": issue})
        for name, lines in (("norms", norms), ("coverage", records)):
            (act / f"{name}.jsonl").write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf-8")
        print(slug, len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
